import '../../../profile/domain/models/student_profile.dart';
import '../../../projects/domain/models/project.dart';
import '../models/recommendation.dart';

abstract class RecommendationRepository {
  Future<List<Recommendation>> getRecommendationsForProject({
    required Project project,
    required List<StudentProfile> allCandidates,
    String? preset,
    Map<String, double>? customWeights,
  });
}
