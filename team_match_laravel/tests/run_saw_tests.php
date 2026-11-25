<?php

require __DIR__ . '/../vendor/autoload.php';
$app = require __DIR__ . '/../bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use App\Models\Project;
use App\Models\Student;
use App\Models\Profile;
use App\Models\User;
use App\Services\SawCalculationService;
use Illuminate\Support\Facades\DB;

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

echo "=== TEAMMATCH LARAVEL SAW RECOMMENDATION PRESETS TEST SUITE ===\n\n";

// 1. Test Presets Bobot & 100% Total
$it("1. Keempat preset resmi memiliki 5 kriteria dan total bobot tepat 1.00 (100%)", function () {
    $presets = SawCalculationService::PRESETS;
    expectEqual(count($presets), 4, "Harus ada 4 preset");

    // Standar Berimbang
    $standar = $presets['Standar Berimbang']['weights'];
    expectEqual($standar['skill_match'], 0.30);
    expectEqual($standar['study_program_match'], 0.25);
    expectEqual($standar['availability'], 0.15);
    expectEqual($standar['experience'], 0.25);
    expectEqual($standar['gpa'], 0.05);
    $totalStandar = array_sum($standar);
    expectTrue(abs($totalStandar - 1.0) < 0.0001, "Total Standar Berimbang harus 1.00");

    // Fokus Akademik
    $akademik = $presets['Fokus Akademik']['weights'];
    expectEqual($akademik['skill_match'], 0.20);
    expectEqual($akademik['study_program_match'], 0.35);
    expectEqual($akademik['availability'], 0.10);
    expectEqual($akademik['experience'], 0.15);
    expectEqual($akademik['gpa'], 0.20);
    $totalAkademik = array_sum($akademik);
    expectTrue(abs($totalAkademik - 1.0) < 0.0001, "Total Fokus Akademik harus 1.00");

    // Fokus Portofolio
    $porto = $presets['Fokus Portofolio']['weights'];
    expectEqual($porto['skill_match'], 0.20);
    expectEqual($porto['study_program_match'], 0.10);
    expectEqual($porto['availability'], 0.10);
    expectEqual($porto['experience'], 0.50);
    expectEqual($porto['gpa'], 0.10);
    $totalPorto = array_sum($porto);
    expectTrue(abs($totalPorto - 1.0) < 0.0001, "Total Fokus Portofolio harus 1.00");

    // Fokus Keahlian
    $keahlian = $presets['Fokus Keahlian']['weights'];
    expectEqual($keahlian['skill_match'], 0.50);
    expectEqual($keahlian['study_program_match'], 0.15);
    expectEqual($keahlian['availability'], 0.15);
    expectEqual($keahlian['experience'], 0.15);
    expectEqual($keahlian['gpa'], 0.05);
    $totalKeahlian = array_sum($keahlian);
    expectTrue(abs($totalKeahlian - 1.0) < 0.0001, "Total Fokus Keahlian harus 1.00");
});

// 2. Test Normalisasi Preset
$it("2. Normalisasi nama preset dan alias berjalan tepat", function () {
    expectEqual(SawCalculationService::normalizePresetName('standar'), 'Standar Berimbang');
    expectEqual(SawCalculationService::normalizePresetName('Standar Berimbang'), 'Standar Berimbang');
    expectEqual(SawCalculationService::normalizePresetName('akademik'), 'Fokus Akademik');
    expectEqual(SawCalculationService::normalizePresetName('Fokus Akademik'), 'Fokus Akademik');
    expectEqual(SawCalculationService::normalizePresetName('portofolio'), 'Fokus Portofolio');
    expectEqual(SawCalculationService::normalizePresetName('pengalaman'), 'Fokus Portofolio');
    expectEqual(SawCalculationService::normalizePresetName('Fokus Portofolio'), 'Fokus Portofolio');
    expectEqual(SawCalculationService::normalizePresetName('keahlian'), 'Fokus Keahlian');
    expectEqual(SawCalculationService::normalizePresetName('teknis'), 'Fokus Keahlian');
    expectEqual(SawCalculationService::normalizePresetName('Fokus Keahlian'), 'Fokus Keahlian');
    expectEqual(SawCalculationService::normalizePresetName('unknown'), 'Standar Berimbang');
});

// 3. Test Penilaian Portofolio (0, 25, 100)
$it("3. Aturan penilaian status portofolio (25 menunggu, 100 terverifikasi, 0 revisi/kosong)", function () {
    $project = new Project([
        'nama_proyek' => 'Uji Portofolio',
        'jurusan' => 'TRPL',
    ]);

    // A. Terverifikasi -> skor 1.0 (100)
    $candVerified = new Student(['jurusan' => 'TRPL', 'nim' => 'VERIF01']);
    $candVerified->setRelation('profile', new Profile([
        'portofolio' => json_encode([
            ['title' => 'Web App', 'verification_status' => 'terverifikasi']
        ]),
        'ipk' => 3.50,
        'ketersediaan' => 'Tersedia',
    ]));
    $rawVerified = SawCalculationService::computeRawScores($candVerified, $project);
    expectEqual($rawVerified['experience'], 1.0, "Portofolio terverifikasi harus bernilai 1.0 (100)");

    // B. Menunggu verifikasi / belum diverifikasi -> skor 0.25 (25)
    $candPending = new Student(['jurusan' => 'TRPL', 'nim' => 'PEND01']);
    $candPending->setRelation('profile', new Profile([
        'portofolio' => json_encode([
            ['title' => 'Desain UI', 'verification_status' => 'menunggu']
        ]),
        'ipk' => 3.50,
        'ketersediaan' => 'Tersedia',
    ]));
    $rawPending = SawCalculationService::computeRawScores($candPending, $project);
    expectEqual($rawPending['experience'], 0.25, "Portofolio menunggu verifikasi harus bernilai 0.25 (25)");

    // C. Direvisi -> skor 0.0 (0)
    $candRevision = new Student(['jurusan' => 'TRPL', 'nim' => 'REV01']);
    $candRevision->setRelation('profile', new Profile([
        'portofolio' => json_encode([
            ['title' => 'Sistem IoT', 'verification_status' => 'revisi']
        ]),
        'ipk' => 3.50,
        'ketersediaan' => 'Tersedia',
    ]));
    $rawRevision = SawCalculationService::computeRawScores($candRevision, $project);
    expectEqual($rawRevision['experience'], 0.0, "Portofolio direvisi harus bernilai 0.0 (0)");

    // D. Kosong / tidak ada portofolio -> skor 0.0 (0)
    $candEmpty = new Student(['jurusan' => 'TRPL', 'nim' => 'EMP01']);
    $candEmpty->setRelation('profile', new Profile([
        'portofolio' => null,
        'ipk' => 3.50,
        'ketersediaan' => 'Tersedia',
    ]));
    $rawEmpty = SawCalculationService::computeRawScores($candEmpty, $project);
    expectEqual($rawEmpty['experience'], 0.0, "Tidak ada portofolio harus bernilai 0.0 (0)");
});

// 4. Test Integrasi SAW dengan Preset Proyek
$it("4. Perhitungan SAW menggunakan bobot sesuai preset proyek", function () {
    $projectPorto = new Project([
        'nama_proyek' => 'Proyek Spesialis Portofolio',
        'preset_rekomendasi' => 'Fokus Portofolio',
        'jurusan' => 'TRPL',
    ]);

    $studentVerified = new Student(['id' => 101, 'jurusan' => 'TRPL', 'nim' => 'S101']);
    $studentVerified->setRelation('profile', new Profile([
        'portofolio' => json_encode([['title' => 'A', 'verification_status' => 'terverifikasi']]),
        'keahlian' => 'Flutter',
        'ipk' => 3.00,
        'ketersediaan' => 'Tersedia',
    ]));

    $studentPending = new Student(['id' => 102, 'jurusan' => 'TRPL', 'nim' => 'S102']);
    $studentPending->setRelation('profile', new Profile([
        'portofolio' => json_encode([['title' => 'B', 'verification_status' => 'menunggu']]),
        'keahlian' => 'Flutter',
        'ipk' => 3.00,
        'ketersediaan' => 'Tersedia',
    ]));

    $ranks = SawCalculationService::rankCandidates([$studentVerified, $studentPending], $projectPorto);
    expectEqual(count($ranks), 2);
    expectEqual($ranks[0]['student']->id, 101, "Mahasiswa portofolio terverifikasi harus berada di peringkat 1 pada Fokus Portofolio");
    expectTrue($ranks[0]['score'] > $ranks[1]['score']);
});

// 5. Test Penyimpanan & Pemuatan Kembali Preset di Database
$it("5. Penyimpanan dan pemuatan kembali preset pada database PostgreSQL", function () {
    $testOwner = User::first();
    $ownerId = $testOwner ? $testOwner->id : 1;

    $projId = DB::table('proyek')->insertGetId([
        'pembuat_id' => $ownerId,
        'nama_proyek' => 'Proyek Test SAW Preset DB',
        'deskripsi' => 'Deskripsi proyek pengujian',
        'preset_rekomendasi' => 'Fokus Akademik',
        'jurusan' => 'TRPL',
        'status' => 'aktif',
    ], 'id');

    // Muat kembali menggunakan Model Project
    $loadedProject = Project::find($projId);
    expectTrue($loadedProject !== null, "Proyek harus berhasil dimuat");
    expectEqual($loadedProject->preset_rekomendasi, 'Fokus Akademik');

    // Update ke Fokus Keahlian
    $loadedProject->update(['preset_rekomendasi' => 'Fokus Keahlian']);
    $reloadedProject = Project::find($projId);
    expectEqual($reloadedProject->preset_rekomendasi, 'Fokus Keahlian');

    // Hapus proyek pengujian agar database tetap bersih
    DB::table('proyek')->where('id', $projId)->delete();
});

// 6. Test Kompatibilitas Proyek Lama
$it("6. Proyek lama tanpa preset dimuat secara aman dengan default Standar Berimbang", function () {
    $oldProject = new Project([
        'nama_proyek' => 'Proyek Lama',
        'preset_rekomendasi' => null,
    ]);

    $normalized = SawCalculationService::normalizePresetName($oldProject->preset_rekomendasi);
    expectEqual($normalized, 'Standar Berimbang');
    $weights = SawCalculationService::getPresetWeights($oldProject->preset_rekomendasi);
    expectEqual($weights['skill_match'], 0.30);
    expectEqual($weights['experience'], 0.25);
});

// 7. Test Pembuatan Proyek untuk Seluruh 4 Preset Resmi
$it("7. Uji pembuatan proyek dengan 4 preset resmi di database", function () {
    $testOwner = User::first();
    $ownerId = $testOwner ? $testOwner->id : 1;
    $presetsToTest = ['Standar Berimbang', 'Fokus Akademik', 'Fokus Portofolio', 'Fokus Keahlian'];

    foreach ($presetsToTest as $presetName) {
        $pId = DB::table('proyek')->insertGetId([
            'pembuat_id' => $ownerId,
            'nama_proyek' => "Proyek Preset {$presetName}",
            'deskripsi' => "Deskripsi proyek {$presetName}",
            'preset_rekomendasi' => $presetName,
            'jurusan' => 'TRPL',
            'status' => 'aktif',
        ], 'id');

        $loaded = Project::find($pId);
        expectTrue($loaded !== null);
        expectEqual($loaded->preset_rekomendasi, $presetName);

        // Pastikan bobot yang ditarik oleh SAW untuk proyek ini cocok dengan presetnya
        $weights = SawCalculationService::getPresetWeights($loaded->preset_rekomendasi);
        $expectedWeights = SawCalculationService::PRESETS[$presetName]['weights'];
        expectEqual($weights, $expectedWeights);

        DB::table('proyek')->where('id', $pId)->delete();
    }
});

// 8. Test API getCandidateRecommendations dengan filter anggota, pengundang, dan preset
$it("8. API getCandidateRecommendations mengecualikan pemilik, anggota, dan undangan aktif", function () {
    $owner = User::first();
    $ownerId = $owner ? $owner->id : 1;

    $projId = DB::table('proyek')->insertGetId([
        'pembuat_id' => $ownerId,
        'nama_proyek' => "Proyek Test Rekomendasi API",
        'deskripsi' => "Deskripsi proyek",
        'preset_rekomendasi' => 'Fokus Keahlian',
        'jurusan' => 'TRPL',
        'status' => 'aktif',
    ], 'id');

    // Buat mahasiswa kandidat dummy A (kandidat sah)
    $randSuffix = substr(uniqid(), -5);
    $userAId = DB::table('users')->insertGetId([
        'nama' => 'Kandidat Sah',
        'email' => 'kandidatsah_' . time() . '_' . $randSuffix . '@test.com',
        'password' => 'secret',
    ], 'id');
    DB::table('mahasiswa')->insert(['id' => $userAId, 'nim' => 'K' . $randSuffix, 'jurusan' => 'TRPL', 'angkatan' => 2022]);
    DB::table('profil')->insert([
        'user_id' => $userAId,
        'keahlian' => 'Flutter',
        'pengalaman' => json_encode(['ipk' => 3.75, 'ketersediaan' => 'Tersedia']),
    ]);

    // Buat mahasiswa kandidat B (sudah menjadi anggota)
    $randSuffixB = substr(uniqid() . 'b', -5);
    $userBId = DB::table('users')->insertGetId([
        'nama' => 'Anggota Sudah Ada',
        'email' => 'anggotasudah_' . time() . '_' . $randSuffixB . '@test.com',
        'password' => 'secret',
    ], 'id');
    DB::table('mahasiswa')->insert(['id' => $userBId, 'nim' => 'A' . $randSuffixB, 'jurusan' => 'TRPL', 'angkatan' => 2022]);
    DB::table('profil')->insert([
        'user_id' => $userBId,
        'keahlian' => 'Flutter',
        'pengalaman' => json_encode(['ipk' => 3.75]),
    ]);
    DB::table('pengajuan')->insert([
        'proyek_id' => $projId,
        'user_id' => $userBId,
        'jenis_pengajuan' => 'Anggota Tim',
        'status' => 'diterima',
        'tanggal' => now(),
    ]);

    // Buat mahasiswa kandidat C (sudah memiliki undangan aktif)
    $randSuffixC = substr(uniqid() . 'c', -5);
    $userCId = DB::table('users')->insertGetId([
        'nama' => 'Undangan Aktif',
        'email' => 'undanganaktif_' . time() . '_' . $randSuffixC . '@test.com',
        'password' => 'secret',
    ], 'id');
    DB::table('mahasiswa')->insert(['id' => $userCId, 'nim' => 'U' . $randSuffixC, 'jurusan' => 'TRPL', 'angkatan' => 2022]);
    DB::table('profil')->insert([
        'user_id' => $userCId,
        'keahlian' => 'Flutter',
        'pengalaman' => json_encode(['ipk' => 3.75]),
    ]);
    DB::table('pengajuan')->insert([
        'proyek_id' => $projId,
        'user_id' => $userCId,
        'jenis_pengajuan' => 'undangan',
        'status' => 'menunggu',
        'tanggal' => now(),
    ]);

    $controller = new \App\Http\Controllers\CollaborationController();
    $request = \Illuminate\Http\Request::create("/api/recommendations/candidates/{$projId}", 'GET');
    $response = $controller->getCandidateRecommendations($request, $projId);
    $data = $response->getData();

    expectTrue($data->success);
    expectEqual($data->preset_used, 'Fokus Keahlian');

    $returnedCandidateIds = array_map(fn($item) => (int) $item->candidate_id, $data->data);

    // Pemilik ($ownerId) tidak boleh ada
    expectTrue(!in_array($ownerId, $returnedCandidateIds), "Pemilik proyek tidak boleh direkomendasikan");
    // Anggota ($userBId) tidak boleh ada
    expectTrue(!in_array($userBId, $returnedCandidateIds), "Mahasiswa yang sudah menjadi anggota tidak boleh direkomendasikan");
    // Undangan aktif ($userCId) tidak boleh ada
    expectTrue(!in_array($userCId, $returnedCandidateIds), "Mahasiswa yang sudah memiliki undangan aktif tidak boleh direkomendasikan");
    // Kandidat sah ($userAId) harus ada
    expectTrue(in_array($userAId, $returnedCandidateIds), "Kandidat sah harus ada di rekomendasi");

    // Cleanup
    DB::table('pengajuan')->where('proyek_id', $projId)->delete();
    DB::table('proyek')->where('id', $projId)->delete();
    DB::table('profil')->whereIn('user_id', [$userAId, $userBId, $userCId])->delete();
    DB::table('mahasiswa')->whereIn('id', [$userAId, $userBId, $userCId])->delete();
    DB::table('users')->whereIn('id', [$userAId, $userBId, $userCId])->delete();
});

echo "\n=== RINGKASAN HASIL TEST ===\n";
echo "Total Berhasil : {$passed}\n";
echo "Total Gagal    : {$failed}\n";

if ($failed > 0) {
    exit(1);
}
echo "SEMUA TEST BERHASIL LULUS 100%!\n";
