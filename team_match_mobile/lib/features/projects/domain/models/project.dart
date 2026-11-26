import '../../../profile/domain/models/student_profile.dart';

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
  final String? preset;
  String? get presetRekomendasi => preset;
  final int likesCount;
  final Map<String, int>? skillSlots;
  final String? posterUrl;
  final List<ProjectMember> members;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? ownerName;
  final String? ownerEmail;
  final String? ownerNim;
  final String? ownerStudyProgram;
  final int? ownerCohortYear;
  final String? ownerAvatarUrl;
  final String? ownerBio;
  final double? minGpa;
  final String? prodi;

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
    this.preset,
    this.likesCount = 0,
    this.skillSlots,
    this.posterUrl,
    this.members = const [],
    required this.createdAt,
    required this.updatedAt,
    this.ownerName,
    this.ownerEmail,
    this.ownerNim,
    this.ownerStudyProgram,
    this.ownerCohortYear,
    this.ownerAvatarUrl,
    this.ownerBio,
    this.minGpa,
    this.prodi,
  });

  bool get isOpen => status == ProjectStatus.open;
  int get remainingSlots => memberSlots - filledSlots;
  bool get isFull => filledSlots >= memberSlots || remainingSlots <= 0;
  String get capacityStatusLabel => isFull ? 'Penuh' : 'Belum Penuh';

  /// Profil pemilik/inisiator proyek yang dapat langsung digunakan pada antarmuka
  StudentProfile get ownerProfile => StudentProfile(
    id: ownerId,
    fullName: ownerName ?? 'Pemilik Proyek',
    email: ownerEmail,
    studentNumberMock: ownerNim ?? '-',
    studyProgram: ownerStudyProgram ?? 'Teknik Informatika',
    cohortYear: ownerCohortYear ?? 2022,
    bio: ownerBio ?? 'Inisiator Proyek $title',
    skills: requiredSkills.isNotEmpty
        ? requiredSkills
        : const ['Inisiator Proyek'],
    interests: const [],
    avatarUrl: ownerAvatarUrl,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  /// Menghitung kebutuhan role yang masih tersisa setelah dikurangi anggota yang sudah bergabung.
  /// Contoh: Kebutuhan awal {'UI/UX': 1, 'Frontend': 1, 'Backend': 1}.
  /// Jika anggota bergabung dengan role 'Frontend' dan 'Backend', maka sisa: {'UI/UX': 1}.
  Map<String, int> get remainingRoleSlots {
    if (isFull || remainingSlots <= 0) {
      return {};
    }

    final Map<String, int> total;
    if (skillSlots != null && skillSlots!.isNotEmpty) {
      total = Map<String, int>.from(skillSlots!);
    } else if (requiredSkills.isNotEmpty) {
      total = {for (var s in requiredSkills) s: 1};
    } else {
      return remainingSlots > 0 ? {'Anggota Tim': remainingSlots} : {};
    }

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

    // Jika seluruh slot kriteria skill khusus sudah terisi tapi total kuota proyek masih ada sisa
    if (total.isEmpty && remainingSlots > 0) {
      return {'Anggota Tim': remainingSlots};
    }

    return total;
  }

  /// Daftar nama role yang masih tersedia untuk dilamar
  List<String> get availableRoles => remainingRoleSlots.keys.toList();

  factory Project.fromApiJson(Map<String, dynamic> json) {
    final createdAt =
        DateTime.tryParse(json['tanggal_buat']?.toString() ?? '') ??
        DateTime.now();

    final categoryName = json['nama_kategori']?.toString() ??
        json['kategori_id']?.toString() ??
        '';

    // 1. Ambil keahlian yang dibutuhkan dari response backend (kriteria_anggota)
    List<String> skills = [];
    if (json['required_skills'] is List) {
      skills = (json['required_skills'] as List)
          .map((s) => s.toString().trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } else if (json['required_skills'] is String && (json['required_skills'] as String).isNotEmpty) {
      skills = (json['required_skills'] as String)
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } else {
      final rawSkills = json['keahlian_pembuat']?.toString() ?? '';
      if (rawSkills.isNotEmpty) {
        skills = rawSkills
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      }
    }

    // 2. Kapasitas proyek (member_slots) dan jumlah anggota yang sudah diterima (filled_slots)
    final memberSlots = int.tryParse(json['member_slots']?.toString() ?? '') ?? 4;
    final filledSlots = int.tryParse(json['filled_slots']?.toString() ?? '') ?? 0;

    // 3. Pemetaan slot keahlian
    Map<String, int>? skillSlots;
    if (json['skill_slots'] is Map) {
      skillSlots = (json['skill_slots'] as Map).map(
        (k, v) => MapEntry(k.toString(), int.tryParse(v.toString()) ?? 1),
      );
    } else if (skills.isNotEmpty) {
      final slotsPerSkill = (memberSlots / skills.length).ceil();
      skillSlots = {for (var s in skills) s: slotsPerSkill > 0 ? slotsPerSkill : 1};
    }

    // 4. Daftar anggota yang benar-benar diterima bergabung
    List<ProjectMember> members = [];
    if (json['members'] is List) {
      members = (json['members'] as List)
          .map((m) => ProjectMember.fromJson(Map<String, dynamic>.from(m as Map)))
          .toList();
    }

    // 5. Normalisasi status proyek
    final statusStr = json['status']?.toString().toLowerCase() ?? 'aktif';
    ProjectStatus projectStatus;
    if (statusStr == 'aktif' || statusStr == 'open' || statusStr == 'buka') {
      projectStatus = ProjectStatus.open;
    } else if (statusStr == 'berjalan' || statusStr == 'in_progress') {
      projectStatus = ProjectStatus.inProgress;
    } else {
      projectStatus = ProjectStatus.closed;
    }

    Map<String, double>? criteriaWeights;
    if (json['criteria_weights'] is Map) {
      criteriaWeights = (json['criteria_weights'] as Map).map(
        (k, v) => MapEntry(k.toString(), double.tryParse(v.toString()) ?? 0.0),
      );
    }
    final presetName = json['preset_rekomendasi']?.toString() ??
        json['preset']?.toString();

    final prodiStr = json['prodi']?.toString() ??
        json['jurusan']?.toString() ??
        json['target_program']?.toString();
    final minGpaVal = double.tryParse(
      json['min_gpa']?.toString() ?? json['minGpa']?.toString() ?? '',
    );
    List<String> targetPrograms = [];
    if (json['target_programs'] is List) {
      targetPrograms = (json['target_programs'] as List)
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    } else if (prodiStr != null && prodiStr.isNotEmpty) {
      targetPrograms = [prodiStr];
    }

    return Project(
      id: (json['id'] ?? json['project_id']).toString(),
      ownerId: (json['pembuat_id'] ?? json['owner_id'] ?? '').toString(),
      title: json['nama_proyek']?.toString() ?? json['title']?.toString() ?? '',
      description: json['deskripsi']?.toString() ?? json['description']?.toString() ?? '',
      category: categoryName.isNotEmpty
          ? categoryName
          : (json['category']?.toString() ?? ''),
      requiredSkills: skills,
      targetPrograms: targetPrograms,
      targetCohorts: const [],
      memberSlots: memberSlots,
      filledSlots: filledSlots,
      status: projectStatus,
      criteriaWeights: criteriaWeights,
      preset: presetName,
      posterUrl: json['poster_url']?.toString() ?? json['posterUrl']?.toString(),
      skillSlots: skillSlots,
      members: members,
      createdAt: createdAt,
      updatedAt: createdAt,
      ownerName: json['nama_pembuat']?.toString() ?? json['owner_name']?.toString(),
      ownerEmail: json['email_pembuat']?.toString() ?? json['owner_email']?.toString(),
      ownerNim: json['nim_pembuat']?.toString() ?? json['owner_nim']?.toString(),
      ownerStudyProgram: json['jurusan_pembuat']?.toString() ?? json['owner_study_program']?.toString(),
      ownerCohortYear: int.tryParse(json['angkatan_pembuat']?.toString() ?? json['owner_cohort_year']?.toString() ?? ''),
      ownerAvatarUrl: json['foto_pembuat']?.toString() ?? json['owner_avatar_url']?.toString(),
      ownerBio: json['bio_pembuat']?.toString() ?? json['owner_bio']?.toString(),
      minGpa: minGpaVal,
      prodi: prodiStr,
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
      if (preset != null) 'preset': preset,
      if (preset != null) 'preset_rekomendasi': preset,
      'likes_count': likesCount,
      'skill_slots': skillSlots,
      'poster_url': posterUrl,
      'members': members.map((m) => m.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (ownerName != null) 'owner_name': ownerName,
      if (ownerEmail != null) 'owner_email': ownerEmail,
      if (ownerNim != null) 'owner_nim': ownerNim,
      if (ownerStudyProgram != null) 'owner_study_program': ownerStudyProgram,
      if (ownerCohortYear != null) 'owner_cohort_year': ownerCohortYear,
      if (ownerAvatarUrl != null) 'owner_avatar_url': ownerAvatarUrl,
      if (ownerBio != null) 'owner_bio': ownerBio,
      if (minGpa != null) 'min_gpa': minGpa,
      if (prodi != null) 'prodi': prodi,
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
      memberSlots: int.tryParse(json['member_slots']?.toString() ?? '') ?? 4,
      filledSlots: int.tryParse(json['filled_slots']?.toString() ?? '') ?? 0,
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
      preset: json['preset'] as String? ?? json['preset_rekomendasi'] as String?,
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
      ownerName: json['owner_name'] as String?,
      ownerEmail: json['owner_email'] as String?,
      ownerNim: json['owner_nim'] as String?,
      ownerStudyProgram: json['owner_study_program'] as String?,
      ownerCohortYear: json['owner_cohort_year'] as int?,
      ownerAvatarUrl: json['owner_avatar_url'] as String?,
      ownerBio: json['owner_bio'] as String?,
      minGpa: json['min_gpa'] != null
          ? (json['min_gpa'] as num).toDouble()
          : (json['minGpa'] != null
              ? (json['minGpa'] as num).toDouble()
              : null),
      prodi: json['prodi'] as String?,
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
    String? preset,
    int? likesCount,
    Map<String, int>? skillSlots,
    String? posterUrl,
    List<ProjectMember>? members,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? ownerName,
    String? ownerEmail,
    String? ownerNim,
    String? ownerStudyProgram,
    int? ownerCohortYear,
    String? ownerAvatarUrl,
    String? ownerBio,
    double? minGpa,
    String? prodi,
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
      preset: preset ?? this.preset,
      likesCount: likesCount ?? this.likesCount,
      skillSlots: skillSlots ?? this.skillSlots,
      posterUrl: posterUrl ?? this.posterUrl,
      members: members ?? this.members,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      ownerName: ownerName ?? this.ownerName,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      ownerNim: ownerNim ?? this.ownerNim,
      ownerStudyProgram: ownerStudyProgram ?? this.ownerStudyProgram,
      ownerCohortYear: ownerCohortYear ?? this.ownerCohortYear,
      ownerAvatarUrl: ownerAvatarUrl ?? this.ownerAvatarUrl,
      ownerBio: ownerBio ?? this.ownerBio,
      minGpa: minGpa ?? this.minGpa,
      prodi: prodi ?? this.prodi,
    );
  }
}
