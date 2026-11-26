import 'portfolio_item.dart';

class StudentProfile {
  final String id;
  final String fullName;
  final String? email;
  final String studentNumberMock;
  final String studyProgram;
  final int cohortYear;
  final String bio;
  final List<String> skills;
  final List<String> interests;
  final List<String> portfolioLinks;
  final List<PortfolioItem> portfolioItems;
  final String availability; // e.g., 'Tersedia', 'Sibuk', 'Terbatas'
  final int projectCount; // jumlah proyek yang pernah diselesaikan / diikuti
  final double gpa; // Indeks Prestasi Kumulatif skala 4.00
  final String? avatarUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get portfolioVerificationStatus {
    if (portfolioItems.isEmpty) return 'unsubmitted';
    if (portfolioItems.any((item) => item.verificationStatus == 'revision' || item.verificationStatus == 'revisi')) {
      return 'revision';
    }
    if (portfolioItems.any((item) => item.verificationStatus == 'pending' || item.verificationStatus == 'menunggu')) {
      return 'pending';
    }
    if (portfolioItems.any((item) => item.verificationStatus == 'verified' || item.verificationStatus == 'terverifikasi')) {
      return 'verified';
    }
    return 'unsubmitted';
  }

  const StudentProfile({
    required this.id,
    required this.fullName,
    this.email,
    required this.studentNumberMock,
    required this.studyProgram,
    required this.cohortYear,
    required this.bio,
    required this.skills,
    required this.interests,
    this.portfolioLinks = const [],
    this.portfolioItems = const [],
    this.availability = 'Tersedia',
    this.projectCount = 0,
    this.gpa = 3.50,
    this.avatarUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      if (email != null) 'email': email,
      'student_number_mock': studentNumberMock,
      'study_program': studyProgram,
      'cohort_year': cohortYear,
      'bio': bio,
      'skills': skills,
      'interests': interests,
      'portfolio_links': portfolioLinks,
      'portfolio_items': portfolioItems.map((e) => e.toJson()).toList(),
      'availability': availability,
      'project_count': projectCount,
      'gpa': gpa,
      'avatar_url': avatarUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    final links = json['portfolio_links'] != null
        ? List<String>.from(json['portfolio_links'] as List)
        : const <String>[];

    List<PortfolioItem> items = const [];
    if (json['portfolio_items'] != null) {
      items = (json['portfolio_items'] as List)
          .map((e) => PortfolioItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } else if (links.isNotEmpty) {
      items = links
          .map(
            (link) => PortfolioItem(
              id: link,
              title: 'Portofolio Tautan',
              link: link,
              description: 'Tautan portofolio eksternal.',
            ),
          )
          .toList();
    }

    return StudentProfile(
      id: json['id'] as String,
      fullName: json['full_name'] as String,
      email: json['email'] as String?,
      studentNumberMock: json['student_number_mock'] as String,
      studyProgram: json['study_program'] as String,
      cohortYear: json['cohort_year'] as int,
      bio: json['bio'] as String,
      skills: List<String>.from(json['skills'] as List),
      interests: List<String>.from(json['interests'] as List),
      portfolioLinks: links,
      portfolioItems: items,
      availability: json['availability'] as String? ?? 'Tersedia',
      projectCount: json['project_count'] as int? ?? 0,
      gpa: (json['gpa'] as num?)?.toDouble() ?? 3.50,
      avatarUrl: (json['avatar_url'] ?? json['foto_profil'])?.toString(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  factory StudentProfile.fromApiJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ??
        json['candidate_id']?.toString() ??
        '';
    final fullName = json['nama']?.toString() ??
        json['name']?.toString() ??
        json['full_name']?.toString() ??
        'Mahasiswa $id';
    final email = json['email']?.toString();
    final nim = json['nim']?.toString() ??
        json['student_number_mock']?.toString() ??
        '-';
    final studyProgram = json['jurusan']?.toString() ??
        json['study_program']?.toString() ??
        'Teknik Informatika';
    final cohortYear = int.tryParse(json['angkatan']?.toString() ?? '') ??
        int.tryParse(json['cohort_year']?.toString() ?? '') ??
        2022;
    final bio = json['bio']?.toString() ?? '';

    List<String> skills = [];
    if (json['keahlian'] != null) {
      if (json['keahlian'] is List) {
        skills = List<String>.from(json['keahlian']);
      } else {
        skills = json['keahlian']
            .toString()
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      }
    } else if (json['skills'] != null) {
      if (json['skills'] is List) {
        skills = List<String>.from(json['skills']);
      }
    }

    List<String> interests = [];
    if (json['minat'] != null) {
      if (json['minat'] is List) {
        interests = List<String>.from(json['minat']);
      } else {
        interests = json['minat']
            .toString()
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      }
    } else if (json['interests'] != null) {
      if (json['interests'] is List) {
        interests = List<String>.from(json['interests']);
      }
    }

    String? avatarUrl;
    final avatarCandidates = [
      json['avatar_url'],
      json['foto_profil'],
      json['avatar'],
      json['profile_photo'],
      json['profile_picture'],
    ];
    for (final candidate in avatarCandidates) {
      if (candidate != null) {
        final val = candidate.toString().trim();
        if (val.isNotEmpty && val != 'null' && !val.startsWith('blob:')) {
          avatarUrl = val;
          break;
        }
      }
    }

    // Availability normalizer
    String rawAvail = (json['availability'] ??
            json['ketersediaan'] ??
            json['ketersediaan_waktu'] ??
            'Tersedia')
        .toString()
        .trim();
    String availability = 'Tersedia';
    if (rawAvail.toLowerCase() == 'sibuk') {
      availability = 'Sibuk';
    } else if (rawAvail.toLowerCase() == 'terbatas') {
      availability = 'Terbatas';
    } else {
      availability = 'Tersedia';
    }

    // GPA normalizer
    final rawGpa = json['gpa'] ?? json['ipk'];
    double gpa = 3.50;
    if (rawGpa != null) {
      if (rawGpa is num) {
        gpa = rawGpa.toDouble();
      } else {
        gpa = double.tryParse(rawGpa.toString()) ?? 3.50;
      }
    }

    // Portfolio links & items
    List<String> portfolioLinks = [];
    if (json['portfolio_links'] != null && json['portfolio_links'] is List) {
      portfolioLinks = List<String>.from(json['portfolio_links']);
    } else if (json['tautan'] != null) {
      if (json['tautan'] is List) {
        portfolioLinks = List<String>.from(json['tautan']);
      } else {
        portfolioLinks = json['tautan']
            .toString()
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      }
    } else if (json['links'] != null && json['links'] is List) {
      portfolioLinks = List<String>.from(json['links']);
    }

    List<PortfolioItem> items = [];
    final rawItems = json['portfolio_items'] ?? json['portofolio'];
    if (rawItems is List) {
      for (var i = 0; i < rawItems.length; i++) {
        final raw = rawItems[i];
        if (raw is Map) {
          final m = Map<String, dynamic>.from(raw);
          if (m['id'] == null) m['id'] = 'porto-$id-$i';
          if (m['title'] == null) m['title'] = 'Portofolio ${i + 1}';
          items.add(PortfolioItem.fromJson(m));
        } else if (raw is String && raw.isNotEmpty) {
          items.add(
            PortfolioItem(
              id: 'porto-$id-$i',
              title: 'Portofolio Tautan',
              link: raw,
              description: raw,
              verificationStatus: 'verified',
            ),
          );
        }
      }
    } else if (rawItems != null && rawItems.toString().isNotEmpty) {
      final rawPorto = rawItems.toString();
      items.add(
        PortfolioItem(
          id: 'porto-$id',
          title: 'Portofolio Utama',
          link: rawPorto,
          description: json['pengalaman']?.toString() ?? 'Portofolio mahasiswa',
          verificationStatus: 'verified',
        ),
      );
    }

    if (portfolioLinks.isEmpty && items.isNotEmpty) {
      portfolioLinks = items
          .map((e) => e.link ?? '')
          .where((l) => l.isNotEmpty)
          .toList();
    }

    final now = DateTime.now();

    return StudentProfile(
      id: id,
      fullName: fullName,
      email: email,
      studentNumberMock: nim,
      studyProgram: studyProgram,
      cohortYear: cohortYear,
      bio: bio,
      skills: skills,
      interests: interests,
      portfolioLinks: portfolioLinks,
      portfolioItems: items,
      availability: availability,
      projectCount: json['project_count'] as int? ?? 0,
      gpa: gpa,
      avatarUrl: avatarUrl,
      createdAt: now,
      updatedAt: now,
    );
  }

  StudentProfile copyWith({
    String? id,
    String? fullName,
    String? email,
    String? studentNumberMock,
    String? studyProgram,
    int? cohortYear,
    String? bio,
    List<String>? skills,
    List<String>? interests,
    List<String>? portfolioLinks,
    List<PortfolioItem>? portfolioItems,
    String? availability,
    int? projectCount,
    double? gpa,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StudentProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      studentNumberMock: studentNumberMock ?? this.studentNumberMock,
      studyProgram: studyProgram ?? this.studyProgram,
      cohortYear: cohortYear ?? this.cohortYear,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
      interests: interests ?? this.interests,
      portfolioLinks: portfolioLinks ?? this.portfolioLinks,
      portfolioItems: portfolioItems ?? this.portfolioItems,
      availability: availability ?? this.availability,
      projectCount: projectCount ?? this.projectCount,
      gpa: gpa ?? this.gpa,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
