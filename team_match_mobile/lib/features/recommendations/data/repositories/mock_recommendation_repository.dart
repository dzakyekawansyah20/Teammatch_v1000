import 'dart:async';
import '../../../profile/domain/models/student_profile.dart';
import '../../../projects/domain/models/project.dart';
import '../../domain/models/project_recommendation.dart';
import '../../domain/models/recommendation.dart';
import '../../domain/repositories/recommendation_repository.dart';
import '../../domain/services/saw_engine.dart';

class MockRecommendationRepository implements RecommendationRepository {
  @override
  Future<List<ProjectRecommendation>> getProjectRecommendationsForStudent({
    required String studentId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 50));
    return [
      ProjectRecommendation(
        project: Project(
          id: 'mock-rec-1',
          ownerId: 'owner-99',
          title: 'Sistem Informasi Rekomendasi Tim',
          description: 'Platform kolaborasi mahasiswa berbasis SPK',
          category: 'Web Development',
          requiredSkills: const ['Flutter', 'Laravel', 'PostgreSQL'],
          targetPrograms: const ['TRPL'],
          targetCohorts: const [2022],
          memberSlots: 4,
          filledSlots: 1,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          prodi: 'TRPL',
          minGpa: 3.25,
        ),
        score: 0.885,
        criterionScores: const {
          'c1_skill': 1.0,
          'c2_ipk': 3.5,
          'c3_prodi': 1.0,
          'c4_slot': 3.0,
        },
        normalizedScores: const {
          'c1_skill': 1.0,
          'c2_ipk': 0.9,
          'c3_prodi': 1.0,
          'c4_slot': 1.0,
        },
        weightedContributions: const {
          'c1_skill': 0.35,
          'c2_ipk': 0.225,
          'c3_prodi': 0.20,
          'c4_slot': 0.20,
        },
        matchReason:
            'Cocok pada keahlian Flutter, Program Studi TRPL, dan sisa kapasitas 3 slot.',
        matchedSkills: const ['Flutter', 'Laravel'],
      ),
    ];
  }

  @override
  Future<List<Recommendation>> getRecommendationsForProject({
    required Project project,
    required List<StudentProfile> allCandidates,
    String? preset,
    Map<String, double>? customWeights,
  }) async {
    // Simulasi kalkulasi engine asinkronus
    await Future.delayed(const Duration(milliseconds: 250));

    // Filter kandidat: jangan merekomendasikan pemilik proyek sendiri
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
