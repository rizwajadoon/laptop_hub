import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_hub/login_screen.dart';

void main() {
  testWidgets('Login screen shows Google and Forgot Password options', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('Your Trusted Used Laptop Marketplace'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);
  });

  testWidgets('Sign Up shows live strong-password checklist', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('At least 8 characters'), findsOneWidget);
    expect(find.text('One uppercase letter (A-Z)'), findsOneWidget);
    expect(find.text('One lowercase letter (a-z)'), findsOneWidget);
    expect(find.text('One number (0-9)'), findsOneWidget);
    expect(find.text('One special character (!@#\$%^&*)'), findsOneWidget);

    // Weak password is rejected with the missing requirements named.
    await tester.enterText(
      find.widgetWithText(TextField, 'Enter your full name'),
      'Test User',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Enter your email'),
      'test@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Create a strong password'),
      'laptop123',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Confirm your password'),
      'laptop123',
    );
    await tester.tap(find.text('Create Account').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('special character'), findsWidgets);
    expect(find.textContaining('uppercase'), findsWidgets);
  });

  testWidgets('Login page does not overflow on a small screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
