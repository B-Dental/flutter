// Locks in the requests the app sends, so UI work cannot change them.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/controllers/delete_controller.dart';
import 'package:getx_b_dental/pages/widgets/form_page.dart';

import 'helpers.dart';

String get today => DateTime.now().toIso8601String().split('T')[0];
Finder field(String hint) => find.widgetWithText(TextField, hint);

void main() {
  appTest('login', (tester, api) async {
    await tester.enterText(field('Phone'), '0000');
    await tester.enterText(field('Password'), 'pw');
    await tapOn(tester, find.text('Login'));
    expect(api.writes, ['POST /auth/login {"phone":"0000","password":"pw"}']);
    expect(
        api.log,
        containsAll([
          'GET /auth/token',
          'GET /doctors/profile',
          'GET /patients/',
          'GET /visits/',
          'GET /payments/',
        ]));
    await tester.pump(const Duration(minutes: 31));
  }, jwt: null);

  appTest('details', (tester, api) async {
    await open(tester, '/visit/details', 3);
    expect(api.log, contains('GET /visits/profile/3'));
    await open(tester, '/payment/details', 4);
    expect(api.log, contains('GET /payments/profile/4'));
    await open(tester, '/patient/details', 1);
    expect(api.log, contains('GET /patients/profile/1'));
  });

  appTest('create visit', (tester, api) async {
    await open(tester, '/visit/create');
    await tester.enterText(field('Visit name'), 'Filling');
    await tester.enterText(field('Patient phone'), '0911');
    await tester.enterText(field('Description'), 'Notes');
    await tester.enterText(field('Charge'), '50000');
    await tapOn(tester, find.text('Save'));
    expect(api.writes, [
      'POST /visits/ {"phone":"0911","name":"Filling","description":"Notes","charge":50000.0,"date":"$today"}'
    ]);
  });

  appTest('create visit for a patient', (tester, api) async {
    await open(tester, '/visit/create', {
      'patientId': 1,
      'patient_name': 'Sara',
      'patient_phone': '0911',
      'patient_sex': 'Female'
    });
    await tester.enterText(field('Visit name'), 'Filling');
    await tester.enterText(field('Description'), 'Notes');
    await tester.enterText(field('Charge'), '50000.5');
    await tapOn(tester, find.text('Save'));
    expect(api.writes, [
      'POST /visits/ {"patient_id":1,"name":"Filling","description":"Notes","charge":50000.5,"date":"$today"}'
    ]);
  });

  appTest('update visit', (tester, api) async {
    await open(tester, '/visit/create', {'id': 3, 'patientId': 1});
    await tapOn(tester, find.text('Save'));
    expect(api.writes, [
      'PATCH /visits/3 {"patient_id":1,"name":"Visit 3","description":"Notes 3","charge":50000.0,"date":"2026-12-10"}'
    ]);
  });

  appTest('create payment', (tester, api) async {
    await open(tester, '/payment/create');
    await tester.enterText(field('Patient phone'), '0911');
    await tester.enterText(field('Amount'), '25000');
    await tapOn(tester, find.text('Save'));
    expect(api.writes,
        ['POST /payments/ {"phone":"0911","amount":25000.0,"date":"$today"}']);
  });

  appTest('update payment', (tester, api) async {
    await open(tester, '/payment/create', {'id': 4, 'patientId': 1});
    await tapOn(tester, find.text('Save'));
    expect(api.writes,
        ['PATCH /payments/4 {"amount":25000.0,"date":"2026-12-11"}']);
  });

  appTest('create patient', (tester, api) async {
    await open(tester, '/patient/create');
    await tester.enterText(field('Name'), 'Lina');
    await tester.enterText(field('Phone'), '0933');
    await tapOn(tester, find.byType(DateField));
    await tapOn(tester, find.text('OK'));
    await tapOn(tester, find.text('Female'));
    await tapOn(tester, find.text('Save'));
    expect(api.writes, [
      'POST /patients {"name":"Lina","phone":"0933","birth":"${today}T00:00:00.000","sex":"Female"}'
    ]);
  });

  appTest('update patient', (tester, api) async {
    await open(tester, '/patient/create', {'id': 1});
    expect(api.log, contains('GET /patients/1'));
    await tapOn(tester, find.text('Save'));
    expect(api.writes, [
      'PATCH /patients/1 {"name":"Sara","birth":"1990-05-01T00:00:00.000Z","sex":"Female"}'
    ]);
  });

  appTest('delete', (tester, api) async {
    for (final type in ['visit', 'payment', 'patient']) {
      await open(tester, '/$type/details', 3);
      Get.find<DeleteController>().deleteItem(3, type);
      await settle(tester);
    }
    expect(api.writes,
        ['DELETE /visits/3', 'DELETE /payments/3', 'DELETE /patients/3']);
  });
}
