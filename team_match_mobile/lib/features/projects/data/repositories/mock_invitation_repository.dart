import '../../domain/models/project_invitation.dart';
import '../../domain/repositories/invitation_repository.dart';

class MockInvitationRepository implements InvitationRepository {
  final List<ProjectInvitation> _invitations;

  MockInvitationRepository({List<ProjectInvitation>? initialInvitations})
    : _invitations =
          initialInvitations ??
          [
            ProjectInvitation(
              id: 'inv-1',
              projectId: 'proj-2',
              projectTitle:
                  'Aplikasi Monitoring Nutrisi Hidroponik Berbasis IoT',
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
              createdAt: DateTime.now().subtract(
                const Duration(days: 1, hours: 2),
              ),
            ),
            // Undangan Keluar (Sent by student-1)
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
    await Future.delayed(const Duration(milliseconds: 100));
    return _invitations
        .where((inv) => inv.invitedStudentId == studentId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<List<ProjectInvitation>> getSentInvitations(
    String inviterStudentId,
  ) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _invitations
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
    await Future.delayed(const Duration(milliseconds: 100));
    final index = _invitations.indexWhere((inv) => inv.id == invitationId);
    if (index == -1) return null;

    final updated = _invitations[index].copyWith(
      status: status,
      declineReason: declineReason,
    );
    _invitations[index] = updated;
    return updated;
  }

  @override
  Future<ProjectInvitation> createInvitation(
    ProjectInvitation invitation,
  ) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _invitations.insert(0, invitation);
    return invitation;
  }

  @override
  Future<bool> cancelInvitation(String invitationId) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _invitations.removeWhere((inv) => inv.id == invitationId);
    return true;
  }
}
