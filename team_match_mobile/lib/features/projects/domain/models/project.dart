enum ProjectStatus {
  open('Buka'),
  inProgress('Berjalan'),
  closed('Ditutup');

  final String label;
  const ProjectStatus(this.label);

  static ProjectStatus fromString(String value) {
    return ProjectStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => ProjectStatus.open,
    );
  }
}

class ProjectMember {
  final String studentId;
  final String role;
  final String? studentName;
  final String? avatarUrl;
  final DateTime joinedAt;

  const ProjectMember({
    required this.studentId,
    required this.role,
    this.studentName,
    this.avatarUrl,
    required this.joinedAt,
  });

  Map<String, dynamic> toJson() => {
    'student_id': studentId,
    'role': role,
    'student_name': studentName,
    'avatar_url': avatarUrl,
    'joined_at': joinedAt.toIso8601String(),
  };

  factory ProjectMember.fromJson(Map<String, dynamic> json) => ProjectMember(
    studentId: json['student_id'] as String,
    role: json['role'] as String,
    studentName: json['student_name'] as String?,
    avatarUrl: json['avatar_url'] as String?,
    joinedAt: json['joined_at'] != null
        ? DateTime.parse(json['joined_at'] as String)
        : DateTime.now(),
  );

  ProjectMember copyWith({
    String? studentId,
    String? role,
    String? studentName,
    String? avatarUrl,
    DateTime? joinedAt,
  }) {
    return ProjectMember(
      studentId: studentId ?? this.studentId,
      role: role ?? this.role,
      studentName: studentName ?? this.studentName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}

class Project {
  final String id;
  final String ownerId;
  final String title;
  final String description;
  final String category;
  final List<String> requiredSkills;
  final List<String> targetPrograms;
  final List<int> targetCohorts;
  final int memberSlots;
  final int filledSlots;
  final DateTime? deadline;
  final ProjectStatus status;
  final Map<String, double>? criteriaWeights;
  final int likesCount;
  final Map<String, int>? skillSlots;
  final String? posterUrl;
  final List<ProjectMember> members;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Project({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.category,
    required this.requiredSkills,
    required this.targetPrograms,
    required this.targetCohorts,
    required this.memberSlots,
    this.filledSlots = 0,
    this.deadline,
    this.status = ProjectStatus.open,
    this.criteriaWeights,
    this.likesCount = 0,
    this.skillSlots,
    this.posterUrl,
    this.members = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isOpen => status == ProjectStatus.open;
  int get remainingSlots => memberSlots - filledSlots;

  /// Menghitung kebutuhan role yang masih tersisa setelah dikurangi anggota yang sudah bergabung.
  /// Contoh: Kebutuhan awal {'UI/UX': 1, 'Frontend': 1, 'Backend': 1}.
  /// Jika anggota bergabung dengan role 'Frontend' dan 'Backend', maka sisa: {'UI/UX': 1}.
  Map<String, int> get remainingRoleSlots {
    final Map<String, int> total = Map<String, int>.from(
      skillSlots ?? {for (var s in requiredSkills) s: 1},
    );

    for (final m in members) {
      for (final key in total.keys.toList()) {
        final kLower = key.toLowerCase().trim();
        final mLower = m.role.toLowerCase().trim();
        if (kLower == mLower ||
            kLower.contains(mLower) ||
            mLower.contains(kLower)) {
          if (total[key]! > 1) {
            total[key] = total[key]! - 1;
          } else {
            total.remove(key);
          }
          break;
        }
      }
    }
    return total;
  }

  /// Daftar nama role yang masih tersedia untuk dilamar
  List<String> get availableRoles => remainingRoleSlots.keys.toList();

  factory Project.fromApiJson(Map<String, dynamic> json) {
    final createdAt =
        DateTime.tryParse(json['tanggal_buat']?.toString() ?? '') ??
        DateTime.now();

    return Project(
      id: json['id'].toString(),
      ownerId: json['pembuat_id'].toString(),
      title: json['nama_proyek']?.toString() ?? '',
      description: json['deskripsi']?.toString() ?? '',
      category: json['kategori_id']?.toString() ?? '',
      requiredSkills: const [],
      targetPrograms: const [],
      targetCohorts: const [],
      memberSlots: 0,
      filledSlots: 0,
      status: json['status'] == 'aktif'
          ? ProjectStatus.open
          : ProjectStatus.closed,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'title': title,
      'description': description,
      'category': category,
      'required_skills': requiredSkills,
      'target_programs': targetPrograms,
      'target_cohorts': targetCohorts,
      'member_slots': memberSlots,
      'filled_slots': filledSlots,
      'deadline': deadline?.toIso8601String(),
      'status': status.name,
      'criteria_weights': criteriaWeights,
      'likes_count': likesCount,
      'skill_slots': skillSlots,
      'poster_url': posterUrl,
      'members': members.map((m) => m.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      requiredSkills: List<String>.from(json['required_skills'] as List),
      targetPrograms: List<String>.from(json['target_programs'] as List),
      targetCohorts: List<int>.from(json['target_cohorts'] as List),
      memberSlots: json['member_slots'] as int,
      filledSlots: json['filled_slots'] as int? ?? 0,
      deadline: json['deadline'] != null
          ? DateTime.parse(json['deadline'] as String)
          : null,
      status: ProjectStatus.fromString(json['status'] as String? ?? 'open'),
      criteriaWeights: json['criteria_weights'] != null
          ? Map<String, double>.from(
              (json['criteria_weights'] as Map).map(
                (k, v) => MapEntry(k as String, (v as num).toDouble()),
              ),
            )
          : null,
      likesCount: json['likes_count'] as int? ?? 0,
      skillSlots: json['skill_slots'] != null
          ? Map<String, int>.from(
              (json['skill_slots'] as Map).map(
                (k, v) => MapEntry(k as String, (v as num).toInt()),
              ),
            )
          : null,
      posterUrl: json['poster_url'] as String?,
      members: json['members'] != null
          ? (json['members'] as List)
                .map((m) => ProjectMember.fromJson(m as Map<String, dynamic>))
                .toList()
          : const [],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Project copyWith({
    String? id,
    String? ownerId,
    String? title,
    String? description,
    String? category,
    List<String>? requiredSkills,
    List<String>? targetPrograms,
    List<int>? targetCohorts,
    int? memberSlots,
    int? filledSlots,
    DateTime? deadline,
    ProjectStatus? status,
    Map<String, double>? criteriaWeights,
    int? likesCount,
    Map<String, int>? skillSlots,
    String? posterUrl,
    List<ProjectMember>? members,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Project(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      targetPrograms: targetPrograms ?? this.targetPrograms,
      targetCohorts: targetCohorts ?? this.targetCohorts,
      memberSlots: memberSlots ?? this.memberSlots,
      filledSlots: filledSlots ?? this.filledSlots,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      criteriaWeights: criteriaWeights ?? this.criteriaWeights,
      likesCount: likesCount ?? this.likesCount,
      skillSlots: skillSlots ?? this.skillSlots,
      posterUrl: posterUrl ?? this.posterUrl,
      members: members ?? this.members,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
