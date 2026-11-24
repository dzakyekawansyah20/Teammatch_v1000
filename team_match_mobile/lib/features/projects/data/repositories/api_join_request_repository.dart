import '../../../../core/data/mock_seed_data.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_service.dart';
import '../../domain/models/join_request.dart';
import '../../domain/repositories/join_request_repository.dart';

class ApiJoinRequestRepository implements JoinRequestRepository {
  final List<JoinRequest> _fallback = List.from(MockSeedData.seedJoinRequests);

  @override
  Future<List<JoinRequest>> getJoinRequestsByStudentId(String studentId) async {
    try {
      final res = await ApiService.get('/join-requests/outgoing/$studentId');
      final List<dynamic> list = res['data'] ?? [];
      if (list.isNotEmpty) {
        return list
            .map((item) => JoinRequest.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (_) {}

    return _fallback.where((r) => r.studentId == studentId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<List<JoinRequest>> getJoinRequestsByProjectId(String projectId) async {
    try {
      final res = await ApiService.get('/join-requests/project/$projectId');
      final List<dynamic> list = res['data'] ?? [];
      if (list.isNotEmpty) {
        return list
            .map((item) => JoinRequest.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (_) {}

    return _fallback.where((r) => r.projectId == projectId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<JoinRequest> createJoinRequest(JoinRequest request) async {
    try {
      final res = await ApiService.post('/join-requests', {
        'project_id': request.projectId,
        'student_id': request.studentId,
        'role_applied': request.roleApplied,
        'message': request.message,
      });

      if (res['success'] != true) {
        throw ValidationException(
          res['message']?.toString() ?? 'Gagal mengajukan permintaan bergabung',
        );
      }

      final created = JoinRequest.fromJson(
        Map<String, dynamic>.from(res['data'] as Map),
      );
      _fallback.insert(0, created);
      return created;
    } catch (e) {
      if (e is ValidationException) rethrow;
      final msg = e.toString();
      if (msg.contains('penuh') || msg.contains('Kuota')) {
        throw ValidationException(
          msg.replaceFirst('Exception: ', '').trim(),
        );
      }
      if (msg.contains('sudah memiliki') || msg.contains('422')) {
        throw const ValidationException(
          'Anda telah mengajukan permintaan bergabung pada proyek ini',
        );
      }

      final exists = _fallback.any(
        (r) =>
            r.projectId == request.projectId &&
            r.studentId == request.studentId &&
            (r.status == JoinRequestStatus.pending ||
                r.status == JoinRequestStatus.accepted),
      );
      if (exists) {
        throw const ValidationException(
          'Anda telah mengajukan permintaan bergabung pada proyek ini',
        );
      }
      _fallback.insert(0, request);
      return request;
    }
  }

  @override
  Future<JoinRequest> cancelJoinRequest(String requestId) async {
    try {
      final res = await ApiService.post('/join-requests/$requestId/cancel', {});
      if (res['success'] != true) {
        throw ValidationException(
          res['message']?.toString() ?? 'Gagal membatalkan permintaan',
        );
      }
    } catch (e) {
      if (e is ValidationException) rethrow;
    }

    final index = _fallback.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      final updated = _fallback[index].copyWith(
        status: JoinRequestStatus.cancelled,
      );
      _fallback[index] = updated;
      return updated;
    }

    return JoinRequest(
      id: requestId,
      projectId: '',
      studentId: '',
      message: '',
      status: JoinRequestStatus.cancelled,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<JoinRequest> updateJoinRequestStatus(
    String requestId,
    JoinRequestStatus status, {
    String? responseNote,
  }) async {
    try {
      Map<String, dynamic> res;
      if (status == JoinRequestStatus.accepted) {
        res = await ApiService.post('/join-requests/$requestId/accept', {});
      } else if (status == JoinRequestStatus.rejected) {
        res = await ApiService.post('/join-requests/$requestId/reject', {
          'response_note': ?responseNote,
        });
      } else if (status == JoinRequestStatus.cancelled) {
        res = await ApiService.post('/join-requests/$requestId/cancel', {});
      } else {
        throw ValidationException('Status tidak didukung: $status');
      }

      if (res['success'] != true) {
        throw ValidationException(
          res['message']?.toString() ?? 'Gagal memperbarui status permintaan',
        );
      }

      final updated = JoinRequest.fromJson(
        Map<String, dynamic>.from(res['data'] as Map),
      );
      final index = _fallback.indexWhere((r) => r.id == requestId);
      if (index != -1) {
        _fallback[index] = updated;
      }
      return updated;
    } catch (e) {
      if (e is ValidationException) rethrow;
      final msg = e.toString();
      if (msg.contains('penuh') || msg.contains('Kuota')) {
        throw ValidationException(
          msg.replaceFirst('Exception: ', '').trim(),
        );
      }
      final index = _fallback.indexWhere((r) => r.id == requestId);
      if (index != -1) {
        final updated = _fallback[index].copyWith(
          status: status,
          responseNote: responseNote ?? _fallback[index].responseNote,
        );
        _fallback[index] = updated;
        return updated;
      }
      throw Exception('Gagal memperbarui status: $e');
    }
  }
}
