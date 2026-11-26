<?php

namespace App\Services;

use App\Models\Student;
use App\Models\Project;
use App\Models\SawWeight;
use Illuminate\Support\Str;

class SawCalculationService
{
    public const PRESETS = [
        'Standar Berimbang' => [
            'name' => 'Standar Berimbang',
            'desc' => 'Bobot merata dengan fokus seimbang antara keahlian dan kriteria pendukung.',
            'weights' => [
                'skill_match' => 0.30,
                'study_program_match' => 0.25,
                'availability' => 0.15,
                'experience' => 0.25,
                'gpa' => 0.05,
            ],
            'percentages' => [
                'Skill' => 30,
                'Program Studi' => 25,
                'Ketersediaan Waktu' => 15,
                'Portofolio' => 25,
                'IPK' => 5,
            ],
        ],
        'Fokus Akademik' => [
            'name' => 'Fokus Akademik',
            'desc' => 'Memprioritaskan kesesuaian program studi dan pencapaian akademik (IPK).',
            'weights' => [
                'skill_match' => 0.20,
                'study_program_match' => 0.35,
                'availability' => 0.10,
                'experience' => 0.15,
                'gpa' => 0.20,
            ],
            'percentages' => [
                'Skill' => 20,
                'Program Studi' => 35,
                'Ketersediaan Waktu' => 10,
                'Portofolio' => 15,
                'IPK' => 20,
            ],
        ],
        'Fokus Portofolio' => [
            'name' => 'Fokus Portofolio',
            'desc' => 'Mengutamakan karya portofolio dan pengalaman terverifikasi.',
            'weights' => [
                'skill_match' => 0.20,
                'study_program_match' => 0.10,
                'availability' => 0.10,
                'experience' => 0.50,
                'gpa' => 0.10,
            ],
            'percentages' => [
                'Skill' => 20,
                'Program Studi' => 10,
                'Ketersediaan Waktu' => 10,
                'Portofolio' => 50,
                'IPK' => 10,
            ],
        ],
        'Fokus Keahlian' => [
            'name' => 'Fokus Keahlian',
            'desc' => 'Menitikberatkan kecocokan teknis (hard skills) sebagai prioritas utama tim.',
            'weights' => [
                'skill_match' => 0.50,
                'study_program_match' => 0.15,
                'availability' => 0.15,
                'experience' => 0.15,
                'gpa' => 0.05,
            ],
            'percentages' => [
                'Skill' => 50,
                'Program Studi' => 15,
                'Ketersediaan Waktu' => 15,
                'Portofolio' => 15,
                'IPK' => 5,
            ],
        ],
    ];

    public static function normalizePresetName(?string $name): string
    {
        $normalized = Str::lower(trim((string) $name));

        return match ($normalized) {
            'akademik', 'fokus akademik' => 'Fokus Akademik',
            'portofolio', 'fokus portofolio', 'pengalaman', 'fokus pengalaman' => 'Fokus Portofolio',
            'keahlian', 'fokus keahlian', 'teknis', 'fokus keahlian teknis' => 'Fokus Keahlian',
            default => 'Standar Berimbang',
        };
    }

    public static function getPresetWeights(?string $name): array
    {
        $key = self::normalizePresetName($name);
        return self::PRESETS[$key]['weights'] ?? self::PRESETS['Standar Berimbang']['weights'];
    }

    public static function getPresetDetails(?string $name): array
    {
        $key = self::normalizePresetName($name);
        return self::PRESETS[$key] ?? self::PRESETS['Standar Berimbang'];
    }

    public static function getDefaultCriteria(array $customWeights = []): array
    {
        $weights = !empty($customWeights) ? $customWeights : self::getPresetWeights('Standar Berimbang');

        return [
            ['key' => 'skill_match', 'label' => 'Skill', 'weight' => $weights['skill_match'] ?? 0.30, 'type' => 'benefit'],
            ['key' => 'study_program_match', 'label' => 'Program Studi', 'weight' => $weights['study_program_match'] ?? 0.25, 'type' => 'benefit'],
            ['key' => 'availability', 'label' => 'Ketersediaan Waktu', 'weight' => $weights['availability'] ?? 0.15, 'type' => 'benefit'],
            ['key' => 'experience', 'label' => 'Portofolio', 'weight' => $weights['experience'] ?? 0.25, 'type' => 'benefit'],
            ['key' => 'gpa', 'label' => 'IPK', 'weight' => $weights['gpa'] ?? 0.05, 'type' => 'benefit'],
        ];
    }

    public static function criterionKey(string $name): string
    {
        $normalized = Str::lower($name);

        return match (true) {
            str_contains($normalized, 'keahlian'), str_contains($normalized, 'skill') => 'skill_match',
            str_contains($normalized, 'minat'), str_contains($normalized, 'interest') => 'interest_match',
            str_contains($normalized, 'prodi'), str_contains($normalized, 'jurusan'), str_contains($normalized, 'program studi') => 'study_program_match',
            str_contains($normalized, 'waktu'), str_contains($normalized, 'komitmen'), str_contains($normalized, 'availability') => 'availability',
            str_contains($normalized, 'pengalaman'), str_contains($normalized, 'portofolio'), str_contains($normalized, 'experience') => 'experience',
            str_contains($normalized, 'ipk'), str_contains($normalized, 'gpa') => 'gpa',
            default => Str::slug($name, '_'),
        };
    }

    public static function computeRawScores(Student $candidate, Project $project): array
    {
        // 1. C1: Skill Match
        $skillScore = 0.0;
        $reqSkills = $project->required_skills ?? [];
        if (empty($reqSkills)) {
            $skillScore = 1.0;
        } else {
            $candidateSkillsLower = array_map(fn($s) => strtolower(trim($s)), $candidate->skills ?? []);
            $matchedCount = 0;
            foreach ($reqSkills as $req) {
                if (in_array(strtolower(trim($req)), $candidateSkillsLower)) {
                    $matchedCount++;
                }
            }
            $skillScore = count($reqSkills) > 0 ? $matchedCount / count($reqSkills) : 0.0;
        }

        // 2. C2: Study Program Match
        $programScore = 0.3;
        $candidateProgram = strtolower(trim((string) ($candidate->prodi ?? '')));
        $targetProgs = array_map(fn($p) => strtolower(trim((string) $p)), $project->target_programs ?? []);
        if (!empty($project->jurusan)) {
            foreach (explode(',', (string) $project->jurusan) as $j) {
                $trimmedJ = strtolower(trim($j));
                if (!empty($trimmedJ)) {
                    $targetProgs[] = $trimmedJ;
                }
            }
        }
        $targetProgs = array_unique(array_filter($targetProgs));
        if (empty($targetProgs) || in_array($candidateProgram, $targetProgs)) {
            $programScore = 1.0;
        }

        // 3. C3: Availability (Ketersediaan Waktu)
        $avail = strtolower(trim((string) ($candidate->availability ?? 'tersedia')));
        $availabilityScore = match ($avail) {
            'tersedia' => 1.0,
            'terbatas' => 0.6,
            'sibuk' => 0.2,
            default => 0.5,
        };

        // 4. C4: Portofolio (Experience)
        // Aturan Kriteria Portofolio:
        // - Belum diverifikasi / Menunggu verifikasi: Nilai = 25 (0.25)
        // - Disetujui / Terverifikasi: Nilai = 100 (1.00)
        // - Direvisi: Nilai = 0 (0.00)
        // - Tidak ada portofolio / kosong: Nilai = 0 (0.00)
        $portfolioItems = $candidate->portfolio_items ?? [];
        $experienceScore = 0.0;
        if (!empty($portfolioItems)) {
            $hasVerified = false;
            $hasPending = false;
            $allRevision = true;

            foreach ($portfolioItems as $item) {
                $status = strtolower(trim((string) ($item['verification_status'] ?? $item['status'] ?? '')));
                if (in_array($status, ['verified', 'terverifikasi', 'disetujui'])) {
                    $hasVerified = true;
                    $allRevision = false;
                    break;
                }
                if (in_array($status, ['pending', 'menunggu', 'belum diverifikasi'])) {
                    $hasPending = true;
                    $allRevision = false;
                }
                if (!in_array($status, ['revision', 'revisi', 'ditolak'])) {
                    $allRevision = false;
                }
            }

            if ($hasVerified) {
                $experienceScore = 1.0; // Nilai 100
            } elseif ($hasPending) {
                $experienceScore = 0.25; // Nilai 25
            } elseif ($allRevision) {
                $experienceScore = 0.0; // Nilai 0
            } else {
                $experienceScore = 0.25;
            }
        }

        // 5. C5: IPK (GPA)
        $gpaScore = min(1.0, max(0.0, ((float) ($candidate->gpa ?? 0.0)) / 4.0));

        return [
            'skill_match' => $skillScore,
            'study_program_match' => $programScore,
            'availability' => $availabilityScore,
            'experience' => $experienceScore,
            'gpa' => $gpaScore,
        ];
    }

    public static function rankCandidates(iterable $candidates, Project $project, array $customWeights = []): array
    {
        $candidateList = is_array($candidates) ? $candidates : iterator_to_array($candidates);
        if (empty($candidateList)) {
            return [];
        }

        $presetKey = self::normalizePresetName($project->preset_rekomendasi ?? 'Standar Berimbang');
        $presetWeights = self::getPresetWeights($presetKey);
        $weights = !empty($customWeights) ? array_merge($presetWeights, $customWeights) : $presetWeights;
        $criteria = self::getDefaultCriteria($weights);

        $rawMatrix = [];
        foreach ($candidateList as $candidate) {
            $rawMatrix[$candidate->id] = self::computeRawScores($candidate, $project);
        }

        // Find max & min per criterion
        $maxPerCriterion = [];
        $minPerCriterion = [];

        foreach ($criteria as $crit) {
            $maxVal = 0.0;
            $minVal = INF;

            foreach ($candidateList as $candidate) {
                $val = $rawMatrix[$candidate->id][$crit['key']] ?? 0.0;
                if ($val > $maxVal) $maxVal = $val;
                if ($val < $minVal) $minVal = $val;
            }

            $maxPerCriterion[$crit['key']] = $maxVal == 0 ? 1.0 : $maxVal;
            $minPerCriterion[$crit['key']] = $minVal == INF ? 0.0 : $minVal;
        }

        $results = [];

        foreach ($candidateList as $candidate) {
            $raw = $rawMatrix[$candidate->id];
            $normalized = [];
            $contributions = [];
            $totalScore = 0.0;

            foreach ($criteria as $crit) {
                $x = $raw[$crit['key']] ?? 0.0;
                $r = 0.0;
                if ($crit['type'] === 'benefit') {
                    $max = $maxPerCriterion[$crit['key']];
                    $r = $max > 0 ? $x / $max : 0.0;
                } else {
                    $min = $minPerCriterion[$crit['key']];
                    $r = $x > 0 ? $min / $x : 0.0;
                }

                $normalized[$crit['key']] = $r;
                $weighted = $r * $crit['weight'];
                $contributions[$crit['key']] = $weighted;
                $totalScore += $weighted;
            }

            $matchedSkills = array_values(array_filter($candidate->skills ?? [], function ($skill) use ($project) {
                $reqSkillsLower = array_map(fn($r) => strtolower(trim($r)), $project->required_skills ?? []);
                return in_array(strtolower(trim($skill)), $reqSkillsLower);
            }));

            $results[] = [
                'student' => $candidate,
                'score' => round($totalScore, 4),
                'matchPercentage' => min(100, (int) round($totalScore * 100)),
                'criterionContributions' => $contributions,
                'rawValues' => $raw,
                'normalizedValues' => $normalized,
                'matchedSkills' => $matchedSkills,
            ];
        }

        usort($results, fn($a, $b) => $b['score'] <=> $a['score']);

        return $results;
    }

    public static function computeRawProjectScores(Student $student, Project $project): array
    {
        // C1: Skill Match (Bobot 0.35, Benefit)
        // Mengukur kecocokan skill mahasiswa dengan skill yang dibutuhkan proyek
        $skillScore = 1.0;
        $reqSkills = $project->required_skills ?? [];
        $studentSkillsLower = array_map(fn($s) => strtolower(trim((string) $s)), $student->skills ?? []);
        $matchedSkills = [];

        if (!empty($reqSkills)) {
            foreach ($reqSkills as $req) {
                if (in_array(strtolower(trim((string) $req)), $studentSkillsLower, true)) {
                    $matchedSkills[] = $req;
                }
            }
            $skillScore = count($reqSkills) > 0 ? count($matchedSkills) / count($reqSkills) : 0.0;
        }

        // C2: IPK (GPA) Match (Bobot 0.25, Benefit)
        // Mengukur kecocokan IPK mahasiswa dengan preferensi/kriteria proyek
        $studentGpa = (float) ($student->gpa ?? 3.50);
        $minGpa = isset($project->min_gpa) && $project->min_gpa !== null ? (float) $project->min_gpa : null;
        if ($minGpa !== null && $minGpa > 0) {
            $gpaScore = $studentGpa >= $minGpa ? 1.0 : max(0.0, min(1.0, $studentGpa / $minGpa));
        } else {
            $gpaScore = min(1.0, max(0.0, $studentGpa / 4.0));
        }

        // C3: Study Program Match (Bobot 0.20, Benefit)
        // Mengukur kesesuaian prodi (TRPL, TRI, TRE, MI) dengan target proyek
        $programScore = 0.3;
        $studentProg = strtoupper(trim((string) ($student->prodi ?? '')));
        $targetProgs = array_map(fn($p) => strtoupper(trim((string) $p)), $project->target_programs ?? []);
        if (!empty($project->jurusan)) {
            foreach (explode(',', (string) $project->jurusan) as $j) {
                $trimmedJ = strtoupper(trim($j));
                if (!empty($trimmedJ)) {
                    $targetProgs[] = $trimmedJ;
                }
            }
        }
        if (!empty($project->prodi)) {
            foreach (explode(',', (string) $project->prodi) as $p) {
                $trimmedP = strtoupper(trim($p));
                if (!empty($trimmedP)) {
                    $targetProgs[] = $trimmedP;
                }
            }
        }
        $targetProgs = array_unique(array_filter($targetProgs));

        if (empty($targetProgs) || in_array($studentProg, $targetProgs, true)) {
            $programScore = 1.0;
        }

        // C4: Slot Anggota / Availability (Bobot 0.20, Benefit)
        // Mengukur ketersediaan kapasitas anggota proyek
        $memberSlots = (int) $project->member_slots;
        $filledSlots = (int) $project->filled_slots;
        $remainingSlots = max(0, $memberSlots - $filledSlots);

        if ($memberSlots <= 0 || $remainingSlots <= 0 || $filledSlots >= $memberSlots) {
            $slotScore = 0.0;
        } else {
            $slotScore = min(1.0, max(0.0, $remainingSlots / $memberSlots));
        }

        return [
            'c1_skill_match' => $skillScore,
            'c2_gpa' => $gpaScore,
            'c3_study_program_match' => $programScore,
            'c4_slot_availability' => $slotScore,
            // Aliases untuk kompatibilitas ke belakang
            'project_skill_match' => $skillScore,
            'gpa' => $gpaScore,
            'project_study_program_match' => $programScore,
            'project_slot_availability' => $slotScore,
        ];
    }

    public static function rankProjectsForStudent(Student $student, iterable $projects): array
    {
        $projectList = is_array($projects) ? $projects : iterator_to_array($projects);
        if (empty($projectList)) {
            return [];
        }

        // 1. FILTER WAJIB: Hanya proyek yang slot anggotanya masih tersedia yang boleh dinilai SAW
        $eligibleProjects = [];
        foreach ($projectList as $p) {
            $memberSlots = (int) $p->member_slots;
            $filledSlots = (int) $p->filled_slots;
            $remainingSlots = max(0, $memberSlots - $filledSlots);

            // Proyek penuh (remaining <= 0 atau filled >= member_slots) WAJIB dikeluarkan
            if ($memberSlots <= 0 || $remainingSlots <= 0 || $filledSlots >= $memberSlots) {
                continue;
            }
            $eligibleProjects[] = $p;
        }

        if (empty($eligibleProjects)) {
            return [];
        }

        // 2. Empat Kriteria SAW TeamMatch (Total Bobot Tepat 1.00 / 100%)
        $criteria = [
            ['key' => 'c1_skill_match', 'label' => 'Skill', 'weight' => 0.35, 'type' => 'benefit'],
            ['key' => 'c2_gpa', 'label' => 'IPK', 'weight' => 0.25, 'type' => 'benefit'],
            ['key' => 'c3_study_program_match', 'label' => 'Program Studi', 'weight' => 0.20, 'type' => 'benefit'],
            ['key' => 'c4_slot_availability', 'label' => 'Slot Anggota', 'weight' => 0.20, 'type' => 'benefit'],
        ];

        // 3. Matriks Keputusan Mentah (X)
        $rawMatrix = [];
        foreach ($eligibleProjects as $p) {
            $rawMatrix[$p->id] = self::computeRawProjectScores($student, $p);
        }

        // 4. Nilai Maksimum per Kriteria untuk Normalisasi Benefit
        $maxPerCriterion = [];
        foreach ($criteria as $crit) {
            $maxVal = 0.0;
            foreach ($eligibleProjects as $p) {
                $val = $rawMatrix[$p->id][$crit['key']] ?? 0.0;
                if ($val > $maxVal) {
                    $maxVal = $val;
                }
            }
            $maxPerCriterion[$crit['key']] = $maxVal > 0 ? $maxVal : 1.0;
        }

        $studentSkillsLower = array_map(fn($s) => strtolower(trim((string) $s)), $student->skills ?? []);
        $results = [];

        // 5. Normalisasi Matriks (R) dan Perhitungan Nilai Preferensi SAW (V_i = ∑ w_j * r_ij)
        foreach ($eligibleProjects as $p) {
            $raw = $rawMatrix[$p->id];
            $normalized = [];
            $contributions = [];
            $totalScore = 0.0;

            foreach ($criteria as $crit) {
                $x = $raw[$crit['key']] ?? 0.0;
                $max = $maxPerCriterion[$crit['key']];
                $r = $max > 0 ? $x / $max : 0.0;

                $normalized[$crit['key']] = $r;
                $weighted = $r * $crit['weight'];
                $contributions[$crit['key']] = $weighted;
                $totalScore += $weighted;
            }

            $matchedSkills = [];
            foreach ($p->required_skills ?? [] as $req) {
                if (in_array(strtolower(trim((string) $req)), $studentSkillsLower, true)) {
                    $matchedSkills[] = $req;
                }
            }

            $skillScore = $raw['c1_skill_match'] ?? 0.0;
            $gpaScore = $raw['c2_gpa'] ?? 0.0;
            $programScore = $raw['c3_study_program_match'] ?? 0.0;

            if ($skillScore >= 0.8 && $programScore >= 0.9) {
                $matchReason = 'Sangat Cocok: Keahlian dan program studi Anda selaras sempurna dengan proyek ini.';
            } elseif ($skillScore >= 0.6) {
                $matchReason = 'Cocok: Anda menguasai keahlian utama yang dibutuhkan tim proyek ini.';
            } elseif ($gpaScore >= 0.85) {
                $matchReason = 'Prestasi Akademik: IPK Anda sangat memenuhi kualifikasi proyek ini.';
            } elseif ($programScore >= 0.9) {
                $matchReason = 'Relevan: Proyek ditargetkan khusus untuk mahasiswa program studi Anda.';
            } else {
                $matchReason = 'Peluang Bagus: Lowongan proyek terbuka untuk memperluas portofolio Anda.';
            }

            $p->match_percentage = min(100, (int) round($totalScore * 100));
            $p->matched_skills = $matchedSkills;
            $p->match_reason = $matchReason;
            $p->saw_score = round($totalScore, 4);

            $results[] = [
                'project' => $p,
                'score' => round($totalScore, 4),
                'matchPercentage' => min(100, (int) round($totalScore * 100)),
                'criterionContributions' => $contributions,
                'rawValues' => $raw,
                'normalizedValues' => $normalized,
                'matchedSkills' => $matchedSkills,
                'matchReason' => $matchReason,
            ];
        }

        // 6. Urutkan dari skor akhir tertinggi ke terendah (deterministik dengan tie-breaker id proyek)
        usort($results, function ($a, $b) {
            $cmp = $b['score'] <=> $a['score'];
            if ($cmp !== 0) {
                return $cmp;
            }
            return $b['project']->id <=> $a['project']->id;
        });

        return $results;
    }
}
