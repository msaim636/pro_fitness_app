import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pro_fitness_member_app/features/auth/login_screen.dart';

void main() {
  testWidgets('shows member registration-code sign-in', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('MEMBER LOGIN'), findsOneWidget);
    expect(find.text('Registration Code'), findsOneWidget);
    expect(find.text('First time? Set up your password'), findsOneWidget);
  });
}
