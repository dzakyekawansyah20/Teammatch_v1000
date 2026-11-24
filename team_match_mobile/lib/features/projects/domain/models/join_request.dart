enum JoinRequestStatus {
  pending('Menunggu'),
  accepted('Diterima'),
  rejected('Ditolak'),
  cancelled('Dibatalkan');

  final String label;
  const JoinRequestStatus(this.label);

  static JoinRequestStatus fromString(String value) {
    return JoinRequestStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => JoinRequestStatus.pending,
    );
  }
}

class JoinRequest {
  final String id;
  final String projectId;
  final String studentId;
  final String roleApplied;
  final String message;
  final JoinRequestStatus status;
  final String? responseNote;
  final DateTime createdAt;

  const JoinRequest({
    required this.id,
    required this.projectId,
    required this.studentId,
    this.roleApplied = 'Anggota Tim',
    required this.message,
    this.status = JoinRequestStatus.pending,
    this.responseNote,
    required this.createdAt,
  });

  bool get isPending => status == JoinRequestStatus.pending;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'project_id': projectId,
      'student_id': studentId,
      'role_applied': roleApplied,
      'message': message,
      'status': status.name,
      'response_note': responseNote,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory JoinRequest.fromJson(Map<String, dynamic> json) {
    return JoinRequest(
      id: json['id'].toString(),
      projectId: json['project_id'].toString(),
      studentId: json['student_id'].toString(),
      roleApplied: json['role_applied'] as String? ?? 'Anggota Tim',
      message: json['message'] as String? ?? '',
      status: JoinRequestStatus.fromString(
        json['status'] as String? ?? 'pending',
      ),
      responseNote: json['response_note'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
    );
  }

  JoinRequest copyWith({
    String? id,
    String? projectId,
    String? studentId,
    String? roleApplied,
    String? message,
    JoinRequestStatus? status,
    String? responseNote,
    DateTime? createdAt,
  }) {
    return JoinRequest(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      studentId: studentId ?? this.studentId,
      roleApplied: roleApplied ?? this.roleApplied,
      message: message ?? this.message,
      status: status ?? this.status,
      responseNote: responseNote ?? this.responseNote,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
