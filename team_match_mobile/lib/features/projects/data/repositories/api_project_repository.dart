import '../../../../core/network/api_service.dart';
import '../../domain/models/project.dart';
import '../../domain/repositories/project_repository.dart';

class ApiProjectRepository implements ProjectRepository {
  Future<List<Project>> _fetchProjects() async {
    final response = await ApiService.get('/proyek');

    final List<dynamic> data = response['data'] ?? [];

    return data
        .map((item) => Project.fromApiJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  @override
  Future<List<Project>> getProjects({
    String? query,
    String? category,
    String? studyProgram,
    int? cohort,
    ProjectStatus? status,
  }) async {
    var projects = await _fetchProjects();

    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase().trim();

      projects = projects.where((p) {
        return p.title.toLowerCase().contains(q) ||
            p.description.toLowerCase().contains(q);
      }).toList();
    }

    if (category != null && category.isNotEmpty && category != 'Semua') {
      projects = projects.where((p) => p.category == category).toList();
    }

    if (status != null) {
      projects = projects.where((p) => p.status == status).toList();
    }

    projects.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return projects;
  }

  @override
  Future<List<Project>> getAllProjects() async {
    return _fetchProjects();
  }

  @override
  Future<Project?> getProjectById(String id) async {
    final projects = await _fetchProjects();

    for (final project in projects) {
      if (project.id == id) return project;
    }

    return null;
  }

  @override
  Future<List<Project>> getProjectsByOwnerId(String ownerId) async {
    final projects = await _fetchProjects();

    return projects.where((p) => p.ownerId == ownerId).toList();
  }

  @override
  Future<Project> createProject(Project project) async {
    final ownerId = int.tryParse(project.ownerId);

    if (ownerId == null) {
      throw Exception(
        'ID pengguna tidak valid: ${project.ownerId}. '
        'Gunakan ID pengguna dari database PostgreSQL.',
      );
    }

    final response = await ApiService.post('/proyek', {
      'pembuat_id': ownerId,
      'kategori_id': int.tryParse(project.category),
      'nama_proyek': project.title,
      'deskripsi': project.description,
      'member_slots': project.memberSlots,
      'required_skills': project.requiredSkills,
      if (project.criteriaWeights != null)
        'criteria_weights': project.criteriaWeights,
      if (project.preset != null)
        'preset_rekomendasi': project.preset,
      if (project.targetPrograms.isNotEmpty)
        'jurusan': project.targetPrograms.first,
    });

    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal membuat proyek');
    }

    return Project.fromApiJson(Map<String, dynamic>.from(response['data']));
  }

  @override
  Future<Project> updateProject(Project project) async {
    throw UnsupportedError('Endpoint mengubah proyek belum tersedia');
  }

  @override
  Future<Project> closeProject(String id) async {
    throw UnsupportedError('Endpoint menutup proyek belum tersedia');
  }

  @override
  Future<void> deleteProject(String id) async {
    throw UnsupportedError('Endpoint menghapus proyek belum tersedia');
  }

  final Map<String, Set<String>> _likedCache = {};
  final Map<String, Set<String>> _bookmarkedCache = {};

  @override
  Future<bool> toggleLikeProject({
    required String projectId,
    required String studentId,
  }) async {
    final set = _likedCache.putIfAbsent(studentId, () => <String>{});
    if (set.contains(projectId)) {
      set.remove(projectId);
      return false;
    } else {
      set.add(projectId);
      return true;
    }
  }

  @override
  Future<bool> toggleBookmarkProject({
    required String projectId,
    required String studentId,
  }) async {
    try {
      final response =
          await ApiService.post('/proyek/$projectId/bookmark', {
        'user_id': studentId,
        'student_id': studentId,
      });
      final isBookmarked = response['bookmarked'] == true;
      final set = _bookmarkedCache.putIfAbsent(studentId, () => <String>{});
      if (isBookmarked) {
        set.add(projectId);
      } else {
        set.remove(projectId);
      }
      return isBookmarked;
    } catch (_) {
      final set = _bookmarkedCache.putIfAbsent(studentId, () => <String>{});
      if (set.contains(projectId)) {
        set.remove(projectId);
        return false;
      } else {
        set.add(projectId);
        return true;
      }
    }
  }

  @override
  Future<List<Project>> getSavedProjects({required String studentId}) async {
    final bookmarkedIds = await getBookmarkedProjectIds(studentId: studentId);
    final allProjects = await getAllProjects();
    return allProjects.where((p) => bookmarkedIds.contains(p.id)).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<bool> isProjectLiked({
    required String projectId,
    required String studentId,
  }) async {
    return _likedCache[studentId]?.contains(projectId) ?? false;
  }

  @override
  Future<bool> isProjectBookmarked({
    required String projectId,
    required String studentId,
  }) async {
    if (!_bookmarkedCache.containsKey(studentId)) {
      await getBookmarkedProjectIds(studentId: studentId);
    }
    return _bookmarkedCache[studentId]?.contains(projectId) ?? false;
  }

  @override
  Future<Set<String>> getLikedProjectIds({required String studentId}) async {
    return Set.unmodifiable(_likedCache[studentId] ?? <String>{});
  }

  @override
  Future<Set<String>> getBookmarkedProjectIds({
    required String studentId,
  }) async {
    try {
      final response = await ApiService.get('/mahasiswa/$studentId/bookmarks');
      if (response['success'] == true && response['data'] is List) {
        final ids =
            (response['data'] as List).map((e) => e.toString()).toSet();
        _bookmarkedCache[studentId] = ids;
        return Set.unmodifiable(ids);
      }
    } catch (_) {
      // Fallback
    }
    return Set.unmodifiable(_bookmarkedCache[studentId] ?? <String>{});
  }
}
