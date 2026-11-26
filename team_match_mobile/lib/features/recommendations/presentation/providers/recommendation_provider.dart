import 'package:flutter/foundation.dart';
import '../../../profile/domain/models/student_profile.dart';
import '../../../projects/domain/models/project.dart';
import '../../domain/models/project_recommendation.dart';
import '../../domain/models/recommendation.dart';
import '../../domain/repositories/recommendation_repository.dart';

class RecommendationProvider extends ChangeNotifier {
  final RecommendationRepository _recommendationRepository;

  List<Recommendation> _recommendations = [];
  Project? _selectedProject;
  bool _isLoading = false;
  String? _errorMessage;

  List<ProjectRecommendation> _recommendedProjects = [];
  bool _isLoadingProjects = false;
  String? _projectErrorMessage;

  RecommendationProvider({
    required RecommendationRepository recommendationRepository,
  }) : _recommendationRepository = recommendationRepository;

  List<Recommendation> get recommendations => _recommendations;
  Project? get selectedProject => _selectedProject;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<ProjectRecommendation> get recommendedProjects => _recommendedProjects;
  bool get isLoadingProjects => _isLoadingProjects;
  String? get projectErrorMessage => _projectErrorMessage;

  Future<void> fetchRecommendedProjects(
    String studentId, {
    bool forceRefresh = false,
  }) async {
    if (_isLoadingProjects) return;
    _isLoadingProjects = true;
    _projectErrorMessage = null;
    notifyListeners();

    try {
      _recommendedProjects = await _recommendationRepository
          .getProjectRecommendationsForStudent(studentId: studentId);
    } catch (e) {
      _projectErrorMessage = e.toString();
    } finally {
      _isLoadingProjects = false;
      notifyListeners();
    }
  }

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
