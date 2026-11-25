import 'package:flutter/foundation.dart';
import '../../../../core/data/mock_seed_data.dart';
import '../../../../core/network/api_service.dart';
import '../../domain/models/portfolio_item.dart';
import '../../domain/models/student_profile.dart';
import '../../domain/repositories/profile_repository.dart';

class ApiProfileRepository implements ProfileRepository {
  final Map<String, StudentProfile> _cache = {};

  @override
  Future<StudentProfile?> getProfileById(String id) async {
    try {
      final response = await ApiService.get('/mahasiswa/$id');
      if (response['success'] == true && response['data'] != null) {
        final profile = StudentProfile.fromApiJson(
          Map<String, dynamic>.from(response['data']),
        );
        _cache[id] = profile;
        return profile;
      }
    } catch (_) {
      // Fallback ke cache atau seed jika offline / request gagal
    }

    if (_cache.containsKey(id)) {
      return _cache[id];
    }

    try {
      return MockSeedData.seedProfiles.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<StudentProfile>> getAllProfiles() async {
    try {
      final response = await ApiService.get('/mahasiswa');
      if (response['success'] == true && response['data'] is List) {
        final list = (response['data'] as List)
            .map(
              (item) =>
                  StudentProfile.fromApiJson(Map<String, dynamic>.from(item)),
            )
            .toList();
        for (final p in list) {
          _cache[p.id] = p;
        }
        return list;
      }
    } catch (_) {
      // Fallback
    }

    return List.from(MockSeedData.seedProfiles);
  }

  @override
  Future<StudentProfile> updateProfile(StudentProfile profile) async {
    String? currentAvatar = profile.avatarUrl;

    // 1. If avatar is a local file path, upload it via multipart
    if (!kIsWeb &&
        currentAvatar != null &&
        currentAvatar.isNotEmpty &&
        !currentAvatar.startsWith('http://') &&
        !currentAvatar.startsWith('https://') &&
        !currentAvatar.startsWith('assets/')) {
      try {
        final uploadRes = await ApiService.uploadFile(
          '/mahasiswa/${profile.id}/avatar',
          filePath: currentAvatar,
          fieldName: 'foto',
        );
        if (uploadRes['success'] == true &&
            uploadRes['data'] != null &&
            uploadRes['data']['avatar_url'] != null) {
          currentAvatar = uploadRes['data']['avatar_url'].toString();
        } else if (uploadRes['avatar_url'] != null) {
          currentAvatar = uploadRes['avatar_url'].toString();
        }
      } catch (_) {
        // Lanjutkan jika upload gagal
      }
    }

    // 2. Check for newly added local portfolio / certificate files to upload
    final updatedPortfolios = <PortfolioItem>[];
    for (final item in profile.portfolioItems) {
      String? localPath;
      if (item.link != null &&
          item.link!.isNotEmpty &&
          !item.link!.startsWith('http://') &&
          !item.link!.startsWith('https://') &&
          !item.link!.startsWith('assets/')) {
        localPath = item.link;
      } else if (item.imageUrl != null &&
          item.imageUrl!.isNotEmpty &&
          !item.imageUrl!.startsWith('http://') &&
          !item.imageUrl!.startsWith('https://') &&
          !item.imageUrl!.startsWith('assets/')) {
        localPath = item.imageUrl;
      }

      if (!kIsWeb && localPath != null) {
        try {
          final isPdf = localPath.toLowerCase().endsWith('.pdf');
          final uploadRes = await ApiService.uploadFile(
            '/mahasiswa/${profile.id}/portofolio',
            filePath: localPath,
            fieldName: 'file',
            fields: {
              'title': item.title,
              'description': item.description,
              'type': isPdf ? 'pdf' : 'document',
            },
          );
          if (uploadRes['success'] == true && uploadRes['data'] != null) {
            final serverLink = uploadRes['data']['file_url']?.toString() ??
                uploadRes['data']['link']?.toString();
            if (serverLink != null && serverLink.isNotEmpty) {
              updatedPortfolios.add(
                item.copyWith(
                  link: serverLink,
                  imageUrl: isPdf ? null : serverLink,
                ),
              );
              continue;
            }
          }
        } catch (_) {}
      }
      updatedPortfolios.add(item);
    }

    // 3. Post full profile update
    try {
      final response = await ApiService.post('/mahasiswa/${profile.id}', {
        'bio': profile.bio,
        'jurusan': profile.studyProgram,
        'study_program': profile.studyProgram,
        'keahlian': profile.skills,
        'skills': profile.skills,
        'ketersediaan': profile.availability,
        'availability': profile.availability,
        'ipk': profile.gpa,
        'gpa': profile.gpa,
        'tautan': profile.portfolioLinks,
        'portfolio_links': profile.portfolioLinks,
        'foto_profil': currentAvatar,
        'avatar_url': currentAvatar,
        'portfolio_items':
            updatedPortfolios.map((e) => e.toJson()).toList(),
      });

      if (response['success'] == true && response['data'] != null) {
        final updated = StudentProfile.fromApiJson(
          Map<String, dynamic>.from(response['data']),
        );
        _cache[profile.id] = updated;
        return updated;
      }
    } catch (_) {
      // Local fallback
    }

    final updated = profile.copyWith(
      avatarUrl: currentAvatar,
      portfolioItems: updatedPortfolios,
    );
    _cache[profile.id] = updated;
    return updated;
  }
}
