import '../../../profile/domain/models/student_profile.dart';
import '../../../projects/domain/models/project.dart';
import '../models/project_recommendation.dart';
import '../models/recommendation.dart';

abstract class RecommendationRepository {
  Future<List<Recommendation>> getRecommendationsForProject({
    required Project project,
    required List<StudentProfile> allCandidates,
    String? preset,
    Map<String, double>? customWeights,
  });

  Future<List<ProjectRecommendation>> getProjectRecommendationsForStudent({
    required String studentId,
  });
}
