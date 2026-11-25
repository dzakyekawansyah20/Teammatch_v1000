import '../models/project_invitation.dart';

abstract class InvitationRepository {
  Future<List<ProjectInvitation>> getInvitationsForStudent(String studentId);
  Future<List<ProjectInvitation>> getSentInvitations(String inviterStudentId);
  Future<ProjectInvitation?> respondToInvitation(
    String invitationId,
    InvitationStatus status, {
    String? declineReason,
  });
  Future<ProjectInvitation> createInvitation(ProjectInvitation invitation);
  Future<bool> cancelInvitation(String invitationId);
}
