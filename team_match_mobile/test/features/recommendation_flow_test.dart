import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_match_mobile/app/app.dart';
import 'package:team_match_mobile/app/router.dart';

void main() {
  group('Recommendation Screen & UI Flow Tests', () {
    testWidgets(
      'RecommendationsScreen calculates and displays SAW ranked candidates with breakdown modal',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const TeamMatchApp(initialRoute: AppRoutes.mainShell),
        );
        await tester.pumpAndSettle();

        // Go to Rekomendasi via Proyek Saya shortcut
        final myProjectsShortcut = find.byKey(
          const Key('home_shortcut_my_projects'),
        );
        expect(myProjectsShortcut, findsOneWidget);
        await tester.tap(myProjectsShortcut);
        await tester.pumpAndSettle();

        final recButtons = find.widgetWithText(
          ElevatedButton,
          'Lihat Rekomendasi Anggota',
        );
        expect(recButtons, findsWidgets);
        await tester.ensureVisible(recButtons.first);
        await tester.pumpAndSettle();
        await tester.tap(recButtons.first);
        await tester.pumpAndSettle();

        expect(find.text('Rekomendasi Anggota Tim'), findsOneWidget);
        expect(
          find.textContaining('Perankingan dihitung berdasarkan bobot preset'),
          findsOneWidget,
        );

        // Verify rank badge #1 appears
        expect(find.text('#1'), findsOneWidget);
        expect(find.text('Kecocokan'), findsWidgets);

        // Tap 'Rincian SAW' on the first candidate card
        final rincianButtons = find.widgetWithText(
          OutlinedButton,
          'Rincian SAW',
        );
        expect(rincianButtons, findsWidgets);
        await tester.tap(rincianButtons.first);
        await tester.pumpAndSettle();

        // Verify modal content
        expect(find.text('Transparansi Skor SPK SAW'), findsOneWidget);
        expect(find.text('Skill'), findsWidgets);
        expect(find.text('Program Studi'), findsWidgets);
        expect(find.text('Tutup Rincian'), findsOneWidget);

        // Close modal
        await tester.tap(find.text('Tutup Rincian'));
        await tester.pumpAndSettle();

        // Tap 'Lihat Profil Lengkap' arrow button
        final profileArrows = find.byIcon(Icons.arrow_forward_ios_rounded);
        expect(profileArrows, findsWidgets);
        await tester.tap(profileArrows.first);
        await tester.pumpAndSettle();

        // Verify CandidateProfileScreen
        expect(find.text('Profil Kandidat'), findsOneWidget);
        expect(find.text('Keahlian (Skills)'), findsOneWidget);
        expect(find.textContaining('Kirim Pesan Privat ke'), findsOneWidget);
      },
    );
  });
}
