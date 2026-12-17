import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pro_fitness_admin_app/features/auth/login_screen.dart';

void main() {
  testWidgets('shows a compact login-only form on narrow phones', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('ADMIN / STAFF SIGN IN'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.textContaining('Register'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
