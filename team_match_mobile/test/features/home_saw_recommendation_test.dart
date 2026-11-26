import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_match_mobile/app/app.dart';
import 'package:team_match_mobile/app/router.dart';
import 'package:team_match_mobile/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:team_match_mobile/features/discovery/presentation/screens/discovery_screen.dart';
import 'package:team_match_mobile/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:team_match_mobile/features/recommendations/data/repositories/mock_recommendation_repository.dart';

void main() {
  group('Home SAW Project Recommendation Tests', () {
    testWidgets(
      'Home tab renders SAW project recommendations with match badges, matched skills, and no emojis',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(400, 950));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          TeamMatchApp(
            authRepository: MockAuthRepository(),
            profileRepository: MockProfileRepository(),
            recommendationRepository: MockRecommendationRepository(),
            initialRoute: AppRoutes.mainShell,
          ),
        );
        await tester.pumpAndSettle();

        // 1. Verifikasi Header Rekomendasi Proyek
        expect(find.text('Rekomendasi Proyek'), findsOneWidget);
        expect(
          find.text('Disesuaikan dengan keahlian & profilmu (SPK SAW)'),
          findsOneWidget,
        );

        // 2. Verifikasi Adanya Badge Persentase Kecocokan SAW (e.g., "...% Cocok")
        final matchBadgeFinder = find.byIcon(Icons.verified_rounded);
        expect(matchBadgeFinder, findsWidgets);

        // 3. Verifikasi Terdapat Tag Skill yang Dicocokkan (Checkmark Icon)
        final matchedSkillIconFinder = find.byIcon(Icons.check_circle_rounded);
        expect(matchedSkillIconFinder, findsWidgets);

        // 4. Verifikasi Tombol "Lihat Semua" Berfungsi ke Tab Discovery
        final seeAllFinder = find.byKey(const Key('btn_home_see_all_projects'));
        expect(seeAllFinder, findsOneWidget);
        await tester.tap(seeAllFinder);
        await tester.pumpAndSettle();

        // Harus berpindah ke DiscoveryScreen (Tab 1)
        expect(find.byType(DiscoveryScreen), findsOneWidget);

        // 5. Verifikasi bahwa tidak ada satupun emoji pada teks yang dirender
        final textWidgets = tester.widgetList<Text>(find.byType(Text));
        final emojiRegex = RegExp(
          r'[\u{1F300}-\u{1F5FF}\u{1F600}-\u{1F64F}\u{1F680}-\u{1F6FF}\u{1F700}-\u{1F77F}\u{1F780}-\u{1F7FF}\u{1F800}-\u{1F8FF}\u{1F900}-\u{1F9FF}\u{1FA00}-\u{1FA6F}\u{1FA70}-\u{1FAFF}\u{2600}-\u{26FF}\u{2700}-\u{27BF}]',
          unicode: true,
        );

        for (final textWidget in textWidgets) {
          final text = textWidget.data ?? '';
          expect(
            emojiRegex.hasMatch(text),
            isFalse,
            reason: 'Ditemukan emoji terlarang pada teks: "$text"',
          );
        }
      },
    );
  });
}
