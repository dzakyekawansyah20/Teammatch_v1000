import 'dart:math' as math;
import '../../../profile/domain/models/student_profile.dart';
import '../../../projects/domain/models/project.dart';
import '../models/project_recommendation.dart';
import '../models/recommendation.dart';

enum CriterionType { benefit, cost }

class CriterionConfig {
  final String key;
  final String label;
  final double weight;
  final CriterionType type;

  const CriterionConfig({
    required this.key,
    required this.label,
    required this.weight,
    this.type = CriterionType.benefit,
  });
}

class SawEngine {
  // 5 Kriteria Konfigurasi Baku (Total Bobot = 1.00) selaras dengan Laravel
  static const List<CriterionConfig> defaultCriteria = [
    CriterionConfig(
      key: 'skill_match',
      label: 'Skill',
      weight: 0.30,
      type: CriterionType.benefit,
    ),
    CriterionConfig(
      key: 'gpa',
      label: 'IPK',
      weight: 0.05,
      type: CriterionType.benefit,
    ),
    CriterionConfig(
      key: 'study_program_match',
      label: 'Program Studi',
      weight: 0.25,
      type: CriterionType.benefit,
    ),
    CriterionConfig(
      key: 'availability',
      label: 'Ketersediaan Waktu',
      weight: 0.15,
      type: CriterionType.benefit,
    ),
    CriterionConfig(
      key: 'experience',
      label: 'Portofolio',
      weight: 0.25,
      type: CriterionType.benefit,
    ),
  ];

  /// Pilihan Preset Bobot Baku Resmi (Total 100% / 1.00 per preset)
  static const Map<String, Map<String, double>> defaultWeightPresets = {
    'Standar Berimbang': {
      'skill_match': 0.30,
      'study_program_match': 0.25,
      'availability': 0.15,
      'experience': 0.25,
      'gpa': 0.05,
    },
    'Fokus Akademik': {
      'skill_match': 0.20,
      'study_program_match': 0.35,
      'availability': 0.10,
      'experience': 0.15,
      'gpa': 0.20,
    },
    'Fokus Portofolio': {
      'skill_match': 0.20,
      'study_program_match': 0.10,
      'availability': 0.10,
      'experience': 0.50,
      'gpa': 0.10,
    },
    'Fokus Keahlian': {
      'skill_match': 0.50,
      'study_program_match': 0.15,
      'availability': 0.15,
      'experience': 0.15,
      'gpa': 0.05,
    },
    // Alias untuk kompatibilitas ke belakang
    'Fokus Akademik / Lomba Ilmiah': {
      'skill_match': 0.20,
      'study_program_match': 0.35,
      'availability': 0.10,
      'experience': 0.15,
      'gpa': 0.20,
    },
    'Fokus Pengalaman / Portofolio': {
      'skill_match': 0.20,
      'study_program_match': 0.10,
      'availability': 0.10,
      'experience': 0.50,
      'gpa': 0.10,
    },
    'Fokus Keahlian Teknis': {
      'skill_match': 0.50,
      'study_program_match': 0.15,
      'availability': 0.15,
      'experience': 0.15,
      'gpa': 0.05,
    },
  };

  /// Membangun daftar kriteria yang disesuaikan dengan konfigurasi bobot spesifik proyek
  static List<CriterionConfig> getCriteriaForProject(Project project) {
    if (project.criteriaWeights == null || project.criteriaWeights!.isEmpty) {
      return defaultCriteria;
    }
    return defaultCriteria.map((c) {
      final customWeight = project.criteriaWeights![c.key];
      if (customWeight != null) {
        return CriterionConfig(
          key: c.key,
          label: c.label,
          weight: customWeight,
          type: c.type,
        );
      }
      return c;
    }).toList();
  }

  static bool validateWeights(List<CriterionConfig> criteria) {
    final sum = criteria.fold<double>(0.0, (acc, c) => acc + c.weight);
    return (sum - 1.0).abs() < 0.0001;
  }

  /// Menyeimbangkan ulang 5 bobot SAW dalam unit 5% (total tepat 1.00) dengan menghormati kriteria yang dikunci.
  static Map<String, double> rebalanceWeights(
    Map<String, double> currentWeights,
    String changedKey,
    double newVal, {
    Set<String> lockedKeys = const {},
  }) {
    final allKeys = defaultCriteria.map((c) => c.key).toList();
    if (!allKeys.contains(changedKey) || lockedKeys.contains(changedKey)) {
      return Map<String, double>.from(currentWeights);
    }

    final lockedOtherKeys = allKeys
        .where((k) => k != changedKey && lockedKeys.contains(k))
        .toList();
    final unlockedOtherKeys = allKeys
        .where((k) => k != changedKey && !lockedKeys.contains(k))
        .toList();

    final allocatedUnits = <String, int>{};
    int lockedOtherUnitsSum = 0;
    for (final k in lockedOtherKeys) {
      final u = (((currentWeights[k] ?? 0.0) * 100) / 5).round().clamp(0, 20);
      allocatedUnits[k] = u;
      lockedOtherUnitsSum += u;
    }

    final maxAvailableForChanged = (20 - lockedOtherUnitsSum).clamp(0, 20);
    final int newUnits;
    if (unlockedOtherKeys.isEmpty) {
      newUnits = maxAvailableForChanged;
    } else {
      newUnits = ((newVal * 100) / 5).round().clamp(0, maxAvailableForChanged);
    }

    allocatedUnits[changedKey] = newUnits;
    final remainingUnits = (maxAvailableForChanged - newUnits).clamp(0, 20);

    int currentOtherUnitsSum = 0;
    final currentOtherUnits = <String, int>{};
    for (final k in unlockedOtherKeys) {
      final u = (((currentWeights[k] ?? 0.0) * 100) / 5).round().clamp(0, 20);
      currentOtherUnits[k] = u;
      currentOtherUnitsSum += u;
    }

    if (unlockedOtherKeys.isNotEmpty) {
      if (remainingUnits <= 0) {
        for (final k in unlockedOtherKeys) {
          allocatedUnits[k] = 0;
        }
      } else if (currentOtherUnitsSum == 0) {
        final base = remainingUnits ~/ unlockedOtherKeys.length;
        final rem = remainingUnits % unlockedOtherKeys.length;
        for (int i = 0; i < unlockedOtherKeys.length; i++) {
          allocatedUnits[unlockedOtherKeys[i]] = base + (i < rem ? 1 : 0);
        }
      } else {
        int sumAllocated = 0;
        String? largestKey;
        int maxVal = -1;

        for (final k in unlockedOtherKeys) {
          final oldU = currentOtherUnits[k]!;
          final scaled = ((oldU * remainingUnits) / currentOtherUnitsSum)
              .round();
          allocatedUnits[k] = scaled;
          sumAllocated += scaled;
          if (scaled > maxVal) {
            maxVal = scaled;
            largestKey = k;
          }
        }

        final diff = remainingUnits - sumAllocated;
        if (diff > 0 && largestKey != null) {
          allocatedUnits[largestKey] =
              (allocatedUnits[largestKey]! + diff).clamp(0, 20);
        } else if (diff < 0) {
          int toDeduct = -diff;
          final sortedKeys = List<String>.from(unlockedOtherKeys)
            ..sort((a, b) => allocatedUnits[b]!.compareTo(allocatedUnits[a]!));
          for (final k in sortedKeys) {
            if (toDeduct <= 0) break;
            final currentVal = allocatedUnits[k]!;
            final deduct = currentVal.clamp(0, toDeduct);
            allocatedUnits[k] = currentVal - deduct;
            toDeduct -= deduct;
          }
        }
      }
    }

    final result = <String, double>{};
    for (final k in allKeys) {
      result[k] = ((allocatedUnits[k] ?? 0) * 5) / 100.0;
    }
    return result;
  }

  /// Menghitung nilai mentah (x_ij) kriteria Portofolio berdasarkan jumlah portofolio (aturan tangga).
  /// Skala diseragamkan 0.00 - 1.00 sesuai kriteria SAW lainnya.
  /// Asumsi: 5 atau lebih portofolio bernilai 1.00. Jumlah negatif atau null dianggap 0.00.
  static double portfolioScore(int? count) {
    if (count == null || count <= 0) {
      return 0.0;
    }
    if (count <= 2) {
      return 0.60;
    }
    if (count <= 4) {
      return 0.80;
    }
    return 1.00;
  }

  /// Menghitung nilai mentah (x_ij) untuk setiap kandidat terhadap kriteria proyek
  static Map<String, double> computeRawScores(
    StudentProfile candidate,
    Project project,
  ) {
    // 1. C1: Skill Match (Overlap Ratio dengan requiredSkills proyek)
    double skillScore = 0.0;
    if (project.requiredSkills.isEmpty) {
      skillScore = 1.0;
    } else {
      final candidateSkillsLower = candidate.skills
          .map((s) => s.toLowerCase().trim())
          .toSet();
      final projectSkillsLower = project.requiredSkills
          .map((s) => s.toLowerCase().trim())
          .toSet();
      final matchedCount = candidateSkillsLower
          .intersection(projectSkillsLower)
          .length;
      skillScore = matchedCount / projectSkillsLower.length;
    }

    // 2. C2: Study Program Match
    double programScore = 0.3; // baseline jika bukan target utama
    final candidateProgramLower = candidate.studyProgram.toLowerCase().trim();
    if (project.targetPrograms.any(
      (prog) => prog.toLowerCase().trim() == candidateProgramLower,
    )) {
      programScore = 1.0;
    }

    // 4. C4: Availability
    double availabilityScore;
    switch (candidate.availability.toLowerCase()) {
      case 'tersedia':
        availabilityScore = 1.0;
        break;
      case 'terbatas':
        availabilityScore = 0.6;
        break;
      case 'sibuk':
        availabilityScore = 0.2;
        break;
      default:
        availabilityScore = 0.5;
    }

    // 5. C5: Portofolio (aturan tangga berdasarkan jumlah seluruh portofolio)
    final portfolioCount = candidate.portfolioItems.isNotEmpty
        ? candidate.portfolioItems.length
        : candidate.portfolioLinks.length;
    final experienceScore = portfolioScore(portfolioCount);

    // 6. C6: Indeks Prestasi Kumulatif (IPK) skala 4.00
    final gpaScore = math.min(1.0, math.max(0.0, candidate.gpa / 4.0));

    return {
      'skill_match': skillScore,
      'study_program_match': programScore,
      'availability': availabilityScore,
      'experience': experienceScore,
      'gpa': gpaScore,
    };
  }

  /// Menjalankan kalkulasi SAW lengkap dan menghasilkan daftar rekomendasi terurut
  static List<Recommendation> rankCandidates({
    required List<StudentProfile> candidates,
    required Project project,
    List<CriterionConfig> criteria = defaultCriteria,
  }) {
    if (candidates.isEmpty) return [];

    // Gunakan kriteria dinamis berbasis proyek jika pemanggil memakai default
    final activeCriteria =
        (criteria == defaultCriteria && project.criteriaWeights != null)
        ? getCriteriaForProject(project)
        : criteria;

    // Matriks nilai mentah: candidateId -> {criterionKey: score}
    final rawMatrix = <String, Map<String, double>>{};
    for (final c in candidates) {
      rawMatrix[c.id] = computeRawScores(c, project);
    }

    // Cari nilai max dan min per kriteria untuk normalisasi
    final maxPerCriterion = <String, double>{};
    final minPerCriterion = <String, double>{};

    for (final crit in activeCriteria) {
      if (crit.key == 'experience') {
        // Skala maksimum tetap 1.00 (5+ portofolio) agar 1-2 portofolio = 60% dan 3-4 = 80%, bukan 100%
        maxPerCriterion[crit.key] = 1.0;
        minPerCriterion[crit.key] = 0.0;
        continue;
      }

      double maxVal = 0.0;
      double minVal = double.infinity;

      for (final c in candidates) {
        final val = rawMatrix[c.id]?[crit.key] ?? 0.0;
        if (val > maxVal) maxVal = val;
        if (val < minVal) minVal = val;
      }

      maxPerCriterion[crit.key] = maxVal;
      minPerCriterion[crit.key] = minVal == double.infinity ? 0.0 : minVal;
    }

    final recommendations = <Recommendation>[];
    final now = DateTime.now();

    for (final c in candidates) {
      final raw = rawMatrix[c.id]!;
      final normalized = <String, double>{};
      final contributions = <String, double>{};
      double totalScore = 0.0;

      for (final crit in activeCriteria) {
        final x = raw[crit.key] ?? 0.0;
        double r;

        if (crit.type == CriterionType.benefit) {
          final maxVal = maxPerCriterion[crit.key] ?? 0.0;
          if (maxVal == 0.0) {
            r = 0.0; // Aturan aman penanganan pembagian nol
          } else {
            r = x / maxVal;
          }
        } else {
          // Cost criterion: min / x
          final minVal = minPerCriterion[crit.key] ?? 0.0;
          if (x == 0.0) {
            r = 1.0; // Aturan aman pembagian nol
          } else {
            r = minVal / x;
          }
        }

        normalized[crit.key] = r;
        final weighted = crit.weight * r;
        contributions[crit.key] = weighted;
        totalScore += weighted;
      }

      // Generate human-readable explanation
      final skillMatchVal = raw['skill_match'] ?? 0.0;
      final isAvailable = c.availability.toLowerCase() == 'tersedia';
      final isProgramMatch = (raw['study_program_match'] ?? 0.0) >= 0.9;
      final gpaVal = c.gpa;
      final isHighGpa = gpaVal >= 3.75;

      String explanation;
      if (isHighGpa && skillMatchVal >= 0.7) {
        explanation =
            'Kandidat unggulan: Prestasi akademik sangat tinggi (IPK ${gpaVal.toStringAsFixed(2)}) dan kecocokan keahlian solid (${(skillMatchVal * 100).toInt()}%).';
      } else if (skillMatchVal >= 0.7 && isAvailable) {
        explanation =
            'Kandidat unggulan: Kecocokan keahlian sangat tinggi (${(skillMatchVal * 100).toInt()}%) dan status waktu tersedia penuh.';
      } else if (isHighGpa) {
        explanation =
            'Kandidat berprestasi: Memiliki rekam jejak akademik cemerlang (IPK ${gpaVal.toStringAsFixed(2)}) yang mendukung riset/lomba.';
      } else if (skillMatchVal >= 0.5 && isProgramMatch) {
        explanation =
            'Rekomendasi kolaborasi: Program studi sesuai target proyek dengan penguasaan keahlian yang solid.';
      } else if (skillMatchVal >= 0.5) {
        explanation =
            'Kandidat potensial: Memiliki sebagian keahlian yang dibutuhkan untuk melengkapi tim.';
      } else {
        explanation =
            'Kandidat pendukung: Memiliki motivasi kolaborasi dan potensi kontribusi umum.';
      }

      recommendations.add(
        Recommendation(
          candidateId: c.id,
          projectId: project.id,
          criterionScores: raw,
          normalizedScores: normalized,
          weightedContributions: contributions,
          totalScore: double.parse(totalScore.toStringAsFixed(4)),
          explanation: explanation,
          generatedAt: now,
          candidateProfile: c,
          candidateAvailability: c.availability,
        ),
      );
    }

    // Urutkan skor tertinggi ke terendah secara deterministik
    recommendations.sort((a, b) {
      final scoreCompare = b.totalScore.compareTo(a.totalScore);
      if (scoreCompare != 0) return scoreCompare;
      // Jika skor identik, gunakan ID kandidat untuk menjaga hasil deterministik
      return a.candidateId.compareTo(b.candidateId);
    });

    return recommendations;
  }

  // ===========================================================================
  // REKOMENDASI PROYEK UNTUK PROFIL MAHASISWA (STUDENT-TO-PROJECT MATCHING)
  // ===========================================================================

  /// 5 Kriteria Baku Rekomendasi Proyek untuk Mahasiswa (Total Bobot = 1.00)
  static const List<CriterionConfig> defaultProjectCriteria = [
    CriterionConfig(
      key: 'project_skill_match',
      label: 'Kecocokan Keahlian (Skill Match)',
      weight: 0.35,
      type: CriterionType.benefit,
    ),
    CriterionConfig(
      key: 'project_interest_match',
      label: 'Kecocokan Minat / Kategori',
      weight: 0.25,
      type: CriterionType.benefit,
    ),
    CriterionConfig(
      key: 'project_study_program_match',
      label: 'Kesesuaian Program Studi',
      weight: 0.20,
      type: CriterionType.benefit,
    ),
    CriterionConfig(
      key: 'project_slot_availability',
      label: 'Ketersediaan Kuota / Slot',
      weight: 0.10,
      type: CriterionType.benefit,
    ),
    CriterionConfig(
      key: 'project_deadline_urgency',
      label: 'Tenggat Waktu Pendaftaran',
      weight: 0.10,
      type: CriterionType.benefit,
    ),
  ];

  /// Menghitung skor mentah (x_ij) satu alternatif proyek terhadap profil mahasiswa
  static Map<String, double> computeRawProjectScores(
    StudentProfile student,
    Project project,
  ) {
    // 1. C1: Skill Match (Bobot 0.35, Benefit)
    double skillScore = 1.0;
    if (project.requiredSkills.isNotEmpty) {
      final studentSkillsLower = student.skills
          .map((s) => s.toLowerCase().trim())
          .toSet();
      final projectSkillsLower = project.requiredSkills
          .map((s) => s.toLowerCase().trim())
          .toSet();
      final matchedCount = studentSkillsLower
          .intersection(projectSkillsLower)
          .length;
      skillScore = matchedCount / projectSkillsLower.length;
    }

    // 2. C2: Interest Match (Bobot 0.25, Benefit)
    double interestScore = 0.2; // baseline
    final projectKeywords = [
      project.category.toLowerCase().trim(),
      ...project.title.toLowerCase().split(RegExp(r'\s+')),
    ];
    for (final interest in student.interests) {
      final intLower = interest.toLowerCase().trim();
      if (projectKeywords.any(
        (kw) => kw.contains(intLower) || intLower.contains(kw),
      )) {
        interestScore += 0.4;
      }
    }
    interestScore = math.min(1.0, interestScore);

    // 3. C3: Study Program Match (Bobot 0.20, Benefit)
    double programScore = 0.3; // baseline jika bukan target khusus
    final studentProgLower = student.studyProgram.toLowerCase().trim();
    if (project.targetPrograms.isEmpty ||
        project.targetPrograms.any(
          (prog) => prog.toLowerCase().trim() == studentProgLower,
        )) {
      programScore = 1.0;
    }

    // 4. C4: Slot Availability (Bobot 0.10, Benefit)
    double slotScore = 0.5;
    if (project.memberSlots > 0) {
      slotScore = (project.remainingSlots / project.memberSlots).clamp(
        0.0,
        1.0,
      );
    }

    // 5. C5: Deadline Urgency / Aktualitas (Bobot 0.10, Benefit)
    double deadlineScore = 0.7; // default bila tanpa deadline
    if (project.deadline != null) {
      final days = project.deadline!.difference(DateTime.now()).inDays;
      if (days > 14) {
        deadlineScore = 1.0;
      } else if (days >= 7) {
        deadlineScore = 0.8;
      } else if (days >= 3) {
        deadlineScore = 0.5;
      } else if (days >= 0) {
        deadlineScore = 0.3;
      } else {
        deadlineScore = 0.1; // sudah lewat batas
      }
    }

    return {
      'project_skill_match': skillScore,
      'project_interest_match': interestScore,
      'project_study_program_match': programScore,
      'project_slot_availability': slotScore,
      'project_deadline_urgency': deadlineScore,
    };
  }

  /// Menjalankan perankingan SAW untuk seluruh proyek terhadap profil mahasiswa
  static List<ProjectRecommendation> rankProjectsForStudent({
    required StudentProfile student,
    required List<Project> projects,
    List<CriterionConfig> criteria = defaultProjectCriteria,
  }) {
    if (projects.isEmpty) return [];

    // Matriks nilai mentah: projectId -> {criterionKey: score}
    final rawMatrix = <String, Map<String, double>>{};
    for (final p in projects) {
      rawMatrix[p.id] = computeRawProjectScores(student, p);
    }

    // Cari nilai max per kriteria untuk normalisasi benefit
    final maxPerCriterion = <String, double>{};
    for (final crit in criteria) {
      double maxVal = 0.0;
      for (final p in projects) {
        final val = rawMatrix[p.id]?[crit.key] ?? 0.0;
        if (val > maxVal) maxVal = val;
      }
      maxPerCriterion[crit.key] = maxVal;
    }

    final recommendations = <ProjectRecommendation>[];

    for (final p in projects) {
      final raw = rawMatrix[p.id]!;
      final normalized = <String, double>{};
      final contributions = <String, double>{};
      double totalScore = 0.0;

      for (final crit in criteria) {
        final x = raw[crit.key] ?? 0.0;
        final maxVal = maxPerCriterion[crit.key] ?? 0.0;
        final r = maxVal == 0.0 ? 0.0 : (x / maxVal);

        normalized[crit.key] = r;
        final weighted = crit.weight * r;
        contributions[crit.key] = weighted;
        totalScore += weighted;
      }

      // Deteksi keahlian yang cocok (matched skills)
      final studentSkillsLower = student.skills
          .map((s) => s.toLowerCase().trim())
          .toSet();
      final matchedSkills = p.requiredSkills.where((ps) {
        return studentSkillsLower.contains(ps.toLowerCase().trim());
      }).toList();

      // Penjelasan kecocokan yang informatif dan relevan
      final skillScore = raw['project_skill_match'] ?? 0.0;
      final programScore = raw['project_study_program_match'] ?? 0.0;
      final interestScore = raw['project_interest_match'] ?? 0.0;

      String matchReason;
      if (skillScore >= 0.8 && programScore >= 0.9) {
        matchReason =
            'Sangat Cocok: Keahlian dan program studi Anda selaras sempurna dengan proyek ini.';
      } else if (skillScore >= 0.6) {
        matchReason =
            'Cocok: Anda menguasai keahlian utama yang dibutuhkan tim proyek ini.';
      } else if (interestScore >= 0.6) {
        matchReason =
            'Sesuai Minat: Topik proyek ini sangat relevan dengan ketertarikan Anda.';
      } else if (programScore >= 0.9) {
        matchReason =
            'Relevan: Proyek ditargetkan khusus untuk mahasiswa program studi Anda.';
      } else {
        matchReason =
            'Peluang Bagus: Lowongan proyek terbuka untuk memperluas portofolio Anda.';
      }

      recommendations.add(
        ProjectRecommendation(
          project: p,
          score: double.parse(totalScore.toStringAsFixed(4)),
          criterionScores: raw,
          normalizedScores: normalized,
          weightedContributions: contributions,
          matchReason: matchReason,
          matchedSkills: matchedSkills,
        ),
      );
    }

    // Urutkan skor tertinggi ke terendah secara deterministik
    recommendations.sort((a, b) {
      final scoreCompare = b.score.compareTo(a.score);
      if (scoreCompare != 0) return scoreCompare;
      return a.project.id.compareTo(b.project.id);
    });

    return recommendations;
  }
}
