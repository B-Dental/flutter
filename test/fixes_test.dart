// One test per approved v2.0 fix. Names refer to V2_PLAN.md.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/main.dart' as app;
import 'package:getx_b_dental/pages/widgets/form_page.dart';
import 'package:getx_b_dental/utils/amount.dart';
import 'package:http/http.dart' as http;

import 'helpers.dart';

Finder field(String hint) => find.widgetWithText(TextField, hint);
http.Response error(int code) =>
    http.Response('{"error":"Server says no"}', code);

void main() {
  appTest('A2 a custom URL is remembered', (tester, api) async {
    expect(app.defaultUrl, 'https://b-dental.albitar.dev');
    await tapOn(tester, find.byIcon(Icons.settings_outlined));
    await tester.enterText(find.byType(TextField).last, 'http://other.test');
    await tapOn(tester, find.text('Save'));
    expect(app.url, 'http://other.test');
    expect(app.sharedPreferences!.getString('url'), 'http://other.test');
  }, jwt: null);

  appTest('A2 the custom URL survives logout', (tester, api) async {
    await app.sharedPreferences!.setString('url', 'http://other.test');
    await tapOn(tester, find.byIcon(Icons.logout));
    expect(find.text('Login'), findsOneWidget);
    expect(app.sharedPreferences!.getString('url'), 'http://other.test');
    expect(app.sharedPreferences!.getString('jwt'), isNull);
  });

  appTest('B1 a visit opened from another visit shows itself',
      (tester, api) async {
    await open(tester, '/visit/details', 3);
    await tapOn(tester, find.text('Sara'));
    await tapOn(tester, find.text('Visit 9'));
    expect(api.log, contains('GET /visits/profile/9'));
    expect(find.text('Notes 9'), findsOneWidget);
    await tapOn(tester, find.byType(BackButton));
    await tapOn(tester, find.byType(BackButton));
    expect(find.text('Notes 3'), findsOneWidget);
  });

  appTest('B1 nested payments and patients', (tester, api) async {
    await open(tester, '/payment/details', 4);
    await open(tester, '/patient/details', 1);
    await open(tester, '/payment/details', 5);
    await open(tester, '/patient/details', 2);
    expect(
        api.log,
        containsAllInOrder([
          'GET /payments/profile/4',
          'GET /patients/profile/1',
          'GET /payments/profile/5',
          'GET /patients/profile/2',
        ]));
  });

  appTest('B2 delete asks first', (tester, api) async {
    await open(tester, '/visit/details', 3);
    await tapOn(tester, find.byIcon(Icons.delete_outline));
    expect(api.writes, isEmpty);
    await tapOn(tester, find.text('Cancel'));
    expect(api.writes, isEmpty);
    await tapOn(tester, find.byIcon(Icons.delete_outline));
    await tapOn(tester, find.text('Delete'));
    expect(api.writes, ['DELETE /visits/3']);
    expect(Get.currentRoute, '/home');
  });

  appTest('B3 open lists reload after a delete', (tester, api) async {
    await open(tester, '/patient/details', 1);
    await open(tester, '/visit/details', 3);
    api.log.clear();
    await tapOn(tester, find.byIcon(Icons.delete_outline));
    await tapOn(tester, find.text('Delete'));
    expect(api.log, contains('GET /patients/profile/1'));
    expect(api.log, contains('GET /doctors/profile'));
    expect(api.log, contains('GET /visits/'));
    expect(api.log, isNot(contains('GET /visits/profile/3')));
    expect(Get.currentRoute, '/patient/details');
  });

  appTest('B4 update visit shows the loaded date', (tester, api) async {
    await open(tester, '/visit/create', {'id': 3, 'patientId': 1});
    expect(find.widgetWithText(DateField, '2026-12-10'), findsOneWidget);
  });

  appTest('B5 phone is locked when updating a patient', (tester, api) async {
    await open(tester, '/patient/create', {'id': 1});
    expect(tester.widget<TextField>(field('0911')).enabled, isFalse);
  });

  appTest('B6 a valid token does not reload home', (tester, api) async {
    Get.offAllNamed('/');
    await settle(tester);
    expect(api.count('GET /doctors/profile'), 1);
  });

  appTest('B6 login loads each list once', (tester, api) async {
    await tester.enterText(field('Phone'), '0000');
    await tester.enterText(field('Password'), 'pw');
    await tapOn(tester, find.text('Login'));
    expect(api.count('GET /auth/token'), 1);
    expect(api.count('GET /doctors/profile'), 1);
    expect(api.count('GET /patients/'), 1);
  }, jwt: null);

  test('B7 amounts', () {
    expect(parseAmount('25000'), 25000);
    expect(parseAmount(' 25,000.5 '), 25000.5);
    expect(parseAmount('1,250,000'), 1250000);
    for (final bad in ['', 'abc', '1,5', '25,00', 'NaN', '1.2.3']) {
      expect(parseAmount(bad), isNull, reason: bad);
    }
  });

  for (final (type, hint) in [('payment', 'Amount'), ('visit', 'Charge')]) {
    appTest('B7 $type amount', (tester, api) async {
      await open(tester, '/$type/create');
      await tester.enterText(field('Patient phone'), '0911');
      if (type == 'visit') {
        await tester.enterText(field('Visit name'), 'Filling');
        await tester.enterText(field('Description'), 'Notes');
      }
      final amount = find.byType(TextField).last;
      await tester.enterText(amount, '1,5');
      await tester.tap(find.text('Save'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.textContaining('Enter a valid ${hint.toLowerCase()}'),
          findsOneWidget);
      await settle(tester);
      expect(api.writes, isEmpty);
      await tester.enterText(amount, '25,000');
      await tapOn(tester, find.text('Save'));
      expect(api.writes.single, contains('${hint.toLowerCase()}":25000'));
    });
  }

  test('B8 whole amounts have no decimals', () {
    expect(formatAmount(100001.0), '100,001 SYP');
    expect(formatAmount('50000.5'), '50,000 SYP');
  });

  for (final type in ['patient', 'payment', 'visit']) {
    appTest('B10 double submit sends one $type request', (tester, api) async {
      await open(tester, '/$type/create', {'id': 1});
      final gate = Completer<void>();
      api.gate = gate.future;
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(
          tester
              .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
              .onPressed,
          isNull);
      await tester.tap(find.text('Save'), warnIfMissed: false);
      await tester.pump();
      gate.complete();
      await settle(tester);
      expect(api.writes, hasLength(1));
    });
  }

  appTest('B9 no sign-out timer after login', (tester, api) async {
    await tester.enterText(field('Phone'), '0000');
    await tester.enterText(field('Password'), 'pw');
    await tapOn(tester, find.text('Login'));
    await tester.pump(const Duration(minutes: 31));
    expect(app.sharedPreferences!.getString('jwt'), 'token');
  }, jwt: null);

  appTest('B9 a 401 signs out once', (tester, api) async {
    for (final p in [
      '/doctors/profile',
      '/patients/',
      '/visits/',
      '/payments/'
    ]) {
      api.overrides['GET $p'] = error(401);
    }
    Get.offAllNamed('/');
    await settle(tester);
    expect(find.text('Login'), findsOneWidget);
    expect(app.sharedPreferences!.getString('jwt'), isNull);
    expect(api.count('GET /doctors/profile'), 1);
  });

  appTest('B9 a 401 while saving signs out', (tester, api) async {
    api.overrides['PATCH /visits/3'] = error(401);
    await open(tester, '/visit/create', {'id': 3, 'patientId': 1});
    await tapOn(tester, find.text('Save'));
    expect(find.text('Login'), findsOneWidget);
  });

  appTest('B9 a server error keeps the session', (tester, api) async {
    for (final p in [
      '/doctors/profile',
      '/patients/',
      '/visits/',
      '/payments/'
    ]) {
      api.overrides['GET $p'] = error(500);
    }
    Get.offAllNamed('/');
    await settle(tester);
    expect(Get.currentRoute, '/home');
    expect(app.sharedPreferences!.getString('jwt'), 'token');
    expect(api.count('GET /doctors/profile'), 1);
    await settle(tester); // Four error messages are shown one after another.
    await settle(tester);
  });

  for (final type in ['patient', 'payment', 'visit']) {
    appTest('B11 $type details offer Retry', (tester, api) async {
      final key = 'GET /${type}s/profile/3';
      api.overrides[key] = error(404);
      await open(tester, '/$type/details', 3);
      expect(Get.currentRoute, '/$type/details');
      expect(find.text('Server says no'), findsOneWidget);
      api.overrides.clear();
      await tapOn(tester, find.text('Retry'));
      expect(find.text('Retry'), findsNothing);
      expect(api.count(key), 2);
    });
  }

  appTest('patient search filters the list', (tester, api) async {
    await tapOn(tester, find.text('Patients'));
    await tester.enterText(find.byType(TextField), 'omar');
    await settle(tester);
    expect(find.text('Omar'), findsOneWidget);
    expect(find.text('Sara'), findsNothing);
  });
}
