class UserAccount {
  final String id;
  final String email;
  final String studentProfileId;
  final String role;
  final DateTime createdAt;

  const UserAccount({
    required this.id,
    required this.email,
    required this.studentProfileId,
    this.role = 'student',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'student_profile_id': studentProfileId,
      'role': role,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    final userId = json['id'].toString();

    return UserAccount(
      // ID asli dari PostgreSQL
      id: userId,

      email: json['email']?.toString() ?? '',

      // Sementara menggunakan ID users sebagai ID profil
      studentProfileId: json['student_profile_id']?.toString() ?? userId,

      role: json['role']?.toString() ?? 'student',

      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
    );
  }

  UserAccount copyWith({
    String? id,
    String? email,
    String? studentProfileId,
    String? role,
    DateTime? createdAt,
  }) {
    return UserAccount(
      id: id ?? this.id,
      email: email ?? this.email,
      studentProfileId: studentProfileId ?? this.studentProfileId,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
