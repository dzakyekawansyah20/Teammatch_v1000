<?php

require_once __DIR__ . '/../vendor/autoload.php';

$app = require_once __DIR__ . '/../bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

use App\Models\JoinRequest;
use App\Models\Project;
use App\Models\Student;
use App\Models\Profile;
use App\Models\User;
use App\Services\SawCalculationService;
use App\Http\Controllers\StudentInviteController;
use App\Http\Controllers\CollaborationController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Blade;

echo "=== TEAMMATCH STUDENT AVAILABILITY IN RECOMMENDATIONS TEST SUITE ===\n\n";

$passCount = 0;
$failCount = 0;

function assertTest(string $description, bool $condition, string $details = ''): void {
    global $passCount, $failCount;
    echo "Testing: $description ... ";
    if ($condition) {
        echo "[PASSED]\n";
        $passCount++;
    } else {
        echo "[FAILED] $details\n";
        $failCount++;
    }
}

DB::beginTransaction();

try {
    // 0. Siapkan user pembuat proyek
    $cat = DB::table('kategori')->first();
    $catId = $cat ? $cat->id : DB::table('kategori')->insertGetId(['nama_kategori' => 'Web Development']);

    $ownerId = DB::table('users')->insertGetId([
        'nama' => 'Owner SAW Project',
        'email' => 'owner_' . uniqid() . '@test.com',
        'password' => bcrypt('password123'),
    ]);
    $owner = User::find($ownerId);

    $projId = DB::table('proyek')->insertGetId([
        'pembuat_id' => $ownerId,
        'kategori_id' => $catId,
        'nama_proyek' => 'Test Proyek Ketersediaan Rekomendasi',
        'deskripsi' => 'Pengujian integrasi ketersediaan mahasiswa',
        'status' => 'aktif',
        'jurusan' => 'TRPL',
        'preset_rekomendasi' => 'Standar Berimbang',
    ]);
    DB::table('kriteria_anggota')->insert([
        'proyek_id' => $projId,
        'keahlian' => 'PHP',
        'jumlah_anggota' => 5,
    ]);

    $project = Project::with(['memberCriteria'])->find($projId);

    // Buat 3 mahasiswa untuk 3 status ketersediaan:
    // A. Tersedia
    $userTersediaId = DB::table('users')->insertGetId([
        'nama' => 'Mahasiswa Tersedia',
        'email' => 'tersedia_' . uniqid() . '@test.com',
        'password' => bcrypt('secret'),
    ]);
    DB::table('mahasiswa')->insert([
        'id' => $userTersediaId,
        'nim' => 'NIM_TERSEDIA_' . uniqid(),
        'jurusan' => 'TRPL',
        'angkatan' => 2023,
    ]);
    DB::table('profil')->insert([
        'user_id' => $userTersediaId,
        'pengalaman' => json_encode(['ketersediaan' => 'tersedia', 'ipk' => 3.8]),
    ]);
    $userTersedia = User::find($userTersediaId);
    $studentTersedia = Student::with('profile')->find($userTersediaId);

    // B. Terbatas
    $userTerbatasId = DB::table('users')->insertGetId([
        'nama' => 'Mahasiswa Terbatas',
        'email' => 'terbatas_' . uniqid() . '@test.com',
        'password' => bcrypt('secret'),
    ]);
    DB::table('mahasiswa')->insert([
        'id' => $userTerbatasId,
        'nim' => 'NIM_TERBATAS_' . uniqid(),
        'jurusan' => 'TRPL',
        'angkatan' => 2023,
    ]);
    DB::table('profil')->insert([
        'user_id' => $userTerbatasId,
        'pengalaman' => json_encode(['ketersediaan' => 'terbatas', 'ipk' => 3.6]),
    ]);
    $userTerbatas = User::find($userTerbatasId);
    $studentTerbatas = Student::with('profile')->find($userTerbatasId);

    // C. Sibuk
    $userSibukId = DB::table('users')->insertGetId([
        'nama' => 'Mahasiswa Sibuk',
        'email' => 'sibuk_' . uniqid() . '@test.com',
        'password' => bcrypt('secret'),
    ]);
    DB::table('mahasiswa')->insert([
        'id' => $userSibukId,
        'nim' => 'NIM_SIBUK_' . uniqid(),
        'jurusan' => 'TRPL',
        'angkatan' => 2023,
    ]);
    DB::table('profil')->insert([
        'user_id' => $userSibukId,
        'pengalaman' => json_encode(['ketersediaan' => 'sibuk', 'ipk' => 3.9]),
    ]);
    $userSibuk = User::find($userSibukId);
    $studentSibuk = Student::with('profile')->find($userSibukId);

    // Bersihkan JoinRequest lama untuk mahasiswa uji coba ini pada proyek ini
    JoinRequest::where('proyek_id', $project->id)
        ->whereIn('user_id', [$userTersedia->id, $userTerbatas->id, $userSibuk->id])
        ->delete();

    // -------------------------------------------------------------
    // SKENARIO 1: Mahasiswa berstatus Tersedia
    // -------------------------------------------------------------
    $renderedTersedia = Blade::render(
        <<<'BLADE'
        @php
            $availLower = strtolower($stu->availability ?? 'tersedia');
            $availBadgeClass = match($availLower) {
                'terbatas' => 'badge-warning',
                'sibuk' => 'badge-danger',
                default => 'badge-success',
            };
            $availBadgeStyle = match($availLower) {
                'terbatas' => 'background-color: #FEF3C7; color: #D97706; border: 1px solid #FCD34D;',
                'sibuk' => 'background-color: #FEE2E2; color: #DC2626; border: 1px solid #FCA5A5;',
                default => 'background-color: #DCFCE7; color: #16A34A; border: 1px solid #86EFAC;',
            };
            $availText = match($availLower) {
                'terbatas' => 'Terbatas',
                'sibuk' => 'Sibuk',
                default => 'Tersedia',
            };
        @endphp
        <span class="badge {{ $availBadgeClass }}" style="{{ $availBadgeStyle }}">
            <span>{{ $availText }}</span>
        </span>
        @if($availLower === 'sibuk')
            <button disabled>Tidak Menerima Ajakan</button>
        @else
            <button>Undang ke Tim</button>
        @endif
        BLADE,
        ['stu' => $studentTersedia]
    );

    assertTest(
        '1. Mahasiswa Tersedia: Indikator hijau (badge-success) & tombol Undang ke Tim aktif',
        str_contains($renderedTersedia, 'badge-success') &&
        str_contains($renderedTersedia, 'Tersedia') &&
        str_contains($renderedTersedia, '#DCFCE7') &&
        str_contains($renderedTersedia, '<button>Undang ke Tim</button>') &&
        !str_contains($renderedTersedia, 'disabled'),
        "Rendered: $renderedTersedia"
    );

    // -------------------------------------------------------------
    // SKENARIO 2: Mahasiswa berstatus Terbatas
    // -------------------------------------------------------------
    $renderedTerbatas = Blade::render(
        <<<'BLADE'
        @php
            $availLower = strtolower($stu->availability ?? 'tersedia');
            $availBadgeClass = match($availLower) {
                'terbatas' => 'badge-warning',
                'sibuk' => 'badge-danger',
                default => 'badge-success',
            };
            $availBadgeStyle = match($availLower) {
                'terbatas' => 'background-color: #FEF3C7; color: #D97706; border: 1px solid #FCD34D;',
                'sibuk' => 'background-color: #FEE2E2; color: #DC2626; border: 1px solid #FCA5A5;',
                default => 'background-color: #DCFCE7; color: #16A34A; border: 1px solid #86EFAC;',
            };
            $availText = match($availLower) {
                'terbatas' => 'Terbatas',
                'sibuk' => 'Sibuk',
                default => 'Tersedia',
            };
        @endphp
        <span class="badge {{ $availBadgeClass }}" style="{{ $availBadgeStyle }}">
            <span>{{ $availText }}</span>
        </span>
        @if($availLower === 'sibuk')
            <button disabled>Tidak Menerima Ajakan</button>
        @else
            <button>Undang ke Tim</button>
        @endif
        BLADE,
        ['stu' => $studentTerbatas]
    );

    assertTest(
        '2. Mahasiswa Terbatas: Indikator kuning (badge-warning) & tombol Undang ke Tim aktif',
        str_contains($renderedTerbatas, 'badge-warning') &&
        str_contains($renderedTerbatas, 'Terbatas') &&
        str_contains($renderedTerbatas, '#FEF3C7') &&
        str_contains($renderedTerbatas, '<button>Undang ke Tim</button>') &&
        !str_contains($renderedTerbatas, 'disabled'),
        "Rendered: $renderedTerbatas"
    );

    // -------------------------------------------------------------
    // SKENARIO 3: Mahasiswa berstatus Sibuk
    // -------------------------------------------------------------
    $renderedSibuk = Blade::render(
        <<<'BLADE'
        @php
            $availLower = strtolower($stu->availability ?? 'tersedia');
            $availBadgeClass = match($availLower) {
                'terbatas' => 'badge-warning',
                'sibuk' => 'badge-danger',
                default => 'badge-success',
            };
            $availBadgeStyle = match($availLower) {
                'terbatas' => 'background-color: #FEF3C7; color: #D97706; border: 1px solid #FCD34D;',
                'sibuk' => 'background-color: #FEE2E2; color: #DC2626; border: 1px solid #FCA5A5;',
                default => 'background-color: #DCFCE7; color: #16A34A; border: 1px solid #86EFAC;',
            };
            $availText = match($availLower) {
                'terbatas' => 'Terbatas',
                'sibuk' => 'Sibuk',
                default => 'Tersedia',
            };
        @endphp
        <span class="badge {{ $availBadgeClass }}" style="{{ $availBadgeStyle }}">
            <span>{{ $availText }}</span>
        </span>
        @if($availLower === 'sibuk')
            <button disabled>Tidak Menerima Ajakan</button>
        @else
            <button>Undang ke Tim</button>
        @endif
        BLADE,
        ['stu' => $studentSibuk]
    );

    assertTest(
        '3. Mahasiswa Sibuk: Indikator merah (badge-danger) & tombol Tidak Menerima Ajakan disabled',
        str_contains($renderedSibuk, 'badge-danger') &&
        str_contains($renderedSibuk, 'Sibuk') &&
        str_contains($renderedSibuk, '#FEE2E2') &&
        str_contains($renderedSibuk, '<button disabled>Tidak Menerima Ajakan</button>'),
        "Rendered: $renderedSibuk"
    );

    // -------------------------------------------------------------
    // SKENARIO 4: Request undangan manual ke mahasiswa Sibuk ditolak oleh backend (HTTP 422)
    // -------------------------------------------------------------
    auth()->login($owner);

    // A. Uji via StudentInviteController (Web AJAX)
    $inviteController = new StudentInviteController();
    $reqSibuk = Request::create('/student/invitations', 'POST', [
        'target_student_id' => $userSibuk->id,
        'project_id' => $project->id,
        'role_offered' => 'Backend Developer',
        'message' => 'Ayo bergabung!',
    ]);
    $resSibuk = $inviteController->store($reqSibuk);

    // B. Uji via CollaborationController (API)
    $collabController = new CollaborationController();
    $reqSibukApi = Request::create('/api/invitations', 'POST', [
        'invited_student_id' => $userSibuk->id,
        'project_id' => $project->id,
        'role_offered' => 'Backend Developer',
        'message' => 'Ayo gabung!',
    ]);
    $resSibukApi = $collabController->createInvitation($reqSibukApi);

    // Pastikan tidak ada record yang tercipta
    $inviteCountSibuk = JoinRequest::where('proyek_id', $project->id)
        ->where('user_id', $userSibuk->id)
        ->count();

    assertTest(
        '4. Request undangan manual ke mahasiswa berstatus Sibuk ditolak oleh backend (HTTP 422)',
        $resSibuk->getStatusCode() === 422 &&
        $resSibukApi->getStatusCode() === 422 &&
        str_contains($resSibuk->getContent(), 'sibuk') &&
        str_contains($resSibukApi->getContent(), 'sibuk') &&
        $inviteCountSibuk === 0,
        "Status: {$resSibuk->getStatusCode()}, Body: {$resSibuk->getContent()}"
    );

    // -------------------------------------------------------------
    // SKENARIO 5: Mahasiswa berstatus Tersedia tetap bisa menerima undangan
    // -------------------------------------------------------------
    $reqTersedia = Request::create('/student/invitations', 'POST', [
        'target_student_id' => $userTersedia->id,
        'project_id' => $project->id,
        'role_offered' => 'Frontend Developer',
        'message' => 'Mari berkolaborasi!',
    ]);
    $resTersedia = $inviteController->store($reqTersedia);

    $inviteCountTersedia = JoinRequest::where('proyek_id', $project->id)
        ->where('user_id', $userTersedia->id)
        ->where('status', 'menunggu')
        ->count();

    assertTest(
        '5. Mahasiswa berstatus Tersedia berhasil menerima undangan (HTTP 201)',
        $resTersedia->getStatusCode() === 201 && $inviteCountTersedia === 1,
        "Status: {$resTersedia->getStatusCode()}, Body: {$resTersedia->getContent()}"
    );

    // -------------------------------------------------------------
    // SKENARIO 6: Mahasiswa berstatus Terbatas tetap bisa menerima undangan
    // -------------------------------------------------------------
    $reqTerbatas = Request::create('/student/invitations', 'POST', [
        'target_student_id' => $userTerbatas->id,
        'project_id' => $project->id,
        'role_offered' => 'UI/UX Designer',
        'message' => 'Mari berkolaborasi!',
    ]);
    $resTerbatas = $inviteController->store($reqTerbatas);

    $inviteCountTerbatas = JoinRequest::where('proyek_id', $project->id)
        ->where('user_id', $userTerbatas->id)
        ->where('status', 'menunggu')
        ->count();

    assertTest(
        '6. Mahasiswa berstatus Terbatas berhasil menerima undangan (HTTP 201)',
        $resTerbatas->getStatusCode() === 201 && $inviteCountTerbatas === 1,
        "Status: {$resTerbatas->getStatusCode()}, Body: {$resTerbatas->getContent()}"
    );

    // -------------------------------------------------------------
    // SKENARIO 7: Tidak ada perubahan pada perhitungan dan ranking SAW
    // -------------------------------------------------------------
    // Hapus join requests terlebih dahulu agar ketiga kandidat masuk ke ranking SAW
    JoinRequest::where('proyek_id', $project->id)
        ->whereIn('user_id', [$userTersedia->id, $userTerbatas->id, $userSibuk->id])
        ->delete();

    $candidates = collect([$studentTersedia, $studentTerbatas, $studentSibuk]);
    $weights = SawCalculationService::getPresetWeights('Standar Berimbang');
    $ranked = SawCalculationService::rankCandidates($candidates, $project, $weights);

    // C3: Ketersediaan Waktu (Tersedia=1.0, Terbatas=0.6, Sibuk=0.2)
    $tersediaRow = collect($ranked)->firstWhere('student.id', $studentTersedia->id);
    $terbatasRow = collect($ranked)->firstWhere('student.id', $studentTerbatas->id);
    $sibukRow = collect($ranked)->firstWhere('student.id', $studentSibuk->id);

    $c3Tersedia = $tersediaRow['rawValues']['availability'] ?? null;
    $c3Terbatas = $terbatasRow['rawValues']['availability'] ?? null;
    $c3Sibuk = $sibukRow['rawValues']['availability'] ?? null;

    assertTest(
        '7. Perhitungan SAW tidak berubah: Raw value C3 tetap konsisten (Tersedia=1.0, Terbatas=0.6, Sibuk=0.2)',
        $c3Tersedia === 1.0 && $c3Terbatas === 0.6 && $c3Sibuk === 0.2 && count($ranked) === 3,
        "C3 Values: Tersedia=$c3Tersedia, Terbatas=$c3Terbatas, Sibuk=$c3Sibuk"
    );

    // -------------------------------------------------------------
    // SKENARIO 8: Fitur undangan untuk mahasiswa lain tetap berjalan normal
    // -------------------------------------------------------------
    $otherUserId = DB::table('users')->insertGetId([
        'nama' => 'Other Student',
        'email' => 'other_' . uniqid() . '@test.com',
        'password' => bcrypt('secret'),
    ]);
    DB::table('mahasiswa')->insert([
        'id' => $otherUserId,
        'nim' => 'NIM_OTHER_' . uniqid(),
        'jurusan' => 'TRPL',
        'angkatan' => 2023,
    ]);
    DB::table('profil')->insert([
        'user_id' => $otherUserId,
        'pengalaman' => json_encode(['ketersediaan' => 'tersedia']),
    ]);
    $otherUser = User::find($otherUserId);
    JoinRequest::where('proyek_id', $project->id)->where('user_id', $otherUser->id)->delete();

    $reqOther = Request::create('/api/invitations', 'POST', [
        'invited_student_id' => $otherUser->id,
        'project_id' => $project->id,
        'role_offered' => 'Mobile Developer',
        'message' => 'Halo! Mari bergabung!',
    ]);
    $resOther = $collabController->createInvitation($reqOther);

    $otherInviteCount = JoinRequest::where('proyek_id', $project->id)
        ->where('user_id', $otherUser->id)
        ->where('status', 'menunggu')
        ->count();

    assertTest(
        '8. Fitur undangan untuk mahasiswa lain tetap berjalan normal (HTTP 201)',
        $resOther->getStatusCode() === 201 && $otherInviteCount === 1,
        "Status: {$resOther->getStatusCode()}, Body: {$resOther->getContent()}"
    );

} catch (\Throwable $e) {
    echo "ERROR EXCEPTION: " . $e->getMessage() . "\n";
    echo $e->getTraceAsString() . "\n";
    $failCount++;
} finally {
    // Rollback agar database kembali bersih seperti sedia kala
    DB::rollBack();
}

echo "\n=== RINGKASAN HASIL TEST KETERSEDIAAN REKOMENDASI ===\n";
echo "Total Berhasil : $passCount\n";
echo "Total Gagal    : $failCount\n";

if ($failCount === 0) {
    echo "SELURUH SKENARIO 1 SAMPAI 8 BERHASIL LULUS 100%!\n";
    exit(0);
} else {
    echo "ADA PENGUJIAN YANG GAGAL!\n";
    exit(1);
}
