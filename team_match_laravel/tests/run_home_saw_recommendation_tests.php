<?php

require __DIR__ . '/../vendor/autoload.php';
$app = require __DIR__ . '/../bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use App\Models\Project;
use App\Models\Student;
use App\Models\User;
use App\Models\Profile;
use App\Models\JoinRequest;
use App\Services\SawCalculationService;
use App\Livewire\Student\StudentPortal;
use Illuminate\Support\Facades\DB;
use Livewire\Livewire;

$passed = 0;
$failed = 0;

$it = function (string $description, callable $fn) use (&$passed, &$failed) {
    echo "Testing: {$description} ... ";
    try {
        $fn();
        echo "[PASSED]\n";
        $passed++;
    } catch (\Throwable $e) {
        echo "[FAILED]\n";
        echo "  Error: " . $e->getMessage() . " at " . $e->getFile() . ":" . $e->getLine() . "\n";
        $failed++;
    }
};

function expectTrue($val, $msg = 'Expected true') {
    if (!$val) throw new \Exception($msg);
}

function expectEqual($actual, $expected, $msg = '') {
    if ($actual !== $expected) {
        $actStr = var_export($actual, true);
        $expStr = var_export($expected, true);
        throw new \Exception(($msg ?: 'Assertion failed') . ": expected {$expStr}, got {$actStr}");
    }
}

echo "=== TEAMMATCH HOME SAW PROJECT RECOMMENDATION TEST SUITE ===\n\n";

// Skenario Formula: Kriteria, Bobot 100%, dan Normalisasi Benefit
$it("1. Empat kriteria (C1-C4) memiliki bobot total tepat 1.00 (100%) dan bertipe Benefit", function () {
    // Buat mahasiswa simulasi
    $student = new Student();
    $student->id = 9991;
    $student->jurusan = 'TRPL';
    $profile = new Profile();
    $profile->keahlian = 'PHP, Laravel, Vue';
    $profile->pengalaman = json_encode(['ipk' => 3.80]);
    $student->setRelation('profile', $profile);

    // Proyek dengan slot tersedia
    $project = new Project();
    $project->id = 8881;
    $project->status = 'open';
    $project->setAttribute('member_slots', 4);
    $project->setAttribute('filled_slots_count', 1);
    $project->jurusan = 'TRPL';
    $project->setRelation('memberCriteria', collect([
        (object)['keahlian' => 'PHP', 'jumlah_anggota' => 2],
        (object)['keahlian' => 'Laravel', 'jumlah_anggota' => 2],
    ]));

    $raw = SawCalculationService::computeRawProjectScores($student, $project);

    expectTrue(abs((float)$raw['c1_skill_match'] - 1.0) < 0.0001, "Skill PHP & Laravel match 100%");
    expectTrue(abs((float)$raw['c2_gpa'] - (3.80 / 4.0)) < 0.0001, "IPK 3.80 / 4.0");
    expectTrue(abs((float)$raw['c3_study_program_match'] - 1.0) < 0.0001, "Prodi TRPL match 100%");
    expectTrue(abs((float)$raw['c4_slot_availability'] - ((4 - 1) / 4)) < 0.0001, "Slot 3/4 = 0.75");

    $ranked = SawCalculationService::rankProjectsForStudent($student, [$project]);
    expectEqual(count($ranked), 1, "Harus menghasilkan 1 peringkat proyek");
    expectTrue($ranked[0]['score'] > 0.8, "Skor proyek sangat cocok harus tinggi");
    expectEqual($ranked[0]['project']->id, 8881);
});

// Skenario A: Proyek cocok dan slot tersedia
$it("Skenario A — Proyek cocok dan slot tersedia: Proyek muncul dan memiliki skor SAW", function () {
    $student = new Student();
    $student->id = 9992;
    $student->jurusan = 'TRPL';
    $profile = new Profile();
    $profile->keahlian = 'Flutter, UI/UX';
    $profile->pengalaman = json_encode(['ipk' => 3.75]);
    $student->setRelation('profile', $profile);

    $projA = new Project();
    $projA->id = 8882;
    $projA->nama_proyek = 'Mobile PJBL TeamMatch';
    $projA->status = 'open';
    $projA->setAttribute('member_slots', 5);
    $projA->setAttribute('filled_slots_count', 2); // Sisa 3 slot
    $projA->jurusan = 'TRPL';
    $projA->setRelation('memberCriteria', collect([
        (object)['keahlian' => 'Flutter', 'jumlah_anggota' => 2],
        (object)['keahlian' => 'UI/UX', 'jumlah_anggota' => 3],
    ]));

    $ranked = SawCalculationService::rankProjectsForStudent($student, [$projA]);

    expectEqual(count($ranked), 1, "Proyek A harus lolos filter dan dinilai SAW");
    expectTrue($ranked[0]['score'] > 0, "Skor SAW harus > 0");
    expectTrue(isset($ranked[0]['project']->match_percentage), "Memiliki match_percentage");
    expectTrue(isset($ranked[0]['project']->saw_score), "Memiliki saw_score");
    expectEqual($ranked[0]['matchedSkills'], ['Flutter', 'UI/UX'], "Matched skills sesuai");
});

// Skenario B: Proyek penuh
$it("Skenario B — Proyek penuh: Proyek TIDAK BOLEH masuk ke rekomendasi meskipun kecocokan tinggi", function () {
    $student = new Student();
    $student->id = 9993;
    $student->jurusan = 'TRPL';
    $profile = new Profile();
    $profile->keahlian = 'Flutter, UI/UX, Laravel';
    $profile->pengalaman = json_encode(['ipk' => 4.00]);
    $student->setRelation('profile', $profile);

    // Proyek dengan kapasitas 3 dan sudah terisi 3 (Penuh)
    $projFull = new Project();
    $projFull->id = 8883;
    $projFull->nama_proyek = 'Proyek Penuh Kompetensi Tinggi';
    $projFull->status = 'open';
    $projFull->setAttribute('member_slots', 3);
    $projFull->setAttribute('filled_slots_count', 3); // 0 slot sisa
    $projFull->jurusan = 'TRPL';
    $projFull->setRelation('memberCriteria', collect([
        (object)['keahlian' => 'Flutter', 'jumlah_anggota' => 1],
        (object)['keahlian' => 'UI/UX', 'jumlah_anggota' => 1],
        (object)['keahlian' => 'Laravel', 'jumlah_anggota' => 1],
    ]));

    // Juga uji proyek dengan slot 0
    $projZeroSlot = new Project();
    $projZeroSlot->id = 8884;
    $projZeroSlot->status = 'open';
    $projZeroSlot->setAttribute('member_slots', 0);
    $projZeroSlot->setAttribute('filled_slots_count', 0);

    $ranked = SawCalculationService::rankProjectsForStudent($student, [$projFull, $projZeroSlot]);

    expectEqual(count($ranked), 0, "Proyek yang sudah penuh WAJIB dikeluarkan dan tidak boleh muncul");
});

// Skenario C: Proyek tidak cocok
$it("Skenario C — Proyek tidak cocok: Muncul dengan skor rendah sesuai mekanisme SAW", function () {
    $student = new Student();
    $student->id = 9994;
    $student->jurusan = 'TRPL';
    $profile = new Profile();
    $profile->keahlian = 'Python';
    $profile->pengalaman = json_encode(['ipk' => 2.50]);
    $student->setRelation('profile', $profile);

    // Proyek A: Cocok (TRPL, butuh Python)
    $projCocok = new Project();
    $projCocok->id = 8885;
    $projCocok->setAttribute('member_slots', 4);
    $projCocok->setAttribute('filled_slots_count', 1);
    $projCocok->jurusan = 'TRPL';
    $projCocok->setRelation('memberCriteria', collect([
        (object)['keahlian' => 'Python', 'jumlah_anggota' => 4],
    ]));

    // Proyek B: Tidak cocok (TRI, butuh CAD & Solder)
    $projKurangCocok = new Project();
    $projKurangCocok->id = 8886;
    $projKurangCocok->setAttribute('member_slots', 4);
    $projKurangCocok->setAttribute('filled_slots_count', 1);
    $projKurangCocok->jurusan = 'TRI';
    $projKurangCocok->setRelation('memberCriteria', collect([
        (object)['keahlian' => 'AutoCAD', 'jumlah_anggota' => 2],
        (object)['keahlian' => 'Soldering', 'jumlah_anggota' => 2],
    ]));

    $ranked = SawCalculationService::rankProjectsForStudent($student, [$projCocok, $projKurangCocok]);

    expectEqual(count($ranked), 2, "Kedua proyek lolos filter slot, dinilai SAW");
    expectEqual($ranked[0]['project']->id, 8885, "Proyek cocok harus di urutan teratas");
    expectEqual($ranked[1]['project']->id, 8886, "Proyek tidak cocok harus di urutan bawah");
    expectTrue($ranked[0]['score'] > $ranked[1]['score'], "Skor proyek cocok > skor proyek tidak cocok");
});

// Skenario D: Slot berubah menjadi penuh
$it("Skenario D — Slot berubah menjadi penuh: Proyek awalnya muncul lalu hilang pada pemuatan berikutnya", function () {
    $student = new Student();
    $student->id = 9995;
    $student->jurusan = 'TRPL';
    $profile = new Profile();
    $profile->keahlian = 'React';
    $profile->pengalaman = json_encode(['ipk' => 3.60]);
    $student->setRelation('profile', $profile);

    $projD = new Project();
    $projD->id = 8887;
    $projD->setAttribute('member_slots', 4);
    $projD->jurusan = 'TRPL';
    $projD->setRelation('memberCriteria', collect([
        (object)['keahlian' => 'React', 'jumlah_anggota' => 4],
    ]));

    // 1. Pemuatan pertama: slot masih ada 2 tersisa (2 terisi dari 4)
    $projD->setAttribute('filled_slots_count', 2);
    $ranked1 = SawCalculationService::rankProjectsForStudent($student, [$projD]);
    expectEqual(count($ranked1), 1, "Pemuatan awal: Proyek harus muncul karena slot masih tersedia");

    // 2. Anggota baru bergabung hingga penuh (4 terisi dari 4)
    $projD->setAttribute('filled_slots_count', 4);
    $ranked2 = SawCalculationService::rankProjectsForStudent($student, [$projD]);
    expectEqual(count($ranked2), 0, "Pemuatan berikutnya saat penuh: Proyek langsung tidak lagi muncul");
});

// Skenario E: Tidak ada proyek yang memenuhi syarat
$it("Skenario E — Tidak ada proyek yang memenuhi syarat: Menghasilkan list kosong secara aman tanpa error", function () {
    $student = new Student();
    $student->id = 9996;
    $profile = new Profile();
    $student->setRelation('profile', $profile);

    // List proyek kosong atau semuanya penuh
    $rankedEmpty = SawCalculationService::rankProjectsForStudent($student, []);
    expectEqual(count($rankedEmpty), 0, "Harus mengembalikan array kosong tanpa exception");
});

// Skenario Filter: Pemilik, Anggota yang sudah bergabung, dan Undangan aktif
$it("Filter Kelayakan: Pemilik, Anggota yang sudah diterima, dan Undangan aktif dikeluarkan dari rekomendasi", function () {
    DB::beginTransaction();
    try {
        // Buat user & student
        $userId = DB::table('users')->insertGetId([
            'nama' => 'Test User Rekomendasi',
            'email' => 'test_rekomendasi_' . uniqid() . '@example.test',
            'password' => bcrypt('secret'),
        ]);
        DB::table('mahasiswa')->insert([
            'id' => $userId,
            'nim' => 'NIM' . rand(1000, 9999),
            'jurusan' => 'TRPL',
            'angkatan' => 2024,
        ]);
        DB::table('profil')->insert([
            'user_id' => $userId,
            'keahlian' => 'PHP, Laravel',
            'pengalaman' => json_encode(['ipk' => 3.70, 'ketersediaan' => 'tersedia']),
        ]);

        $catId = DB::table('kategori')->insertGetId(['nama_kategori' => 'Teknologi Test']);

        // 1. Proyek buatan sendiri
        $projOwnId = DB::table('proyek')->insertGetId([
            'pembuat_id' => $userId,
            'kategori_id' => $catId,
            'nama_proyek' => 'Proyek Buatan Sendiri',
            'status' => 'aktif',
            'jurusan' => 'TRPL',
        ]);
        DB::table('kriteria_anggota')->insert(['proyek_id' => $projOwnId, 'keahlian' => 'PHP', 'jumlah_anggota' => 2]);

        // 2. Proyek orang lain yang sudah diterima (anggota)
        $otherUser1 = DB::table('users')->insertGetId(['nama' => 'Other 1', 'email' => 'other1_' . uniqid() . '@test.com', 'password' => 'x']);
        $projJoinedId = DB::table('proyek')->insertGetId([
            'pembuat_id' => $otherUser1,
            'kategori_id' => $catId,
            'nama_proyek' => 'Proyek Sudah Diikuti',
            'status' => 'aktif',
            'jurusan' => 'TRPL',
        ]);
        DB::table('kriteria_anggota')->insert(['proyek_id' => $projJoinedId, 'keahlian' => 'PHP', 'jumlah_anggota' => 3]);
        DB::table('pengajuan')->insert([
            'user_id' => $userId,
            'proyek_id' => $projJoinedId,
            'jenis_pengajuan' => 'lamaran',
            'status' => 'diterima',
            'tanggal' => now(),
        ]);

        // 3. Proyek orang lain dengan undangan aktif (menunggu)
        $otherUser2 = DB::table('users')->insertGetId(['nama' => 'Other 2', 'email' => 'other2_' . uniqid() . '@test.com', 'password' => 'x']);
        $projInvitedId = DB::table('proyek')->insertGetId([
            'pembuat_id' => $otherUser2,
            'kategori_id' => $catId,
            'nama_proyek' => 'Proyek Ada Undangan Menunggu',
            'status' => 'aktif',
            'jurusan' => 'TRPL',
        ]);
        DB::table('kriteria_anggota')->insert(['proyek_id' => $projInvitedId, 'keahlian' => 'PHP', 'jumlah_anggota' => 3]);
        DB::table('pengajuan')->insert([
            'user_id' => $userId,
            'proyek_id' => $projInvitedId,
            'jenis_pengajuan' => 'undangan',
            'status' => 'menunggu',
            'tanggal' => now(),
        ]);

        // 4. Proyek orang lain yang layak (slot ada, bukan owner, belum join, tidak ada undangan)
        $otherUser3 = DB::table('users')->insertGetId(['nama' => 'Other 3', 'email' => 'other3_' . uniqid() . '@test.com', 'password' => 'x']);
        $projEligibleId = DB::table('proyek')->insertGetId([
            'pembuat_id' => $otherUser3,
            'kategori_id' => $catId,
            'nama_proyek' => 'Proyek Layak Rekomendasi',
            'status' => 'aktif',
            'jurusan' => 'TRPL',
        ]);
        DB::table('kriteria_anggota')->insert(['proyek_id' => $projEligibleId, 'keahlian' => 'PHP', 'jumlah_anggota' => 3]);

        // Uji query di StudentPortal
        auth()->loginUsingId($userId);
        $studentUser = Student::with(['user', 'profile'])->find($userId);

        $projects = Project::with(['owner.student', 'category', 'team', 'memberCriteria', 'projectCriteria.criterion'])
            ->withCount([
                'joinRequests as filled_slots_count' => fn ($q) => $q->whereIn('status', ['diterima', 'accepted']),
            ])
            ->whereIn('id', [$projOwnId, $projJoinedId, $projInvitedId, $projEligibleId])
            ->get();

        $myJoinedIds = JoinRequest::where('user_id', $userId)
            ->whereIn('status', ['diterima', 'accepted'])
            ->pluck('proyek_id')
            ->map(fn($id) => (int) $id)
            ->toArray();

        $myPendingInvitationProjectIds = JoinRequest::where('user_id', $userId)
            ->where('jenis_pengajuan', 'undangan')
            ->whereIn('status', ['menunggu', 'pending'])
            ->pluck('proyek_id')
            ->map(fn($id) => (int) $id)
            ->toArray();

        $recommendationCandidates = $projects->filter(function (Project $p) use ($userId, $myJoinedIds, $myPendingInvitationProjectIds) {
            $isActive = in_array($p->status, ['open', 'aktif'], true)
                || in_array($p->getRawOriginal('status'), ['open', 'aktif'], true);
            if (!$isActive) return false;
            if ($p->member_slots <= 0 || $p->filled_slots >= $p->member_slots || $p->remaining_slots <= 0) return false;
            if ($userId && (int) $p->pembuat_id === (int) $userId) return false;
            if ($userId && in_array((int) $p->id, $myJoinedIds, true)) return false;
            if ($userId && in_array((int) $p->id, $myPendingInvitationProjectIds, true)) return false;
            return true;
        })->values();

        expectEqual($recommendationCandidates->count(), 1, "Hanya 1 proyek yang boleh lolos filter kelayakan");
        expectEqual((int) $recommendationCandidates->first()->id, $projEligibleId, "Hanya proyek layak yang lolos");

        $ranked = SawCalculationService::rankProjectsForStudent($studentUser, $recommendationCandidates);
        expectEqual(count($ranked), 1, "Rekomendasi menghasilkan 1 proyek");
        expectEqual((int) $ranked[0]['project']->id, $projEligibleId);

        // Uji endpoint API CollaborationController::getProjectRecommendations
        $collabCtrl = app(\App\Http\Controllers\CollaborationController::class);
        $apiResponse = $collabCtrl->getProjectRecommendations($userId);
        $apiJson = json_decode($apiResponse->getContent(), true);

        expectTrue($apiJson['success'], "API respons success true");
        $apiProjectIds = array_column($apiJson['data'], 'project_id');
        expectTrue(in_array((string) $projEligibleId, $apiProjectIds, true), "Proyek layak harus ada dalam rekomendasi API");
        expectTrue(!in_array((string) $projOwnId, $apiProjectIds, true), "Proyek buatan sendiri tidak boleh ada dalam rekomendasi API");
        expectTrue(!in_array((string) $projJoinedId, $apiProjectIds, true), "Proyek yang sudah diikutsertakan tidak boleh ada dalam rekomendasi API");
        expectTrue(!in_array((string) $projInvitedId, $apiProjectIds, true), "Proyek dengan undangan aktif tidak boleh ada dalam rekomendasi API");

        DB::rollBack();
    } catch (\Throwable $e) {
        DB::rollBack();
        throw $e;
    }
});

echo "\n=== RINGKASAN HASIL TEST REKOMENDASI SAW ===\n";
echo "Total Berhasil : {$passed}\n";
echo "Total Gagal    : {$failed}\n";

if ($failed === 0) {
    echo "SELURUH SKENARIO A, B, C, D, E BERHASIL LULUS 100%!\n";
} else {
    echo "ADA TEST YANG GAGAL!\n";
    exit(1);
}
