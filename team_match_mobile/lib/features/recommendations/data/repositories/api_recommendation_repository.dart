import '../../../../core/network/api_service.dart';
import '../../../profile/domain/models/student_profile.dart';
import '../../../projects/domain/models/project.dart';
import '../../domain/models/recommendation.dart';
import '../../domain/repositories/recommendation_repository.dart';
import '../../domain/services/saw_engine.dart';

class ApiRecommendationRepository implements RecommendationRepository {
  @override
  Future<List<Recommendation>> getRecommendationsForProject({
    required Project project,
    required List<StudentProfile> allCandidates,
  }) async {
    try {
      final res = await ApiService.get(
        '/recommendations/candidates/${project.id}',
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

    // Fallback: hitung secara lokal menggunakan SawEngine jika offline / saat test
    final eligibleCandidates = allCandidates
        .where((c) => c.id != project.ownerId)
        .toList();

    return SawEngine.rankCandidates(
      candidates: eligibleCandidates,
      project: project,
    );
  }
}
