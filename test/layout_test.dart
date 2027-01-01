// Opens every screen with long names. A row that does not fit fails the test.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'helpers.dart';

void main() {
  const sizes = {
    'small phone': Size(340, 640),
    'phone on its side': Size(740, 340),
    'desktop': Size(1280, 800),
  };
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final brightness in Brightness.values) {
      appTest('screens fit: $name, ${brightness.name}', (tester, api) async {
        api.longNames = true;
        tester.view.physicalSize = size;
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        Get.offAllNamed('/');
        await settle(tester);

        for (final tab in ['Patients', 'Visits', 'Payments', 'Doctor']) {
          await tapOn(tester, find.text(tab).last);
        }
        for (final type in ['patient', 'visit', 'payment']) {
          await open(tester, '/$type/details', 3);
          await open(tester, '/$type/create');
          await open(tester, '/$type/create', {'id': 3});
        }
      });

      appTest('login fits: $name, ${brightness.name}', (tester, api) async {
        tester.view.physicalSize = size;
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await settle(tester);
        await tapOn(tester, find.byIcon(Icons.settings_outlined));
        expect(find.text('Server address'), findsWidgets);
      }, jwt: null);
    }
  }

  appTest('search still works after switching tabs', (tester, api) async {
    await tapOn(tester, find.text('Patients').first);
    await tester.enterText(find.byType(TextField), 'omar');
    await settle(tester);
    await tapOn(tester, find.text('Visits').first);
    await tapOn(tester, find.text('Patients').first);

    // The box and the list agree, whether or not the search was kept.
    final text =
        tester.widget<TextField>(find.byType(TextField)).controller!.text;
    expect(find.text('Sara'), text.isEmpty ? findsOneWidget : findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await settle(tester);
    expect(find.text('Sara'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'sara');
    await settle(tester);
    expect(find.text('Omar'), findsNothing);
  });

  appTest('empty lists say so', (tester, api) async {
    await tapOn(tester, find.text('Patients'));
    await tester.enterText(find.byType(TextField), 'nobody');
    await settle(tester);
    expect(find.text('No patient matches your search.'), findsOneWidget);
  });
}
