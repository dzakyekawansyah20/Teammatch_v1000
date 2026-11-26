import 'package:flutter_test/flutter_test.dart';
import 'package:team_match_mobile/features/profile/domain/models/student_profile.dart';
import 'package:team_match_mobile/features/projects/domain/models/project.dart';
import 'package:team_match_mobile/features/recommendations/domain/services/saw_engine.dart';

void main() {
  group('SPK SAW Engine Mathematical & Quality Gate Tests', () {
    final now = DateTime.now();

    final testProject = Project(
      id: 'proj-test',
      ownerId: 'student-owner',
      title: 'Aplikasi IoT & AI Pertanian Cerdas',
      description: 'Proyek PJBL integrasi sensor dan machine learning',
      category: 'IoT & Lingkungan',
      requiredSkills: ['Flutter', 'IoT', 'Python'],
      targetPrograms: ['Teknik Informatika', 'Teknik Komputer'],
      targetCohorts: [2022, 2023],
      memberSlots: 3,
      createdAt: now,
      updatedAt: now,
    );

    final candidateA = StudentProfile(
      id: 'candidate-a',
      fullName: 'Kandidat Sempurna',
      studentNumberMock: '220101111',
      studyProgram: 'Teknik Informatika',
      cohortYear: 2022,
      bio: 'Ahli Flutter dan IoT',
      skills: ['Flutter', 'IoT', 'Python', 'Dart'],
      interests: ['IoT & Lingkungan', 'Mobile App'],
      portfolioLinks: ['https://github.com/a/p1', 'https://github.com/a/p2'],
      availability: 'Tersedia',
      projectCount: 4,
      createdAt: now,
      updatedAt: now,
    );

    final candidateB = StudentProfile(
      id: 'candidate-b',
      fullName: 'Kandidat Parsial',
      studentNumberMock: '220101222',
      studyProgram: 'Sistem Informasi',
      cohortYear: 2023,
      bio: 'Memahami dasar Python',
      skills: ['Python', 'SQL'],
      interests: ['EdTech'],
      portfolioLinks: [],
      availability: 'Terbatas',
      projectCount: 1,
      createdAt: now,
      updatedAt: now,
    );

    final candidateZero = StudentProfile(
      id: 'candidate-zero',
      fullName: 'Kandidat Nilai Nol',
      studentNumberMock: '220101333',
      studyProgram: 'Akuntansi',
      cohortYear: 2020,
      bio: 'Tanpa skill relevan',
      skills: ['Excel'],
      interests: ['Keuangan'],
      portfolioLinks: [],
      availability: 'Sibuk',
      projectCount: 0,
      createdAt: now,
      updatedAt: now,
    );

    test('1. Total bobot kriteria harus tepat 1.00', () {
      final isValid = SawEngine.validateWeights(SawEngine.defaultCriteria);
      expect(isValid, isTrue);

      final totalWeight = SawEngine.defaultCriteria.fold<double>(
        0.0,
        (acc, c) => acc + c.weight,
      );
      expect(totalWeight, closeTo(1.00, 0.0001));
    });

    test('2. Normalisasi Benefit dan perhitungan raw scores', () {
      final rawA = SawEngine.computeRawScores(candidateA, testProject);
      final rawB = SawEngine.computeRawScores(candidateB, testProject);

      // C1: Candidate A matches 3 of 3 skills -> 1.0
      expect(rawA['skill_match'], 1.0);
      // C1: Candidate B matches 1 of 3 skills -> 1/3 ~ 0.333
      expect(rawB['skill_match']!, closeTo(0.333, 0.01));

      // Program studi: Candidate A is in target -> 1.0, Candidate B is not -> 0.3
      expect(rawA['study_program_match'], 1.0);
      expect(rawB['study_program_match'], 0.3);

      // Availability: Candidate A 'Tersedia' -> 1.0, Candidate B 'Terbatas' -> 0.6
      expect(rawA['availability'], 1.0);
      expect(rawB['availability'], 0.6);
    });

    test('3. Perankingan deterministik (Skor tertinggi di peringkat 1)', () {
      final results = SawEngine.rankCandidates(
        candidates: [candidateB, candidateA, candidateZero],
        project: testProject,
      );

      expect(results.length, 3);
      // Kandidat A harus peringkat 1
      expect(results[0].candidateId, 'candidate-a');
      expect(results[0].totalScore, greaterThan(results[1].totalScore));
      // Kandidat Zero harus paling bawah
      expect(results[2].candidateId, 'candidate-zero');
    });

    test('4. Penanganan list kandidat kosong', () {
      final results = SawEngine.rankCandidates(
        candidates: [],
        project: testProject,
      );
      expect(results, isEmpty);
    });

    test('5. Penanganan nilai nol dan pembagian nol tanpa NaN / Infinity', () {
      final results = SawEngine.rankCandidates(
        candidates: [candidateZero],
        project: testProject,
      );

      expect(results.length, 1);
      final rec = results.first;

      // Pastikan totalScore berupa angka valid (bukan NaN atau Infinite)
      expect(rec.totalScore.isNaN, isFalse);
      expect(rec.totalScore.isInfinite, isFalse);

      for (final val in rec.normalizedScores.values) {
        expect(val.isNaN, isFalse);
        expect(val.isInfinite, isFalse);
        expect(val, greaterThanOrEqualTo(0.0));
        expect(val, lessThanOrEqualTo(1.0));
      }
    });

    test(
      '6. Penanganan kandidat dengan skor identik (deterministik stabil)',
      () {
        final candidateA2 = candidateA.copyWith(
          id: 'candidate-a2',
          studentNumberMock: '220101112',
        );

        final results = SawEngine.rankCandidates(
          candidates: [candidateA2, candidateA],
          project: testProject,
        );

        expect(results.length, 2);
        expect(results[0].totalScore, equals(results[1].totalScore));
        // Urutan stabil berdasarkan ID kandidat
        expect(results[0].candidateId, 'candidate-a');
        expect(results[1].candidateId, 'candidate-a2');
      },
    );

    test('7. Kontribusi terbobot harus sesuai penjumlahan total', () {
      final results = SawEngine.rankCandidates(
        candidates: [candidateA],
        project: testProject,
      );

      final rec = results.first;
      final sumOfContributions = rec.weightedContributions.values.fold<double>(
        0.0,
        (acc, v) => acc + v,
      );

      expect(sumOfContributions, closeTo(rec.totalScore, 0.001));
    });

    test('8. Normalisasi Cost criterion berfungsi benar jika dikonfigurasi', () {
      const costCriteria = [
        CriterionConfig(
          key: 'skill_match',
          label: 'Kriteria Biaya',
          weight: 1.0,
          type: CriterionType.cost,
        ),
      ];

      final results = SawEngine.rankCandidates(
        candidates: [candidateA, candidateB],
        project: testProject,
        criteria: costCriteria,
      );

      expect(results.length, 2);
      // Pada cost criterion: min(x) / x, kandidat dengan nilai x lebih kecil mendapat normalized lebih tinggi
      expect(results[0].candidateId, 'candidate-b');
    });

    test('9. C6: Raw score IPK dihitung proporsional terhadap skala 4.00', () {
      final candHighGpa = candidateA.copyWith(gpa: 3.80);
      final candLowGpa = candidateB.copyWith(gpa: 3.00);

      final rawA = SawEngine.computeRawScores(candHighGpa, testProject);
      final rawB = SawEngine.computeRawScores(candLowGpa, testProject);

      expect(rawA['gpa'], closeTo(3.80 / 4.0, 0.001));
      expect(rawB['gpa'], closeTo(3.00 / 4.0, 0.001));
    });

    test(
      '10. Custom weights per proyek (Fleksibilitas Lomba: IPK diutamakan mengalahkan pengalaman)',
      () {
        // Kandidat 1: IPK sangat tinggi (3.95), tapi tanpa pengalaman proyek
        final candAkademik = candidateA.copyWith(
          id: 'cand-akademik',
          gpa: 3.95,
          projectCount: 0,
          portfolioLinks: [],
        );

        // Kandidat 2: IPK sedang (3.10), tapi banyak pengalaman proyek & portofolio
        final candPraktisi = candidateA.copyWith(
          id: 'cand-praktisi',
          gpa: 3.10,
          projectCount: 5,
          portfolioLinks: ['https://p1', 'https://p2', 'https://p3'],
        );

        // Skenario 1: Proyek Lomba KTI dengan bobot IPK tinggi (35%) dan Pengalaman rendah (5%)
        final lombaAkademikProject = testProject.copyWith(
          id: 'proj-lomba-kti',
          criteriaWeights: {
            'gpa': 0.35,
            'skill_match': 0.25,
            'interest_match': 0.15,
            'study_program_match': 0.10,
            'experience': 0.05,
            'availability': 0.10,
          },
        );

        final resultsAkademik = SawEngine.rankCandidates(
          candidates: [candPraktisi, candAkademik],
          project: lombaAkademikProject,
        );

        // Pada proyek lomba dengan bobot IPK tinggi, candAkademik harus menjadi Peringkat 1
        expect(resultsAkademik[0].candidateId, 'cand-akademik');
        expect(resultsAkademik[1].candidateId, 'cand-praktisi');

        // Skenario 2: Proyek PJBL Praktikal dengan bobot Pengalaman tinggi (35%) dan IPK rendah (5%)
        final praktikalProject = testProject.copyWith(
          id: 'proj-praktikal',
          criteriaWeights: {
            'experience': 0.35,
            'skill_match': 0.25,
            'interest_match': 0.15,
            'study_program_match': 0.10,
            'gpa': 0.05,
            'availability': 0.10,
          },
        );

        final resultsPraktikal = SawEngine.rankCandidates(
          candidates: [candAkademik, candPraktisi],
          project: praktikalProject,
        );

        // Pada proyek praktikal dengan bobot Pengalaman tinggi, candPraktisi harus menjadi Peringkat 1
        expect(resultsPraktikal[0].candidateId, 'cand-praktisi');
        expect(resultsPraktikal[1].candidateId, 'cand-akademik');
      },
    );

    test('11. Seluruh preset bobot baku memiliki total tepat 1.00', () {
      for (final entry in SawEngine.defaultWeightPresets.entries) {
        final total = entry.value.values.fold<double>(0.0, (acc, v) => acc + v);
        expect(
          total,
          closeTo(1.00, 0.0001),
          reason: 'Preset ${entry.key} total bobot harus 1.00',
        );
      }
    });

    test('12. Fungsi portfolioScore mengikuti aturan tangga (0/0.60/0.80/1.00)', () {
      expect(SawEngine.portfolioScore(null), 0.0);
      expect(SawEngine.portfolioScore(-5), 0.0);
      expect(SawEngine.portfolioScore(-1), 0.0);
      expect(SawEngine.portfolioScore(0), 0.0);
      expect(SawEngine.portfolioScore(1), 0.60);
      expect(SawEngine.portfolioScore(2), 0.60);
      expect(SawEngine.portfolioScore(3), 0.80);
      expect(SawEngine.portfolioScore(4), 0.80);
      expect(SawEngine.portfolioScore(5), 1.00);
      expect(SawEngine.portfolioScore(6), 1.00);
      expect(SawEngine.portfolioScore(10), 1.00);
    });

    test('13. Urutan SAW berubah sesuai aturan tangga portofolio (0, 1, 3, 5)', () {
      StudentProfile makeCandidate(String id, int portoCount) {
        final links = List.generate(portoCount, (i) => 'https://example.com/$id/$i');
        return StudentProfile(
          id: id,
          fullName: 'Kandidat $id',
          studentNumberMock: id,
          studyProgram: 'Teknik Informatika',
          cohortYear: 2022,
          bio: 'Bio',
          skills: const ['Flutter', 'IoT', 'Python'],
          interests: const ['IoT & Lingkungan'],
          portfolioLinks: links,
          availability: 'Tersedia',
          gpa: 3.50,
          createdAt: now,
          updatedAt: now,
        );
      }

      final c0 = makeCandidate('c0', 0);
      final c1 = makeCandidate('c1', 1);
      final c3 = makeCandidate('c3', 3);
      final c5 = makeCandidate('c5', 5);

      final ranked = SawEngine.rankCandidates(
        candidates: [c0, c1, c3, c5],
        project: testProject,
      );

      expect(ranked.map((r) => r.candidateId).toList(), ['c5', 'c3', 'c1', 'c0']);
      expect(SawEngine.computeRawScores(c5, testProject)['experience'], 1.00);
      expect(SawEngine.computeRawScores(c3, testProject)['experience'], 0.80);
      expect(SawEngine.computeRawScores(c1, testProject)['experience'], 0.60);
      expect(SawEngine.computeRawScores(c0, testProject)['experience'], 0.0);
      expect(ranked[0].normalizedScores['experience'], closeTo(1.0, 0.0001));
      expect(ranked[1].normalizedScores['experience'], closeTo(0.8, 0.0001));
      expect(ranked[2].normalizedScores['experience'], closeTo(0.6, 0.0001));
      expect(ranked[3].normalizedScores['experience'], closeTo(0.0, 0.0001));

      // Jika kandidat tertinggi hanya memiliki 3 portofolio (0.80), tetap 0.80 (80%), bukan 100%
      final rankedMax80 = SawEngine.rankCandidates(
        candidates: [c0, c1, c3],
        project: testProject,
      );
      expect(rankedMax80[0].candidateId, 'c3');
      expect(rankedMax80[0].normalizedScores['experience'], closeTo(0.80, 0.0001));
      expect(rankedMax80[1].normalizedScores['experience'], closeTo(0.60, 0.0001));
      expect(rankedMax80[2].normalizedScores['experience'], closeTo(0.0, 0.0001));
    });

    test('14. Kunci bobot (rebalanceWeights) menjaga kriteria terkunci tetap utuh dan total 100%', () {
      final start = Map<String, double>.from(
        SawEngine.defaultWeightPresets['Standar Berimbang']!,
      );
      // Kunci IPK (0.05) dan Portofolio (0.25), lalu naikkan Skill ke 0.50
      final updated = SawEngine.rebalanceWeights(
        start,
        'skill_match',
        0.50,
        lockedKeys: {'gpa', 'experience'},
      );

      expect(updated['gpa'], 0.05);
      expect(updated['experience'], 0.25);
      expect(updated['skill_match'], 0.50);
      final total = updated.values.fold<double>(0.0, (a, b) => a + b);
      expect(total, closeTo(1.0, 0.0001));
    });
  });
}
