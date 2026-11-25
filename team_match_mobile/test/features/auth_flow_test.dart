import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_match_mobile/app/app.dart';
import 'package:team_match_mobile/app/router.dart';

void main() {
  group('Auth Flow & Onboarding Tests', () {
    testWidgets('OnboardingScreen renders with sliders and skip button', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const TeamMatchApp(initialRoute: AppRoutes.onboarding),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bangun Tim PJBL Ideal'), findsOneWidget);
      expect(find.text('Lewati'), findsOneWidget);
      expect(find.text('Lanjutkan'), findsOneWidget);

      // Tap 'Lanjutkan' to slide to next page
      await tester.tap(find.text('Lanjutkan'));
      await tester.pumpAndSettle();

      expect(find.text('Rekomendasi Cerdas SPK SAW'), findsOneWidget);
    });

    testWidgets('LoginScreen renders redesigned elements & validates fields', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const TeamMatchApp(initialRoute: AppRoutes.login),
      );
      await tester.pumpAndSettle();

      // Verify neomorphic elements & title
      expect(find.textContaining('satu pintu masuk cerdas untuk mahasiswa'), findsOneWidget);
      expect(find.text('Selamat datang kembali'), findsOneWidget);
      expect(
        find.text('Masuk menggunakan akun mahasiswa yang telah terdaftar.'),
        findsOneWidget,
      );
      expect(find.text('Email Kampus Mahasiswa'), findsOneWidget);
      expect(find.text('Kata Sandi'), findsOneWidget);
      expect(find.text('Ingat saya'), findsOneWidget);
      expect(find.text('Lupa sandi?'), findsOneWidget);
      expect(find.text('Masuk Akun'), findsOneWidget);
      expect(find.text('Daftar Baru'), findsNothing);
      expect(find.text('Belum punya akun? '), findsNothing);
      expect(find.byIcon(Icons.arrow_forward_rounded), findsNothing);

      // Submit empty form
      await tester.ensureVisible(find.text('Masuk Akun'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Masuk Akun'));
      await tester.pumpAndSettle();

      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi'), findsOneWidget);

      // Enter invalid email format
      await tester.enterText(find.byType(TextField).first, 'invalidemail');
      await tester.tap(find.text('Masuk Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Format email tidak valid'), findsOneWidget);

      // Enter valid email and short password
      await tester.enterText(find.byType(TextField).first, 'test@student.ac.id');
      await tester.enterText(find.byType(TextField).last, '123');
      await tester.tap(find.text('Masuk Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Kata sandi minimal 6 karakter'), findsOneWidget);
    });

    testWidgets('LoginScreen "Lupa sandi?" dialog displays guidance', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const TeamMatchApp(initialRoute: AppRoutes.login),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Lupa sandi?'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lupa sandi?'));
      await tester.pumpAndSettle();

      expect(find.text('Lupa Kata Sandi?'), findsOneWidget);
      expect(find.text('Mengerti'), findsOneWidget);

      await tester.tap(find.text('Mengerti'));
      await tester.pumpAndSettle();
      expect(find.text('Lupa Kata Sandi?'), findsNothing);
    });

    testWidgets('RegisterScreen form validation & interaction', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const TeamMatchApp(initialRoute: AppRoutes.register),
      );
      await tester.pumpAndSettle();

      expect(find.text('Buat Profil Mahasiswa Baru'), findsOneWidget);

      // Scroll to button so it is within viewport
      await tester.ensureVisible(find.text('Daftar Akun Demo'));
      await tester.pumpAndSettle();

      // Submit empty
      await tester.tap(find.text('Daftar Akun Demo'));
      await tester.pumpAndSettle();

      expect(find.text('Nama lengkap wajib diisi'), findsOneWidget);
      expect(find.text('NIM wajib diisi'), findsOneWidget);
      expect(find.text('Email wajib diisi'), findsOneWidget);
    });
  });
}
