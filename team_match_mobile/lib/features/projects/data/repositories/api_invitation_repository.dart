import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_service.dart';
import '../../domain/models/project_invitation.dart';
import '../../domain/repositories/invitation_repository.dart';

class ApiInvitationRepository implements InvitationRepository {
  final List<ProjectInvitation> _fallback = [
    ProjectInvitation(
      id: 'inv-1',
      projectId: 'proj-2',
      projectTitle: 'Aplikasi Monitoring Nutrisi Hidroponik Berbasis IoT',
      inviterStudentId: 'student-2',
      inviterName: 'Siti Nurhaliza',
      invitedStudentId: 'student-1',
      roleOffered: 'Flutter Mobile Developer',
      message:
          'Halo Ahmad, kami melihat keahlian Flutter dan nilaimu sangat cocok untuk memimpin modul mobile aplikasi monitoring kami. Mari berkolaborasi!',
      status: InvitationStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    ProjectInvitation(
      id: 'inv-2',
      projectId: 'proj-3',
      projectTitle: 'Platform Kolaborasi Riset Mahasiswa Terdistribusi',
      inviterStudentId: 'student-3',
      inviterName: 'Budi Santoso',
      invitedStudentId: 'student-1',
      roleOffered: 'Mobile Frontend & API Specialist',
      message:
          'Hai Ahmad! Kami sedang menyusun tim persiapan lomba GEMASTIK. Keahlianmu di bidang arsitektur mobile sangat kami butuhkan.',
      status: InvitationStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
    ),
    ProjectInvitation(
      id: 'inv-sent-1',
      projectId: 'proj-1',
      projectTitle: 'Smart Waste Management System Berbasis IoT',
      inviterStudentId: 'student-1',
      inviterName: 'Ahmad Fauzan',
      invitedStudentId: 'student-4',
      invitedStudentName: 'Dewi Anggraini',
      roleOffered: 'UI/UX Designer',
      message:
          'Halo Dewi, kami tertarik dengan portofolio Figma kamu untuk merancang wireframe produk Smart Waste.',
      status: InvitationStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    ProjectInvitation(
      id: 'inv-sent-2',
      projectId: 'proj-1',
      projectTitle: 'Smart Waste Management System Berbasis IoT',
      inviterStudentId: 'student-1',
      inviterName: 'Ahmad Fauzan',
      invitedStudentId: 'student-5',
      invitedStudentName: 'Hendra Wijaya',
      roleOffered: 'Backend Engineer (Go)',
      message:
          'Halo Hendra, butuh arsitek backend untuk integrasi MQTT sensor IoT ke server cloud.',
      status: InvitationStatus.accepted,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    ProjectInvitation(
      id: 'inv-sent-3',
      projectId: 'proj-1',
      projectTitle: 'Smart Waste Management System Berbasis IoT',
      inviterStudentId: 'student-1',
      inviterName: 'Ahmad Fauzan',
      invitedStudentId: 'student-6',
      invitedStudentName: 'Rian Pratama',
      roleOffered: 'Data Scientist',
      message:
          'Halo Rian, tertarik untuk join tim pemodelan prediksi kapasitas sampah?',
      status: InvitationStatus.declined,
      declineReason:
          'Mohon maaf, saat ini sedang fokus menyelesaikan skripsi dan magang.',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  @override
  Future<List<ProjectInvitation>> getInvitationsForStudent(
    String studentId,
  ) async {
    try {
      final res = await ApiService.get('/invitations/incoming/$studentId');
      final List<dynamic> list = res['data'] ?? [];
      if (list.isNotEmpty) {
        return list
            .map(
              (item) =>
                  ProjectInvitation.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList();
      }
    } catch (_) {}

    return _fallback.where((inv) => inv.invitedStudentId == studentId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<List<ProjectInvitation>> getSentInvitations(
    String inviterStudentId,
  ) async {
    try {
      final res = await ApiService.get(
        '/invitations/outgoing/$inviterStudentId',
      );
      final List<dynamic> list = res['data'] ?? [];
      if (list.isNotEmpty) {
        return list
            .map(
              (item) =>
                  ProjectInvitation.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList();
      }
    } catch (_) {}

    return _fallback
        .where((inv) => inv.inviterStudentId == inviterStudentId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<ProjectInvitation?> respondToInvitation(
    String invitationId,
    InvitationStatus status, {
    String? declineReason,
  }) async {
    try {
      Map<String, dynamic> res;
      if (status == InvitationStatus.accepted) {
        res = await ApiService.post('/invitations/$invitationId/accept', {});
      } else {
        res = await ApiService.post('/invitations/$invitationId/reject', {
          'decline_reason': ?declineReason,
        });
      }

      if (res['success'] == true && res['data'] != null) {
        final updated = ProjectInvitation.fromJson(
          Map<String, dynamic>.from(res['data'] as Map),
        );
        final idx = _fallback.indexWhere((inv) => inv.id == invitationId);
        if (idx != -1) {
          _fallback[idx] = updated;
        }
        return updated;
      }
      return null;
    } catch (e) {
      if (e is ValidationException) rethrow;
      final msg = e.toString();
      if (msg.contains('Sibuk') || msg.contains('tidak menerima ajakan')) {
        throw const ValidationException(
          'Mahasiswa ini sedang berstatus Sibuk dan tidak menerima ajakan bergabung ke tim saat ini.',
        );
      }
      if (msg.contains('penuh') || msg.contains('Kuota')) {
        throw ValidationException(msg.replaceFirst('Exception: ', '').trim());
      }
      final idx = _fallback.indexWhere((inv) => inv.id == invitationId);
      if (idx != -1) {
        final updated = _fallback[idx].copyWith(
          status: status,
          declineReason: declineReason ?? _fallback[idx].declineReason,
        );
        _fallback[idx] = updated;
        return updated;
      }
      return null;
    }
  }

  @override
  Future<ProjectInvitation> createInvitation(
    ProjectInvitation invitation,
  ) async {
    try {
      final res = await ApiService.post('/invitations', {
        'project_id': invitation.projectId,
        'inviter_student_id': invitation.inviterStudentId,
        'invited_student_id': invitation.invitedStudentId,
        'role_offered': invitation.roleOffered,
        'message': invitation.message,
      });

      if (res['success'] != true) {
        throw ValidationException(
          res['message']?.toString() ?? 'Gagal mengirimkan undangan',
        );
      }

      final created = ProjectInvitation.fromJson(
        Map<String, dynamic>.from(res['data'] as Map),
      );
      _fallback.insert(0, created);
      return created;
    } catch (e) {
      if (e is ValidationException) rethrow;
      final msg = e.toString();
      if (msg.contains('Sibuk') || msg.contains('tidak menerima ajakan')) {
        throw const ValidationException(
          'Mahasiswa ini sedang berstatus Sibuk dan tidak menerima ajakan bergabung ke tim saat ini.',
        );
      }
      if (msg.contains('penuh') || msg.contains('Kuota')) {
        throw ValidationException(msg.replaceFirst('Exception: ', '').trim());
      }
      if (msg.contains('sudah memiliki') || msg.contains('422')) {
        throw const ValidationException(
          'Mahasiswa ini sudah memiliki undangan aktif atau sudah menjadi anggota',
        );
      }
      _fallback.insert(0, invitation);
      return invitation;
    }
  }

  @override
  Future<bool> cancelInvitation(String invitationId) async {
    try {
      await ApiService.delete('/invitations/$invitationId');
    } catch (_) {}
    _fallback.removeWhere((inv) => inv.id == invitationId);
    return true;
  }
}
