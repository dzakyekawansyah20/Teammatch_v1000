import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_match_mobile/app/app.dart';
import 'package:team_match_mobile/app/router.dart';
import 'package:team_match_mobile/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:team_match_mobile/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:team_match_mobile/features/profile/domain/models/student_profile.dart';
import 'package:team_match_mobile/features/projects/domain/models/project.dart';
import 'package:team_match_mobile/features/projects/presentation/screens/project_detail_screen.dart';
import 'package:team_match_mobile/features/recommendations/domain/models/project_recommendation.dart';
import 'package:team_match_mobile/features/recommendations/domain/models/recommendation.dart';
import 'package:team_match_mobile/features/recommendations/domain/repositories/recommendation_repository.dart';
import 'package:team_match_mobile/features/recommendations/domain/services/saw_engine.dart';

class FakeRecommendationRepo implements RecommendationRepository {
  List<ProjectRecommendation> resultProjects = [];
  bool shouldThrow = false;
  String? lastRequestedStudentId;

  @override
  Future<List<ProjectRecommendation>> getProjectRecommendationsForStudent({
    required String studentId,
  }) async {
    lastRequestedStudentId = studentId;
    if (shouldThrow) {
      throw Exception('Gagal menghubungi server Laravel');
    }
    return resultProjects;
  }

  @override
  Future<List<Recommendation>> getRecommendationsForProject({
    required Project project,
    required List<StudentProfile> allCandidates,
    String? preset,
    Map<String, double>? customWeights,
  }) async {
    final eligibleCandidates = allCandidates
        .where((c) => c.id != project.ownerId)
        .toList();

    List<CriterionConfig>? customCriteria;
    if (customWeights != null) {
      customCriteria = SawEngine.defaultCriteria.map((c) {
        return CriterionConfig(
          key: c.key,
          label: c.label,
          weight: customWeights[c.key] ?? c.weight,
          type: c.type,
        );
      }).toList();
    } else if (preset != null &&
        SawEngine.defaultWeightPresets.containsKey(preset)) {
      final weights = SawEngine.defaultWeightPresets[preset]!;
      customCriteria = SawEngine.defaultCriteria.map((c) {
        return CriterionConfig(
          key: c.key,
          label: c.label,
          weight: weights[c.key] ?? c.weight,
          type: c.type,
        );
      }).toList();
    }

    return SawEngine.rankCandidates(
      candidates: eligibleCandidates,
      project: project,
      criteria: customCriteria ?? SawEngine.defaultCriteria,
    );
  }
}

void main() {
  group('Mobile Home SAW Recommendation Comprehensive Tests', () {
    test('ProjectRecommendation.fromApiJson correctly parses all Laravel SAW fields', () {
      final json = {
        'project_id': '42',
        'title': 'Sistem IoT Pertanian Cerdas',
        'description': 'Monitoring suhu dan kelembaban tanaman otomatis',
        'category': 'IoT & Embedded',
        'owner_id': '5',
        'owner_name': 'Pak Hendra',
        'prodi': 'TRPL',
        'member_slots': 5,
        'filled_slots': 2,
        'remaining_slots': 3,
        'required_skills': ['Flutter', 'IoT', 'Python'],
        'min_gpa': 3.25,
        'score': 0.8925,
        'match_percentage': 89,
        'matched_skills': ['Flutter'],
        'match_reason': 'Cocok pada keahlian Flutter, Program Studi TRPL, dan sisa kapasitas 3 slot.',
        'raw_values': {
          'c1_skill': 0.3333,
          'c2_ipk': 3.5,
          'c3_prodi': 1.0,
          'c4_slot': 3.0,
        },
        'normalized_values': {
          'c1_skill': 0.5,
          'c2_ipk': 0.9,
          'c3_prodi': 1.0,
          'c4_slot': 0.75,
        },
      };

      final rec = ProjectRecommendation.fromApiJson(json);

      expect(rec.project.id, '42');
      expect(rec.project.title, 'Sistem IoT Pertanian Cerdas');
      expect(rec.project.description, 'Monitoring suhu dan kelembaban tanaman otomatis');
      expect(rec.project.prodi, 'TRPL');
      expect(rec.project.minGpa, 3.25);
      expect(rec.project.memberSlots, 5);
      expect(rec.project.filledSlots, 2);
      expect(rec.project.remainingSlots, 3);
      expect(rec.score, 0.8925);
      expect(rec.matchPercentage, 89);
      expect(rec.matchedSkills, ['Flutter']);
      expect(rec.matchReason, contains('Cocok pada keahlian Flutter'));
      expect(rec.criterionScores['c1_skill'], 0.3333);
      expect(rec.normalizedScores['c4_slot'], 0.75);
    });

    Widget createTestableWidget({
      required FakeRecommendationRepo recRepo,
    }) {
      return TeamMatchApp(
        authRepository: MockAuthRepository(),
        profileRepository: MockProfileRepository(),
        recommendationRepository: recRepo,
        initialRoute: AppRoutes.mainShell,
      );
    }

    testWidgets('Renders recommended project cards with all required criteria information', (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 950));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final recRepo = FakeRecommendationRepo();
      recRepo.resultProjects = [
        ProjectRecommendation(
          project: Project(
            id: 'proj-1',
            ownerId: 'owner-1',
            title: 'Aplikasi Manajemen Sampah Pintar',
            description: 'Aplikasi mobile untuk pelaporan dan pemilahan sampah',
            category: 'Mobile App',
            requiredSkills: const ['Flutter', 'Dart', 'Firebase'],
            targetPrograms: const ['TRPL'],
            targetCohorts: const [2022],
            memberSlots: 4,
            filledSlots: 1,
            prodi: 'TRPL',
            minGpa: 3.0,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
          score: 0.92,
          criterionScores: const {'c1_skill': 1.0, 'c2_ipk': 3.5, 'c3_prodi': 1.0, 'c4_slot': 3.0},
          normalizedScores: const {'c1_skill': 1.0, 'c2_ipk': 0.9, 'c3_prodi': 1.0, 'c4_slot': 1.0},
          weightedContributions: const {'c1_skill': 0.35, 'c2_ipk': 0.225, 'c3_prodi': 0.2, 'c4_slot': 0.2},
          matchReason: 'Kesesuaian tinggi pada skill Flutter dan prodi TRPL',
          matchedSkills: const ['Flutter', 'Dart'],
        ),
      ];

      await tester.pumpWidget(createTestableWidget(recRepo: recRepo));
      await tester.pumpAndSettle();

      // Verifikasi student ID diteruskan ke repository
      expect(recRepo.lastRequestedStudentId, isNotNull);

      // 1. Judul & Deskripsi Proyek
      expect(find.text('Aplikasi Manajemen Sampah Pintar'), findsOneWidget);
      expect(find.text('Aplikasi mobile untuk pelaporan dan pemilahan sampah'), findsOneWidget);

      // 2. Kriteria SAW: Prodi & Min IPK
      expect(find.textContaining('Prodi: TRPL'), findsOneWidget);
      expect(find.textContaining('Min. IPK 3.00'), findsOneWidget);

      // 3. Slot Anggota (Filled, Member, Sisa)
      expect(find.text('1/4 (Sisa 3 Slot)'), findsOneWidget);

      // 4. Skor SAW & Alasan kecocokan
      expect(find.text('92% Cocok'), findsOneWidget);
      expect(find.text('Kesesuaian tinggi pada skill Flutter dan prodi TRPL'), findsOneWidget);

      // 5. Navigasi ke detail saat kartu ditekan
      await tester.tap(find.text('Aplikasi Manajemen Sampah Pintar'));
      await tester.pumpAndSettle();
      expect(find.byType(ProjectDetailScreen), findsOneWidget);
    });

    testWidgets('Renders empty state when 0 eligible recommendations (e.g. all full)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 950));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final recRepo = FakeRecommendationRepo();
      recRepo.resultProjects = []; // Kosong karena seluruh proyek penuh / tidak lolos filter

      await tester.pumpWidget(createTestableWidget(recRepo: recRepo));
      await tester.pumpAndSettle();

      expect(find.text('Belum Ada Rekomendasi Proyek'), findsOneWidget);
      expect(
        find.textContaining('seluruh kuota anggota proyek yang tersedia telah terisi penuh'),
        findsOneWidget,
      );
    });

    testWidgets('Renders error state with retry button when API fails', (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 950));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final recRepo = FakeRecommendationRepo();
      recRepo.shouldThrow = true; // Simulasikan kegagalan jaringan

      await tester.pumpWidget(createTestableWidget(recRepo: recRepo));
      await tester.pumpAndSettle();

      expect(find.text('Gagal Memuat Rekomendasi'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);

      // Ketika ditekan tombol coba lagi, sistem memanggil ulang
      recRepo.shouldThrow = false;
      recRepo.resultProjects = [
        ProjectRecommendation(
          project: Project(
            id: 'proj-retry',
            ownerId: 'owner-2',
            title: 'Proyek Berhasil Dimuat',
            description: 'Setelah retry berhasil',
            category: 'Web',
            requiredSkills: const ['PHP'],
            targetPrograms: const ['MI'],
            targetCohorts: const [2022],
            memberSlots: 3,
            filledSlots: 1,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
          score: 0.80,
          criterionScores: const {},
          normalizedScores: const {},
          weightedContributions: const {},
          matchReason: 'Cocok',
          matchedSkills: const ['PHP'],
        ),
      ];

      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.text('Proyek Berhasil Dimuat'), findsOneWidget);
    });
  });
}
