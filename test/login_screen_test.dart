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

    // Compact requirement chips, no big checklist box.
    for (final chip in ['8+ chars', 'A-Z', 'a-z', '0-9', 'Symbol']) {
      expect(find.text(chip), findsOneWidget, reason: chip);
    }
    expect(find.textContaining('Password strength:'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    // A strong password ticks every chip green (check icons appear).
    await tester.enterText(
      find.widgetWithText(TextField, 'Create a strong password'),
      'Laptop@123',
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_rounded), findsNWidgets(5));
    expect(find.text('Strong'), findsOneWidget);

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

  for (final size in [const Size(360, 740), const Size(390, 844)]) {
    testWidgets('Login fits one phone screen at $size without scrolling', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // No scrolling needed: content fits the viewport.
      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(scrollable.position.maxScrollExtent, 0);

      // Key actions all visible inside the viewport.
      for (final label in [
        'Login',
        'Forgot Password?',
        'Continue with Google',
        'Continue as Guest',
      ]) {
        final rect = tester.getRect(find.text(label).last);
        expect(rect.top, greaterThanOrEqualTo(0), reason: label);
        expect(rect.bottom, lessThanOrEqualTo(size.height), reason: label);
      }
    });

    testWidgets('Sign Up fits one phone screen at $size without scrolling', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(scrollable.position.maxScrollExtent, 0);

      for (final label in [
        'Create Account',
        'Continue with Google',
        'Continue as Guest',
        'Symbol',
      ]) {
        final rect = tester.getRect(find.text(label).last);
        expect(rect.top, greaterThanOrEqualTo(0), reason: label);
        expect(rect.bottom, lessThanOrEqualTo(size.height), reason: label);
      }
    });
  }
}
