import 'dart:async';
import '../../../profile/domain/models/student_profile.dart';
import '../../../projects/domain/models/project.dart';
import '../../domain/models/recommendation.dart';
import '../../domain/repositories/recommendation_repository.dart';
import '../../domain/services/saw_engine.dart';

class MockRecommendationRepository implements RecommendationRepository {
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
