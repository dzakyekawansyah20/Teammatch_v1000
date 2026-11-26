import '../../../../core/network/api_service.dart';
import '../../../profile/domain/models/student_profile.dart';
import '../../../projects/domain/models/project.dart';
import '../../domain/models/project_recommendation.dart';
import '../../domain/models/recommendation.dart';
import '../../domain/repositories/recommendation_repository.dart';
import '../../domain/services/saw_engine.dart';

class ApiRecommendationRepository implements RecommendationRepository {
  @override
  Future<List<ProjectRecommendation>> getProjectRecommendationsForStudent({
    required String studentId,
  }) async {
    final cleanId = Uri.encodeComponent(studentId.trim());
    final res = await ApiService.get('/recommendations/projects/$cleanId');
    final List<dynamic> list = res['data'] ?? [];
    return list
        .map(
          (item) => ProjectRecommendation.fromApiJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  @override
  Future<List<Recommendation>> getRecommendationsForProject({
    required Project project,
    required List<StudentProfile> allCandidates,
    String? preset,
    Map<String, double>? customWeights,
  }) async {
    if (customWeights == null) {
      try {
        final queryParam =
            preset != null ? '?preset=${Uri.encodeComponent(preset)}' : '';
        final res = await ApiService.get(
          '/recommendations/candidates/${project.id}$queryParam',
        );
        final List<dynamic> list = res['data'] ?? [];
        if (list.isNotEmpty) {
          return list
              .map(
                (item) =>
                    Recommendation.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList();
        }
      } catch (_) {}
    }

    // Fallback / Custom SAW: hitung secara lokal menggunakan SawEngine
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
