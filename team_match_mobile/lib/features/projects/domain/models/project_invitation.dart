enum InvitationStatus {
  pending('Menunggu Respon'),
  accepted('Diterima'),
  declined('Ditolak');

  final String label;
  const InvitationStatus(this.label);

  static InvitationStatus fromString(String value) {
    return InvitationStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => InvitationStatus.pending,
    );
  }
}

class ProjectInvitation {
  final String id;
  final String projectId;
  final String projectTitle;
  final String inviterStudentId;
  final String inviterName;
  final String invitedStudentId;
  final String invitedStudentName;
  final String roleOffered;
  final String message;
  final InvitationStatus status;
  final String? declineReason;
  final DateTime createdAt;

  const ProjectInvitation({
    required this.id,
    required this.projectId,
    required this.projectTitle,
    required this.inviterStudentId,
    required this.inviterName,
    required this.invitedStudentId,
    this.invitedStudentName = 'Mahasiswa',
    required this.roleOffered,
    required this.message,
    this.status = InvitationStatus.pending,
    this.declineReason,
    required this.createdAt,
  });

  bool get isPending => status == InvitationStatus.pending;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'project_id': projectId,
      'project_title': projectTitle,
      'inviter_student_id': inviterStudentId,
      'inviter_name': inviterName,
      'invited_student_id': invitedStudentId,
      'invited_student_name': invitedStudentName,
      'role_offered': roleOffered,
      'message': message,
      'status': status.name,
      'decline_reason': declineReason,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ProjectInvitation.fromJson(Map<String, dynamic> json) {
    return ProjectInvitation(
      id: json['id'].toString(),
      projectId: json['project_id'].toString(),
      projectTitle: json['project_title'] as String? ?? 'Proyek Tanpa Judul',
      inviterStudentId: json['inviter_student_id']?.toString() ?? '',
      inviterName: json['inviter_name'] as String? ?? 'Ketua Proyek',
      invitedStudentId: json['invited_student_id'].toString(),
      invitedStudentName:
          json['invited_student_name'] as String? ?? 'Mahasiswa',
      roleOffered: json['role_offered'] as String? ?? 'Anggota Tim',
      message: json['message'] as String? ?? '',
      status: InvitationStatus.fromString(
        json['status'] as String? ?? 'pending',
      ),
      declineReason: json['decline_reason'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
    );
  }

  ProjectInvitation copyWith({
    String? id,
    String? projectId,
    String? projectTitle,
    String? inviterStudentId,
    String? inviterName,
    String? invitedStudentId,
    String? invitedStudentName,
    String? roleOffered,
    String? message,
    InvitationStatus? status,
    String? declineReason,
    DateTime? createdAt,
  }) {
    return ProjectInvitation(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      projectTitle: projectTitle ?? this.projectTitle,
      inviterStudentId: inviterStudentId ?? this.inviterStudentId,
      inviterName: inviterName ?? this.inviterName,
      invitedStudentId: invitedStudentId ?? this.invitedStudentId,
      invitedStudentName: invitedStudentName ?? this.invitedStudentName,
      roleOffered: roleOffered ?? this.roleOffered,
      message: message ?? this.message,
      status: status ?? this.status,
      declineReason: declineReason ?? this.declineReason,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
