import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pro_fitness_super_admin/main.dart';

void main() {
  testWidgets('shows the login form without overflowing a narrow phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SuperAdminLoginScreen()));

    expect(find.text('SUPER ADMIN'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
