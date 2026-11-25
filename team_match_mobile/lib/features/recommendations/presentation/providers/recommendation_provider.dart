import 'package:flutter/foundation.dart';
import '../../../profile/domain/models/student_profile.dart';
import '../../../projects/domain/models/project.dart';
import '../../domain/models/recommendation.dart';
import '../../domain/repositories/recommendation_repository.dart';

class RecommendationProvider extends ChangeNotifier {
  final RecommendationRepository _recommendationRepository;

  List<Recommendation> _recommendations = [];
  Project? _selectedProject;
  bool _isLoading = false;
  String? _errorMessage;

  RecommendationProvider({
    required RecommendationRepository recommendationRepository,
  }) : _recommendationRepository = recommendationRepository;

  List<Recommendation> get recommendations => _recommendations;
  Project? get selectedProject => _selectedProject;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchRecommendations({
    required Project project,
    required List<StudentProfile> allProfiles,
    String? preset,
    Map<String, double>? customWeights,
  }) async {
    _selectedProject = project;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _recommendations = await _recommendationRepository
          .getRecommendationsForProject(
            project: project,
            allCandidates: allProfiles,
            preset: preset,
            customWeights: customWeights,
          );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectProject(
    Project project,
    List<StudentProfile> allProfiles, {
    String? preset,
    Map<String, double>? customWeights,
  }) {
    fetchRecommendations(
      project: project,
      allProfiles: allProfiles,
      preset: preset,
      customWeights: customWeights,
    );
  }
}
