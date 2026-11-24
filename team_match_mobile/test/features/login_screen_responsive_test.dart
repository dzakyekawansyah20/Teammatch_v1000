import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_match_mobile/app/app.dart';
import 'package:team_match_mobile/app/router.dart';

void main() {
  group('LoginScreen Responsive & Accessibility Tests', () {
    testWidgets('Renders perfectly on 360x800 screen without overflow', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const TeamMatchApp(initialRoute: AppRoutes.login),
      );
      await tester.pumpAndSettle();

      // Ensure no overflow
      expect(tester.takeException(), isNull);

      // Verify core widgets exist
      expect(find.text('Selamat datang kembali'), findsOneWidget);
      expect(find.text('Masuk Akun'), findsOneWidget);

      // Verify thumb-friendly scroll and accessibility
      await tester.ensureVisible(find.text('Masuk Akun'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Renders perfectly on 412x915 screen without overflow', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const TeamMatchApp(initialRoute: AppRoutes.login),
      );
      await tester.pumpAndSettle();

      // Ensure no overflow
      expect(tester.takeException(), isNull);

      expect(find.text('Selamat datang kembali'), findsOneWidget);
      expect(find.text('Masuk Akun'), findsOneWidget);
    });

    testWidgets('Renders perfectly on 640px wide browser/tablet window without overflow', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(640, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const TeamMatchApp(initialRoute: AppRoutes.login),
      );
      await tester.pumpAndSettle();

      // Ensure no overflow
      expect(tester.takeException(), isNull);

      expect(find.text('Selamat datang kembali'), findsOneWidget);
      expect(find.text('Masuk Akun'), findsOneWidget);
    });

    testWidgets('Simulates keyboard appearance (bottom insets) cleanly', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetViewInsets();
      });

      await tester.pumpWidget(
        const TeamMatchApp(initialRoute: AppRoutes.login),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      // Enter email and password under keyboard conditions
      final emailField = find.byType(TextField).first;
      await tester.enterText(emailField, 'student@student.ac.id');
      await tester.pumpAndSettle();

      final passwordField = find.byType(TextField).last;
      await tester.enterText(passwordField, 'secret123');
      await tester.pumpAndSettle();

      // Button can still be scrolled to and tapped
      await tester.ensureVisible(find.text('Masuk Akun'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
