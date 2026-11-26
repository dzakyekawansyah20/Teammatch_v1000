import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:team_match_mobile/core/constants/app_colors.dart';
import 'package:team_match_mobile/core/widgets/app_button.dart';
import 'package:team_match_mobile/core/widgets/availability_badge.dart';
import 'package:team_match_mobile/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:team_match_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:team_match_mobile/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:team_match_mobile/features/profile/domain/models/student_profile.dart';
import 'package:team_match_mobile/features/profile/presentation/providers/profile_provider.dart';
import 'package:team_match_mobile/features/projects/data/repositories/mock_invitation_repository.dart';
import 'package:team_match_mobile/features/projects/data/repositories/mock_join_request_repository.dart';
import 'package:team_match_mobile/features/projects/data/repositories/mock_project_repository.dart';
import 'package:team_match_mobile/features/projects/domain/models/project.dart';
import 'package:team_match_mobile/features/projects/presentation/providers/invitation_provider.dart';
import 'package:team_match_mobile/features/projects/presentation/providers/project_provider.dart';
import 'package:team_match_mobile/features/projects/presentation/widgets/invite_candidate_modal.dart';
import 'package:team_match_mobile/features/recommendations/data/repositories/mock_recommendation_repository.dart';
import 'package:team_match_mobile/features/recommendations/domain/models/recommendation.dart';
import 'package:team_match_mobile/features/recommendations/domain/services/saw_engine.dart';
import 'package:team_match_mobile/features/recommendations/presentation/providers/recommendation_provider.dart';
import 'package:team_match_mobile/features/recommendations/presentation/screens/candidate_profile_screen.dart';
import 'package:team_match_mobile/features/recommendations/presentation/screens/recommendations_screen.dart';
import 'package:team_match_mobile/features/recommendations/presentation/widgets/recommendation_card.dart';

void main() {
  group('TeamMatch Mobile Candidate Availability & Invitation Rules Test Suite', () {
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

    final studentTersedia = StudentProfile(
      id: 'student-tersedia-1',
      fullName: 'Mahasiswa Tersedia',
      studentNumberMock: '220101',
      studyProgram: 'TRPL',
      cohortYear: 2022,
      bio: 'Fokus mobile dev',
      skills: const ['Flutter', 'Dart', 'PHP'],
      interests: const ['Mobile'],
      portfolioLinks: const [],
      portfolioItems: const [],
      availability: 'Tersedia',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final studentTerbatas = StudentProfile(
      id: 'student-terbatas-2',
      fullName: 'Mahasiswa Terbatas',
      studentNumberMock: '220102',
      studyProgram: 'TRPL',
      cohortYear: 2022,
      bio: 'Waktu terbatas',
      skills: const ['Flutter', 'UI/UX'],
      interests: const ['Design'],
      portfolioLinks: const [],
      portfolioItems: const [],
      availability: 'Terbatas',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final studentSibuk = StudentProfile(
      id: 'student-sibuk-3',
      fullName: 'Mahasiswa Sibuk',
      studentNumberMock: '220103',
      studyProgram: 'TRPL',
      cohortYear: 2022,
      bio: 'Sedang magang',
      skills: const ['Flutter', 'Backend'],
      interests: const ['Cloud'],
      portfolioLinks: const [],
      portfolioItems: const [],
      availability: 'Sibuk',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final testProject = Project(
      id: 'project-test-100',
      ownerId: 'owner-me-999',
      title: 'Proyek Kolaborasi Mobile SAW',
      description: 'Pengujian ketersediaan rekomendasi anggota',
      category: 'Mobile Development',
      requiredSkills: const ['Flutter', 'PHP'],
      targetPrograms: const ['TRPL'],
      targetCohorts: const [2022],
      memberSlots: 5,
      filledSlots: 1,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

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

    Widget createTestApp(Widget child) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: authProv),
          ChangeNotifierProvider<ProfileProvider>.value(value: profileProv),
          ChangeNotifierProvider<ProjectProvider>.value(value: projectProv),
          ChangeNotifierProvider<InvitationProvider>.value(value: invProv),
          ChangeNotifierProvider<RecommendationProvider>.value(value: recProv),
        ],
        child: MaterialApp(
          home: Scaffold(body: child),
        ),
      );
    }

    testWidgets('1. Mahasiswa Tersedia: Indikator hijau & tombol Ajukan Undangan Tim aktif', (tester) async {
      final rec = Recommendation(
        candidateId: studentTersedia.id,
        projectId: testProject.id,
        criterionScores: {'availability': 1.0},
        normalizedScores: {'availability': 1.0},
        weightedContributions: {'availability': 0.15},
        totalScore: 0.88,
        explanation: 'Kandidat sangat cocok',
        generatedAt: DateTime.now(),
        candidateProfile: studentTersedia,
        candidateAvailability: 'Tersedia',
      );

      await tester.pumpWidget(
        createTestApp(
          RecommendationCard(
            rank: 1,
            recommendation: rec,
            candidate: studentTersedia,
            project: testProject,
            onChatPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check Name & AvailabilityBadge
      expect(find.text('Mahasiswa Tersedia'), findsOneWidget);
      expect(find.byType(AvailabilityBadge), findsOneWidget);
      expect(find.text('Tersedia'), findsOneWidget);

      // Verify availability badge color is green
      final textWidget = tester.widget<Text>(find.text('Tersedia'));
      expect(textWidget.style?.color, AppColors.success);

      // Verify active button
      final btnFinder = find.byKey(Key('btn_invite_candidate_${studentTersedia.id}'));
      expect(btnFinder, findsOneWidget);
      expect(find.text('Ajukan Undangan Tim'), findsOneWidget);

      final appButton = tester.widget<AppButton>(btnFinder);
      expect(appButton.onPressed != null, isTrue);
    });

    testWidgets('2. Mahasiswa Terbatas: Indikator kuning & tombol Ajukan Undangan Tim aktif', (tester) async {
      final rec = Recommendation(
        candidateId: studentTerbatas.id,
        projectId: testProject.id,
        criterionScores: {'availability': 0.6},
        normalizedScores: {'availability': 0.6},
        weightedContributions: {'availability': 0.09},
        totalScore: 0.75,
        explanation: 'Kandidat cocok dengan ketersediaan terbatas',
        generatedAt: DateTime.now(),
        candidateProfile: studentTerbatas,
        candidateAvailability: 'Terbatas',
      );

      await tester.pumpWidget(
        createTestApp(
          RecommendationCard(
            rank: 2,
            recommendation: rec,
            candidate: studentTerbatas,
            project: testProject,
            onChatPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check Name & AvailabilityBadge
      expect(find.text('Mahasiswa Terbatas'), findsOneWidget);
      expect(find.byType(AvailabilityBadge), findsOneWidget);
      expect(find.text('Terbatas'), findsOneWidget);

      // Verify availability badge color is warning (kuning)
      final textWidget = tester.widget<Text>(find.text('Terbatas'));
      expect(textWidget.style?.color, AppColors.warning);

      // Verify active button
      final btnFinder = find.byKey(Key('btn_invite_candidate_${studentTerbatas.id}'));
      expect(btnFinder, findsOneWidget);
      expect(find.text('Ajukan Undangan Tim'), findsOneWidget);

      final appButton = tester.widget<AppButton>(btnFinder);
      expect(appButton.onPressed != null, isTrue);
    });

    testWidgets('3. Mahasiswa Sibuk: Tetap muncul dengan indikator merah & tombol Tidak Menerima Ajakan nonaktif', (tester) async {
      final rec = Recommendation(
        candidateId: studentSibuk.id,
        projectId: testProject.id,
        criterionScores: {'availability': 0.2},
        normalizedScores: {'availability': 0.2},
        weightedContributions: {'availability': 0.03},
        totalScore: 0.60,
        explanation: 'Kandidat dengan ketersediaan sibuk',
        generatedAt: DateTime.now(),
        candidateProfile: studentSibuk,
        candidateAvailability: 'Sibuk',
      );

      await tester.pumpWidget(
        createTestApp(
          RecommendationCard(
            rank: 3,
            recommendation: rec,
            candidate: studentSibuk,
            project: testProject,
            onChatPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check Name & AvailabilityBadge
      expect(find.text('Mahasiswa Sibuk'), findsOneWidget);
      expect(find.byType(AvailabilityBadge), findsOneWidget);
      expect(find.text('Sibuk'), findsOneWidget);

      // Verify availability badge color is error (merah)
      final textWidget = tester.widget<Text>(find.text('Sibuk'));
      expect(textWidget.style?.color, AppColors.error);

      // Verify button changes to "Tidak Menerima Ajakan" and is disabled
      final busyBtnFinder = find.byKey(Key('btn_busy_candidate_${studentSibuk.id}'));
      expect(busyBtnFinder, findsOneWidget);
      expect(find.text('Tidak Menerima Ajakan'), findsOneWidget);
      expect(find.text('Ajukan Undangan Tim'), findsNothing);

      final appButton = tester.widget<AppButton>(busyBtnFinder);
      expect(appButton.onPressed, isNull);
    });

    testWidgets('4. Tombol mahasiswa Sibuk tidak dapat ditekan & showInviteCandidateModal dicegah', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  key: const Key('try_invite_sibuk_button'),
                  onPressed: () {
                    showInviteCandidateModal(
                      context,
                      candidate: studentSibuk,
                      project: testProject,
                    );
                  },
                  child: const Text('Try Invite'),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap direct trigger
      await tester.tap(find.byKey(const Key('try_invite_sibuk_button')));
      await tester.pump();

      // Check that rejection snackbar is displayed and modal does not open
      expect(find.textContaining('Mahasiswa sedang berstatus Sibuk dan tidak menerima ajakan bergabung'), findsOneWidget);
      expect(find.text('Kirim Undangan Sekarang'), findsNothing);
    });

    testWidgets('5. Mahasiswa Tersedia dapat memicu modal undangan', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          Builder(
            builder: (context) {
              return ElevatedButton(
                key: const Key('trigger_invite_modal'),
                onPressed: () {
                  showInviteCandidateModal(
                    context,
                    candidate: studentTersedia,
                    project: testProject,
                  );
                },
                child: const Text('Open Modal'),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('trigger_invite_modal')));
      await tester.pumpAndSettle();

      // Modal is open
      expect(find.text('Ajukan Undangan Tim'), findsOneWidget);
      expect(find.textContaining('Undang Mahasiswa Tersedia untuk berkolaborasi'), findsOneWidget);
      expect(find.text('Kirim Undangan Sekarang'), findsOneWidget);
    });

    testWidgets('6. Mahasiswa Terbatas dapat memicu modal undangan', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          Builder(
            builder: (context) {
              return ElevatedButton(
                key: const Key('trigger_invite_modal_terbatas'),
                onPressed: () {
                  showInviteCandidateModal(
                    context,
                    candidate: studentTerbatas,
                    project: testProject,
                  );
                },
                child: const Text('Open Modal Terbatas'),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('trigger_invite_modal_terbatas')));
      await tester.pumpAndSettle();

      // Modal is open
      expect(find.text('Ajukan Undangan Tim'), findsOneWidget);
      expect(find.textContaining('Undang Mahasiswa Terbatas untuk berkolaborasi'), findsOneWidget);
      expect(find.text('Kirim Undangan Sekarang'), findsOneWidget);
    });

    testWidgets('7. Integrasi API: Deserialisasi status ketersediaan dinamis dari JSON Laravel', (tester) async {
      final jsonApiResponse = {
        'candidate_id': '456',
        'project_id': '10',
        'name': 'Kandidat API Laravel',
        'nim': 'NIM456',
        'prodi': 'TRPL',
        'cohort': 2023,
        'availability': 'Sibuk',
        'skills': ['Dart', 'PostgreSQL'],
        'score': 0.792,
        'criterion_scores': {'availability': 0.2},
        'normalized_scores': {'availability': 0.2},
        'weighted_contributions': {'availability': 0.03},
        'explanation': 'Skor dari API',
        'generated_at': '2026-11-26T10:00:00.000Z',
      };

      final rec = Recommendation.fromJson(jsonApiResponse);
      expect(rec.candidateId, '456');
      expect(rec.candidateAvailability, 'Sibuk');
      expect(rec.candidateProfile, isNotNull);
      expect(rec.candidateProfile!.fullName, 'Kandidat API Laravel');
      expect(rec.candidateProfile!.availability, 'Sibuk');
    });

    testWidgets('8. SAW Engine: Nilai C4 availability konsisten (Tersedia=1.0, Terbatas=0.6, Sibuk=0.2) & Sibuk tidak dihapus', (tester) async {
      final candidates = [studentTersedia, studentTerbatas, studentSibuk];
      final ranked = SawEngine.rankCandidates(
        candidates: candidates,
        project: testProject,
      );

      expect(ranked.length, 3); // Ketiga kandidat tetap muncul
      final rowTersedia = ranked.firstWhere((r) => r.candidateId == studentTersedia.id);
      final rowTerbatas = ranked.firstWhere((r) => r.candidateId == studentTerbatas.id);
      final rowSibuk = ranked.firstWhere((r) => r.candidateId == studentSibuk.id);

      expect(rowTersedia.criterionScores['availability'], 1.0);
      expect(rowTerbatas.criterionScores['availability'], 0.6);
      expect(rowSibuk.criterionScores['availability'], 0.2);

      expect(rowTersedia.candidateAvailability, 'Tersedia');
      expect(rowTerbatas.candidateAvailability, 'Terbatas');
      expect(rowSibuk.candidateAvailability, 'Sibuk');
    });

    testWidgets('9. CandidateProfileScreen: Menampilkan badge & menonaktifkan tombol jika berstatus Sibuk', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          CandidateProfileScreen(candidate: studentSibuk),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AvailabilityBadge), findsOneWidget);
      expect(find.text('Sibuk'), findsOneWidget);

      final inviteBtnFinder = find.byKey(const Key('candidate_profile_invite_button'));
      expect(inviteBtnFinder, findsOneWidget);
      expect(find.text('Tidak Menerima Ajakan'), findsOneWidget);

      final appButton = tester.widget<AppButton>(inviteBtnFinder);
      expect(appButton.onPressed, isNull);
    });

    testWidgets('10. RecommendationsScreen: Memuat dan merender daftar rekomendasi dengan benar', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          RecommendationsScreen(initialProject: testProject),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rekomendasi Anggota Tim'), findsOneWidget);
      // Minimal satu rekomendasi muncul
      expect(find.byType(RecommendationCard), findsWidgets);
    });
  });
}
