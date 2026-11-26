import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:team_match_mobile/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:team_match_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:team_match_mobile/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:team_match_mobile/features/profile/presentation/providers/profile_provider.dart';
import 'package:team_match_mobile/features/projects/data/repositories/mock_invitation_repository.dart';
import 'package:team_match_mobile/features/projects/data/repositories/mock_join_request_repository.dart';
import 'package:team_match_mobile/features/projects/data/repositories/mock_project_repository.dart';
import 'package:team_match_mobile/features/projects/presentation/providers/invitation_provider.dart';
import 'package:team_match_mobile/features/projects/presentation/providers/project_provider.dart';
import 'package:team_match_mobile/features/projects/presentation/screens/invitations_screen.dart';
import 'package:team_match_mobile/features/recommendations/data/repositories/mock_recommendation_repository.dart';
import 'package:team_match_mobile/features/recommendations/presentation/providers/recommendation_provider.dart';
import 'package:team_match_mobile/features/recommendations/presentation/screens/recommendations_screen.dart';

void main() {
  group('SAW Recommendations & Team Invitation System Tests', () {
    late MockAuthRepository mockAuthRepo;
    late MockProfileRepository mockProfileRepo;
    late MockProjectRepository mockProjectRepo;
    late MockJoinRequestRepository mockJoinReqRepo;
    late MockInvitationRepository mockInvitationRepo;
    late MockRecommendationRepository mockRecRepo;

    late ProfileProvider profileProv;
    late ProjectProvider projectProv;
    late InvitationProvider invProv;
    late RecommendationProvider recProv;
    late AuthProvider authProv;

    setUp(() async {
      mockAuthRepo = MockAuthRepository();
      mockProfileRepo = MockProfileRepository();
      mockProjectRepo = MockProjectRepository();
      mockJoinReqRepo = MockJoinRequestRepository();
      mockInvitationRepo = MockInvitationRepository();
      mockRecRepo = MockRecommendationRepository();

      profileProv = ProfileProvider(profileRepository: mockProfileRepo);
      await profileProv.loadAllProfiles();

      projectProv = ProjectProvider(
        projectRepository: mockProjectRepo,
        joinRequestRepository: mockJoinReqRepo,
      );
      await projectProv.fetchProjects();

      invProv = InvitationProvider(repository: mockInvitationRepo);
      recProv = RecommendationProvider(recommendationRepository: mockRecRepo);
      authProv = AuthProvider(
        authRepository: mockAuthRepo,
        profileRepository: mockProfileRepo,
      );
      await authProv.login('ahmad.fauzan@student.ac.id', 'password123');
    });

    Widget createTestWidget(Widget child) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: authProv),
          ChangeNotifierProvider<ProfileProvider>.value(value: profileProv),
          ChangeNotifierProvider<ProjectProvider>.value(value: projectProv),
          ChangeNotifierProvider<InvitationProvider>.value(value: invProv),
          ChangeNotifierProvider<RecommendationProvider>.value(value: recProv),
        ],
        child: MaterialApp(home: child),
      );
    }

    testWidgets(
      '1. RecommendationsScreen renders 4 preset choice chips and switches presets',
      (tester) async {
        final projects = projectProv.projects;
        final targetProject = projects.first;

        await tester.pumpWidget(
          createTestWidget(
            RecommendationsScreen(initialProject: targetProject),
          ),
        );
        await tester.pumpAndSettle();

        // Check title and notice banner
        expect(find.text('Rekomendasi Anggota Tim'), findsOneWidget);
        expect(
          find.textContaining('Perankingan dihitung berdasarkan bobot preset'),
          findsOneWidget,
        );

        // Check all 4 presets chips exist
        expect(
          find.byKey(const Key('preset_chip_Standar Berimbang')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('preset_chip_Fokus Akademik')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('preset_chip_Fokus Portofolio')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('preset_chip_Fokus Keahlian')),
          findsOneWidget,
        );

        // Select 'Fokus Keahlian'
        final chipKeahlian = find.byKey(
          const Key('preset_chip_Fokus Keahlian'),
        );
        await tester.ensureVisible(chipKeahlian);
        await tester.tap(chipKeahlian);
        await tester.pumpAndSettle();

        // Notice banner updates to Fokus Keahlian
        expect(
          find.textContaining('Fokus Keahlian: Skill (50%)'),
          findsOneWidget,
        );

        // Select 'Fokus Portofolio'
        final chipPorto = find.byKey(const Key('preset_chip_Fokus Portofolio'));
        await tester.ensureVisible(chipPorto);
        await tester.tap(chipPorto);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Fokus Portofolio: Skill (20%)'),
          findsOneWidget,
        );
        expect(find.textContaining('Portofolio (50%)'), findsOneWidget);
      },
    );

    testWidgets(
      '2. RecommendationsScreen cards display rank, candidate details, and invite button',
      (tester) async {
        tester.view.physicalSize = const Size(800, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final projects = projectProv.projects;
        final targetProject = projects.first;

        await tester.pumpWidget(
          createTestWidget(
            RecommendationsScreen(initialProject: targetProject),
          ),
        );
        await tester.pumpAndSettle();

        // Verify #1 rank appears
        expect(find.text('#1'), findsOneWidget);
        expect(find.text('Kecocokan'), findsWidgets);

        // Verify 'Ajukan Undangan Tim' button exists on cards
        final inviteButtons = find.widgetWithText(
          ElevatedButton,
          'Ajukan Undangan Tim',
        );
        expect(inviteButtons, findsWidgets);

        // Tap 'Ajukan Undangan Tim' on the first candidate
        await tester.ensureVisible(inviteButtons.first);
        await tester.pumpAndSettle();
        await tester.tap(inviteButtons.first);
        await tester.pumpAndSettle();

        // Verify bottom sheet modal opened
        expect(find.text('Ajukan Undangan Tim'), findsWidgets);
        expect(
          find.byKey(const Key('send_invitation_submit_button')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '3. InvitationsScreen displays incoming and outgoing invitations with action buttons',
      (tester) async {
        await tester.pumpWidget(createTestWidget(const InvitationsScreen()));
        await tester.pumpAndSettle();

        // Verify tab headers
        expect(find.text('Undangan Masuk'), findsOneWidget);
        expect(find.text('Undangan Keluar'), findsOneWidget);

        // In tab 1 (Undangan Masuk): pending invitation has quick 'Terima' and 'Tolak' buttons
        expect(find.byKey(const Key('btn_accept_inv_inv-1')), findsOneWidget);
        expect(find.byKey(const Key('btn_decline_inv_inv-1')), findsOneWidget);

        // Switch to Tab 2: 'Undangan Keluar'
        await tester.tap(find.text('Undangan Keluar'));
        await tester.pumpAndSettle();

        // Verify 'Batalkan Undangan' button exists for pending sent invitations
        final cancelButtons = find.widgetWithText(
          OutlinedButton,
          'Batalkan Undangan',
        );
        expect(cancelButtons, findsWidgets);

        // Tap 'Batalkan Undangan'
        await tester.tap(cancelButtons.first);
        await tester.pumpAndSettle();

        // Verify confirmation dialog appears
        expect(find.text('Ya, Batalkan'), findsOneWidget);
        await tester.tap(find.text('Ya, Batalkan'));
        await tester.pumpAndSettle();

        // Verify snackbar confirmed
        expect(find.text('Undangan berhasil dibatalkan.'), findsOneWidget);
      },
    );
  });
}
