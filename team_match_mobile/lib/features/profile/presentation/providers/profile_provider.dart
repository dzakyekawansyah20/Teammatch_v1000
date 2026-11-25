import 'package:flutter/foundation.dart';
import '../../domain/models/student_profile.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileRepository _profileRepository;

  List<StudentProfile> _allProfiles = [];
  bool _isLoading = false;
  String? _errorMessage;

  ProfileProvider({required ProfileRepository profileRepository})
    : _profileRepository = profileRepository {
    loadAllProfiles();
  }

  List<StudentProfile> get allProfiles => _allProfiles;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadAllProfiles() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allProfiles = await _profileRepository.getAllProfiles();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<StudentProfile?> getProfileById(String id) async {
    try {
      return await _profileRepository.getProfileById(id);
    } catch (_) {
      return null;
    }
  }

  Future<StudentProfile?> updateProfile(StudentProfile profile) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _profileRepository.updateProfile(profile);
      final index = _allProfiles.indexWhere((p) => p.id == updated.id);
      if (index != -1) {
        _allProfiles[index] = updated;
      }
      _isLoading = false;
      notifyListeners();
      return updated;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }
}
