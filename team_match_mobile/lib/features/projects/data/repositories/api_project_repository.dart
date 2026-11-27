import 'package:flutter/foundation.dart';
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

    String? posterUrl = project.posterUrl;
    final isLocalFile = !kIsWeb &&
        posterUrl != null &&
        !posterUrl.startsWith('http://') &&
        !posterUrl.startsWith('https://') &&
        !posterUrl.startsWith('uploads/');

    final payload = <String, dynamic>{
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
        'target_programs': project.targetPrograms,
      if (project.targetPrograms.isNotEmpty)
        'jurusan': project.targetPrograms.join(', '),
      if (posterUrl != null && !isLocalFile)
        'poster_url': posterUrl,
    };

    Map<String, dynamic> response;
    if (isLocalFile) {
      response = await ApiService.uploadFile(
        '/proyek',
        filePath: posterUrl,
        fieldName: 'poster',
        fields: payload.map((k, v) => MapEntry(k, v is List ? v.join(',') : v.toString())),
      );
    } else {
      response = await ApiService.post('/proyek', payload);
    }

    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal membuat proyek');
    }

    final createdProject = Project.fromApiJson(Map<String, dynamic>.from(response['data']));

    // Jika upload via endpoint terpisah jika diperlukan
    if (isLocalFile && (createdProject.posterUrl == null || createdProject.posterUrl!.isEmpty)) {
      try {
        final posterRes = await ApiService.uploadFile(
          '/proyek/${createdProject.id}/poster',
          filePath: posterUrl,
          fieldName: 'poster',
        );
        if (posterRes['success'] == true && posterRes['poster_url'] != null) {
          return createdProject.copyWith(posterUrl: posterRes['poster_url'].toString());
        }
      } catch (_) {}
    }

    return createdProject;
  }

  @override
  Future<Project> updateProject(Project project) async {
    String? posterUrl = project.posterUrl;
    final isLocalFile = !kIsWeb &&
        posterUrl != null &&
        !posterUrl.startsWith('http://') &&
        !posterUrl.startsWith('https://') &&
        !posterUrl.startsWith('uploads/');

    final payload = <String, dynamic>{
      'nama_proyek': project.title,
      'deskripsi': project.description,
      'kategori_id': int.tryParse(project.category),
      if (project.preset != null)
        'preset_rekomendasi': project.preset,
      if (project.targetPrograms.isNotEmpty)
        'target_programs': project.targetPrograms,
      if (project.targetPrograms.isNotEmpty)
        'jurusan': project.targetPrograms.join(', '),
      if (posterUrl != null && !isLocalFile)
        'poster_url': posterUrl,
    };

    Map<String, dynamic> response;
    if (isLocalFile) {
      response = await ApiService.uploadFile(
        '/proyek/${project.id}',
        filePath: posterUrl,
        fieldName: 'poster',
        fields: payload.map((k, v) => MapEntry(k, v is List ? v.join(',') : v.toString())),
      );
    } else {
      response = await ApiService.post('/proyek/${project.id}', payload);
    }

    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Gagal memperbarui proyek');
    }

    final updatedData = response['data'] != null ? Map<String, dynamic>.from(response['data']) : null;
    return project.copyWith(
      title: updatedData?['nama_proyek']?.toString() ?? project.title,
      description: updatedData?['deskripsi']?.toString() ?? project.description,
      posterUrl: updatedData?['poster_url']?.toString() ?? project.posterUrl,
    );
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
