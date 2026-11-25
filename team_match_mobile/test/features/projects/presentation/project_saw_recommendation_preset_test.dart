import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:team_match_mobile/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:team_match_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:team_match_mobile/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:team_match_mobile/features/profile/domain/models/portfolio_item.dart';
import 'package:team_match_mobile/features/profile/domain/models/student_profile.dart';
import 'package:team_match_mobile/features/profile/presentation/providers/profile_provider.dart';
import 'package:team_match_mobile/features/projects/data/repositories/mock_join_request_repository.dart';
import 'package:team_match_mobile/features/projects/data/repositories/mock_project_repository.dart';
import 'package:team_match_mobile/features/projects/domain/models/project.dart';
import 'package:team_match_mobile/features/projects/presentation/providers/project_provider.dart';
import 'package:team_match_mobile/features/projects/presentation/screens/project_form_screen.dart';
import 'package:team_match_mobile/features/recommendations/domain/services/saw_engine.dart';

void main() {
  group('Project SAW Recommendation Presets & Criteria Tests', () {
    Widget buildTestableWidget({Project? project}) {
      final mockAuthRepo = MockAuthRepository();
      final mockProjectRepo = MockProjectRepository();
      final mockProfileRepo = MockProfileRepository();
      final mockJoinReqRepo = MockJoinRequestRepository();

      return MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(
            create: (_) => AuthProvider(
              authRepository: mockAuthRepo,
              profileRepository: mockProfileRepo,
            ),
          ),
          ChangeNotifierProvider<ProjectProvider>(
            create: (_) => ProjectProvider(
              projectRepository: mockProjectRepo,
              joinRequestRepository: mockJoinReqRepo,
            ),
          ),
          ChangeNotifierProvider<ProfileProvider>(
            create: (_) => ProfileProvider(profileRepository: mockProfileRepo),
          ),
        ],
        child: MaterialApp(
          home: ProjectFormScreen(project: project),
        ),
      );
    }

    test('1. SAW Engine default criteria consists of strictly 5 criteria with NO Minat', () {
      final criteria = SawEngine.defaultCriteria;
      expect(criteria.length, equals(5));

      final keys = criteria.map((c) => c.key).toList();
      expect(keys, contains('skill_match'));
      expect(keys, contains('gpa'));
      expect(keys, contains('study_program_match'));
      expect(keys, contains('availability'));
      expect(keys, contains('experience'));
      expect(keys.contains('interest_match'), isFalse);
    });

    test('2. All 4 official presets have exact weights summing strictly to 1.00 (100%)', () {
      final presets = SawEngine.defaultWeightPresets;

      // A. Standar Berimbang
      final standar = presets['Standar Berimbang']!;
      expect(standar['skill_match'], equals(0.30));
      expect(standar['study_program_match'], equals(0.25));
      expect(standar['availability'], equals(0.15));
      expect(standar['experience'], equals(0.25));
      expect(standar['gpa'], equals(0.05));
      final sumStandar = standar.values.fold<double>(0.0, (acc, v) => acc + v);
      expect(sumStandar, closeTo(1.0, 0.0001));

      // B. Fokus Akademik
      final akademik = presets['Fokus Akademik']!;
      expect(akademik['skill_match'], equals(0.20));
      expect(akademik['study_program_match'], equals(0.35));
      expect(akademik['availability'], equals(0.10));
      expect(akademik['experience'], equals(0.15));
      expect(akademik['gpa'], equals(0.20));
      final sumAkademik = akademik.values.fold<double>(0.0, (acc, v) => acc + v);
      expect(sumAkademik, closeTo(1.0, 0.0001));

      // C. Fokus Portofolio
      final portofolio = presets['Fokus Portofolio']!;
      expect(portofolio['skill_match'], equals(0.20));
      expect(portofolio['study_program_match'], equals(0.10));
      expect(portofolio['availability'], equals(0.10));
      expect(portofolio['experience'], equals(0.50));
      expect(portofolio['gpa'], equals(0.10));
      final sumPorto = portofolio.values.fold<double>(0.0, (acc, v) => acc + v);
      expect(sumPorto, closeTo(1.0, 0.0001));

      // D. Fokus Keahlian
      final keahlian = presets['Fokus Keahlian']!;
      expect(keahlian['skill_match'], equals(0.50));
      expect(keahlian['study_program_match'], equals(0.15));
      expect(keahlian['availability'], equals(0.15));
      expect(keahlian['experience'], equals(0.15));
      expect(keahlian['gpa'], equals(0.05));
      final sumKeahlian = keahlian.values.fold<double>(0.0, (acc, v) => acc + v);
      expect(sumKeahlian, closeTo(1.0, 0.0001));
    });

    test('3. Portfolio verification scoring adheres strictly to 0, 25, 100 criteria rules', () {
      final project = Project(
        id: 'proj-test',
        ownerId: 'owner-1',
        title: 'Proyek Uji',
        description: 'Deskripsi Uji',
        category: 'Software Dev',
        requiredSkills: const ['Flutter'],
        targetPrograms: const ['TRPL'],
        targetCohorts: const [2022],
        memberSlots: 3,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Candidate with verified portfolio -> score 1.0 (100)
      final candVerified = StudentProfile(
        id: 'c-verif',
        fullName: 'Mahasiswa Verified',
        studentNumberMock: '220101001',
        studyProgram: 'TRPL',
        cohortYear: 2022,
        bio: 'Bio mahasiswa verified',
        gpa: 3.5,
        skills: const ['Flutter'],
        interests: const [],
        availability: 'Tersedia',
        portfolioItems: [
          PortfolioItem(
            id: 'p-1',
            title: 'Karya 1',
            verificationStatus: 'verified',
          ),
        ],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final rawVerified = SawEngine.computeRawScores(candVerified, project);
      expect(rawVerified['experience'], equals(1.0));

      // Candidate with pending/unverified portfolio -> score 0.25 (25)
      final candPending = StudentProfile(
        id: 'c-pend',
        fullName: 'Mahasiswa Pending',
        studentNumberMock: '220101002',
        studyProgram: 'TRPL',
        cohortYear: 2022,
        bio: 'Bio mahasiswa pending',
        gpa: 3.5,
        skills: const ['Flutter'],
        interests: const [],
        availability: 'Tersedia',
        portfolioItems: [
          PortfolioItem(
            id: 'p-2',
            title: 'Karya 2',
            verificationStatus: 'pending',
          ),
        ],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final rawPending = SawEngine.computeRawScores(candPending, project);
      expect(rawPending['experience'], equals(0.25));

      // Candidate with revision status -> score 0.0 (0)
      final candRevision = StudentProfile(
        id: 'c-rev',
        fullName: 'Mahasiswa Revisi',
        studentNumberMock: '220101003',
        studyProgram: 'TRPL',
        cohortYear: 2022,
        bio: 'Bio mahasiswa revisi',
        gpa: 3.5,
        skills: const ['Flutter'],
        interests: const [],
        availability: 'Tersedia',
        portfolioItems: [
          PortfolioItem(
            id: 'p-3',
            title: 'Karya 3',
            verificationStatus: 'revision',
          ),
        ],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final rawRevision = SawEngine.computeRawScores(candRevision, project);
      expect(rawRevision['experience'], equals(0.0));
    });

    testWidgets('4. ProjectFormScreen renders 4 presets, selects each preset, and updates 5 criteria details to 100%', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      // Verify title & total 100%
      expect(find.text('Pengaturan Rekomendasi Anggota'), findsOneWidget);
      expect(find.text('Total: 100%'), findsOneWidget);

      // Verify 4 preset chips exist
      expect(find.byKey(const Key('preset_chip_Standar Berimbang')), findsOneWidget);
      expect(find.byKey(const Key('preset_chip_Fokus Akademik')), findsOneWidget);
      expect(find.byKey(const Key('preset_chip_Fokus Portofolio')), findsOneWidget);
      expect(find.byKey(const Key('preset_chip_Fokus Keahlian')), findsOneWidget);

      // Default is Standar Berimbang (Skill 30%, IPK 5%, Program Studi 25%, Waktu 15%, Portofolio 25%)
      expect(find.text('Skill — 30%'), findsOneWidget);
      expect(find.text('IPK — 5%'), findsOneWidget);
      expect(find.text('Program Studi — 25%'), findsOneWidget);
      expect(find.text('Ketersediaan Waktu — 15%'), findsOneWidget);
      expect(find.text('Portofolio — 25%'), findsOneWidget);
      expect(find.text('Minat'), findsNothing);

      // Tap 'Fokus Akademik'
      await tester.tap(find.byKey(const Key('preset_chip_Fokus Akademik')));
      await tester.pumpAndSettle();

      // Verify Fokus Akademik weights: Skill 20%, IPK 20%, Prodi 35%, Waktu 10%, Portofolio 15%
      expect(find.text('Total: 100%'), findsOneWidget);
      expect(find.text('Skill — 20%'), findsOneWidget);
      expect(find.text('IPK — 20%'), findsOneWidget);
      expect(find.text('Program Studi — 35%'), findsOneWidget);
      expect(find.text('Ketersediaan Waktu — 10%'), findsOneWidget);
      expect(find.text('Portofolio — 15%'), findsOneWidget);

      // Tap 'Fokus Portofolio'
      await tester.tap(find.byKey(const Key('preset_chip_Fokus Portofolio')));
      await tester.pumpAndSettle();

      // Verify Fokus Portofolio weights: Skill 20%, IPK 10%, Prodi 10%, Waktu 10%, Portofolio 50%
      expect(find.text('Total: 100%'), findsOneWidget);
      expect(find.text('Skill — 20%'), findsOneWidget);
      expect(find.text('IPK — 10%'), findsOneWidget);
      expect(find.text('Program Studi — 10%'), findsOneWidget);
      expect(find.text('Ketersediaan Waktu — 10%'), findsOneWidget);
      expect(find.text('Portofolio — 50%'), findsOneWidget);

      // Tap 'Fokus Keahlian'
      await tester.tap(find.byKey(const Key('preset_chip_Fokus Keahlian')));
      await tester.pumpAndSettle();

      // Verify Fokus Keahlian weights: Skill 50%, IPK 5%, Prodi 15%, Waktu 15%, Portofolio 15%
      expect(find.text('Total: 100%'), findsOneWidget);
      expect(find.text('Skill — 50%'), findsOneWidget);
      expect(find.text('IPK — 5%'), findsOneWidget);
      expect(find.text('Program Studi — 15%'), findsOneWidget);
      expect(find.text('Ketersediaan Waktu — 15%'), findsOneWidget);
      expect(find.text('Portofolio — 15%'), findsOneWidget);
    });

    testWidgets('5. ProjectFormScreen reloads saved preset when editing an existing project', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final existingProject = Project(
        id: 'proj-porto',
        ownerId: 'owner-1',
        title: 'Proyek Fokus Portofolio',
        description: 'Proyek dengan fokus portofolio',
        category: 'UI/UX Design',
        requiredSkills: const ['Figma'],
        targetPrograms: const ['TRPL'],
        targetCohorts: const [2022],
        memberSlots: 4,
        preset: 'Fokus Portofolio',
        criteriaWeights: const {
          'skill_match': 0.20,
          'study_program_match': 0.10,
          'availability': 0.10,
          'experience': 0.50,
          'gpa': 0.10,
        },
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(buildTestableWidget(project: existingProject));
      await tester.pumpAndSettle();

      // Verify preset 'Fokus Portofolio' is loaded and active
      final ChoiceChip portoChip = tester.widget(
        find.byKey(const Key('preset_chip_Fokus Portofolio')),
      );
      expect(portoChip.selected, isTrue);

      expect(find.text('Portofolio — 50%'), findsOneWidget);
      expect(find.text('Skill — 20%'), findsOneWidget);
      expect(find.text('Total: 100%'), findsOneWidget);
    });
  });
}
