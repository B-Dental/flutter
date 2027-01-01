import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:getx_b_dental/main.dart' as app;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory stand-in for the backend. Records every request.
class FakeApi {
  final log = <String>[];
  final unauthorized = <String>[];

  /// Responses that replace the default one, keyed by "METHOD /path".
  final overrides = <String, http.Response>{};

  /// Makes every name very long, to test layouts.
  bool longNames = false;

  /// When set, every request waits for it. Used to test double taps.
  Future<void>? gate;

  static const patient = {
    'id': 1,
    'name': 'Sara',
    'phone': '0911',
    'sex': 'Female',
    'birth': '1990-05-01T00:00:00.000Z',
  };
  static const doctor = {'id': 1, 'name': 'Doc'};

  Map<String, dynamic> visit(int id) => {
        'id': id,
        'name': 'Visit $id',
        'description': 'Notes $id',
        'charge': 50000,
        'date': '2026-12-10T00:00:00.000Z',
      };
  Map<String, dynamic> payment(int id) =>
      {'id': id, 'amount': 25000, 'date': '2026-12-11T00:00:00.000Z'};

  static const _joined = {
    'doctor_name': 'Doc',
    'patient_id': 1,
    'patient_name': 'Sara',
    'patient_sex': 'Female',
    'patient_phone': '0911',
  };

  List<String> get writes => log.where((l) => !l.startsWith('GET')).toList();
  int count(String entry) => log.where((l) => l == entry).length;

  Future<http.Response> handle(http.Request r) async {
    final key = '${r.method} ${r.url.path}';
    log.add(r.body.isEmpty ? key : '$key ${r.body}');
    if (r.url.path != '/auth/login' &&
        r.headers['Authorization'] != 'Bearer token') {
      unauthorized.add(key);
    }
    if (gate != null) await gate;
    if (overrides.containsKey(key)) return overrides[key]!;
    http.Response ok(Object body, [int code = 200]) {
      var json = jsonEncode(body);
      if (longNames) {
        json = json
            .replaceAll('"name":"', '"name":"Abdulrahman Mohammed Al Khalil ')
            .replaceAll('_name":"', '_name":"Abdulrahman Mohammed Al Khalil ')
            .replaceAll('50000', '1234567890');
      }
      return http.Response(json, code);
    }

    final parts = r.url.pathSegments.where((s) => s.isNotEmpty).toList();
    if (key == 'POST /auth/login') return ok({'jwt': 'token'}, 201);
    if (r.method == 'POST') return ok({}, 201);
    if (r.method != 'GET') return ok({});
    final id = int.tryParse(parts.last) ?? 0;
    switch (r.url.path) {
      case '/auth/token':
        return ok({});
      case '/doctors/profile':
        return ok({
          'name': 'Doc',
          'phone': '0000',
          'dues': 10,
          'visits': [visit(3), visit(9)]
        });
      case '/patients/':
        return ok([
          patient,
          {...patient, 'id': 2, 'name': 'Omar', 'phone': '0922'}
        ]);
      case '/visits/':
        return ok([visit(3), visit(9)]);
      case '/payments/':
        return ok([
          {...payment(4), 'patient': patient, 'Doctor': doctor}
        ]);
    }
    if (r.url.path.startsWith('/patients/profile/')) {
      return ok({
        ...patient,
        'dues': 5,
        'visits': [visit(3), visit(9)],
        'payments': [
          {...payment(4), 'Doctor': doctor},
          {...payment(5), 'Doctor': doctor}
        ],
      });
    }
    if (r.url.path.startsWith('/visits/profile/')) {
      return ok({...visit(id), ..._joined, 'case_photos': []});
    }
    if (r.url.path.startsWith('/payments/profile/')) {
      return ok({...payment(id), ..._joined});
    }
    return ok(patient);
  }
}

void appTest(
    String name, Future<void> Function(WidgetTester tester, FakeApi api) body,
    {String? jwt = 'token'}) {
  testWidgets(name, (tester) async {
    final api = FakeApi();
    tester.view.physicalSize = const Size(1600, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Get.reset();
    SharedPreferences.setMockInitialValues({if (jwt != null) 'jwt': jwt});
    app.sharedPreferences = await SharedPreferences.getInstance();
    app.url = 'http://api.test';
    await http.runWithClient(() async {
      await tester.pumpWidget(const app.MyApp());
      await settle(tester);
      api.log.clear();
      await body(tester, api);
      await settle(tester);
    }, () => MockClient(api.handle));
    expect(api.unauthorized, isEmpty);
  });
}

/// Lets requests, page transitions and snackbars finish.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 16; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Future<void> open(WidgetTester tester, String route, [Object? args]) async {
  Get.toNamed(route, arguments: args);
  await settle(tester);
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await settle(tester);
}
