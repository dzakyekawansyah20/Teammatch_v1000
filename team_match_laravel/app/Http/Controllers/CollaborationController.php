<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use App\Models\Project;
use App\Models\Student;
use App\Models\JoinRequest;
use App\Models\ProjectMember;
use App\Services\SawCalculationService;
use App\Services\NotificationService;
use Carbon\Carbon;

class CollaborationController extends Controller
{
    // =========================================================================
    // HELPER FORMATTERS
    // =========================================================================

    private function formatJoinRequest($req): array
    {
        $statusStr = match ($req->status ?? '') {
            'menunggu', 'pending' => 'pending',
            'diterima', 'accepted' => 'accepted',
            'ditolak', 'rejected' => 'rejected',
            'dibatalkan', 'cancelled' => 'cancelled',
            default => 'pending',
        };

        $roleApplied = ($req->jenis_pengajuan && $req->jenis_pengajuan !== 'lamaran' && $req->jenis_pengajuan !== 'undangan')
            ? $req->jenis_pengajuan
            : 'Anggota Tim';

        $deskripsi = (string) ($req->deskripsi ?? '');
        $responseNote = null;
        if (str_contains($deskripsi, 'Catatan: ')) {
            $parts = explode('Catatan: ', $deskripsi, 2);
            $responseNote = trim($parts[1]);
        }

        $createdAt = $req->tanggal
            ? Carbon::parse($req->tanggal, 'Asia/Jakarta')->toIso8601String()
            : now()->toIso8601String();

        $student = $req->student;
        $project = $req->project;

        return [
            'id' => (string) $req->id,
            'project_id' => (string) $req->proyek_id,
            'student_id' => (string) $req->user_id,
            'role_applied' => $roleApplied,
            'message' => $deskripsi,
            'status' => $statusStr,
            'response_note' => $responseNote,
            'created_at' => $createdAt,
            'applicant' => $student ? [
                'id' => (string) $student->id,
                'name' => $student->name,
                'email' => $student->email,
                'nim' => $student->nim,
                'prodi' => $student->prodi,
                'cohort' => $student->cohort,
                'avatar' => $student->avatar,
                'gpa' => (float) $student->gpa,
                'skills' => $student->skills ?? [],
                'interests' => $student->interests ?? [],
                'bio' => $student->bio,
                'availability' => $student->availability,
            ] : null,
            'project' => $project ? [
                'id' => (string) $project->id,
                'title' => $project->title,
                'description' => $project->description,
                'category' => $project->category,
                'owner_id' => (string) $project->owner_id,
                'owner_name' => $project->owner_name,
                'required_skills' => $project->required_skills ?? [],
                'member_slots' => (int) $project->member_slots,
                'filled_slots' => (int) $project->filled_slots,
                'status' => $project->status,
            ] : null,
        ];
    }

    private function formatInvitation($inv): array
    {
        $statusStr = match ($inv->status ?? '') {
            'menunggu', 'pending' => 'pending',
            'diterima', 'accepted' => 'accepted',
            'ditolak', 'declined', 'rejected' => 'declined',
            default => 'pending',
        };

        $deskripsi = (string) ($inv->deskripsi ?? '');
        $roleOffered = 'Anggota Tim';
        $message = $deskripsi;
        $declineReason = null;

        if (str_contains($deskripsi, 'Alasan penolakan: ')) {
            $parts = explode('Alasan penolakan: ', $deskripsi, 2);
            $deskripsi = trim($parts[0]);
            $declineReason = trim($parts[1]);
        }

        if (str_contains($deskripsi, ': ')) {
            $parts = explode(': ', $deskripsi, 2);
            $roleOffered = trim($parts[0]);
            $message = trim($parts[1]);
        }

        $createdAt = $inv->tanggal
            ? Carbon::parse($inv->tanggal, 'Asia/Jakarta')->toIso8601String()
            : now()->toIso8601String();

        $project = $inv->project;
        $invitedStudent = $inv->student;
        $inviterUser = $project?->owner;

        return [
            'id' => (string) $inv->id,
            'project_id' => (string) $inv->proyek_id,
            'project_title' => (string) ($project?->title ?? 'Proyek Tanpa Judul'),
            'inviter_student_id' => (string) ($project?->pembuat_id ?? ''),
            'inviter_name' => (string) ($project?->owner_name ?? $inviterUser?->nama ?? 'Ketua Proyek'),
            'invited_student_id' => (string) $inv->user_id,
            'invited_student_name' => (string) ($invitedStudent?->name ?? 'Mahasiswa'),
            'role_offered' => $roleOffered,
            'message' => $message,
            'status' => $statusStr,
            'decline_reason' => $declineReason,
            'created_at' => $createdAt,
            'project' => $project ? [
                'id' => (string) $project->id,
                'title' => $project->title,
                'description' => $project->description,
                'category' => $project->category,
                'owner_id' => (string) $project->owner_id,
                'owner_name' => $project->owner_name,
                'required_skills' => $project->required_skills ?? [],
                'member_slots' => (int) $project->member_slots,
                'filled_slots' => (int) $project->filled_slots,
                'status' => $project->status,
            ] : null,
        ];
    }

    // =========================================================================
    // 1. PERMINTAAN BERGABUNG (JOIN REQUESTS)
    // =========================================================================

    public function getIncomingJoinRequests($userId)
    {
        $userId = (int) preg_replace('/\D/', '', (string) $userId);
        if (!$userId) {
            return response()->json(['success' => true, 'data' => []]);
        }

        $projectIds = Project::where('pembuat_id', $userId)->pluck('id');

        $requests = JoinRequest::with(['project', 'student.user', 'student.profile'])
            ->whereIn('proyek_id', $projectIds)
            ->where('jenis_pengajuan', '!=', 'undangan')
            ->orderByDesc('tanggal')
            ->get();

        $formatted = $requests->map(fn($r) => $this->formatJoinRequest($r));

        return response()->json([
            'success' => true,
            'data' => $formatted,
        ]);
    }

    public function getJoinRequestsByProject($projectId)
    {
        $projectId = (int) preg_replace('/\D/', '', (string) $projectId);
        if (!$projectId) {
            return response()->json(['success' => true, 'data' => []]);
        }

        $requests = JoinRequest::with(['project', 'student.user', 'student.profile'])
            ->where('proyek_id', $projectId)
            ->where('jenis_pengajuan', '!=', 'undangan')
            ->orderByDesc('tanggal')
            ->get();

        $formatted = $requests->map(fn($r) => $this->formatJoinRequest($r));

        return response()->json([
            'success' => true,
            'data' => $formatted,
        ]);
    }

    public function getOutgoingJoinRequests($userId)
    {
        $userId = (int) preg_replace('/\D/', '', (string) $userId);
        if (!$userId) {
            return response()->json(['success' => true, 'data' => []]);
        }

        $requests = JoinRequest::with(['project', 'student.user', 'student.profile'])
            ->where('user_id', $userId)
            ->where('jenis_pengajuan', '!=', 'undangan')
            ->orderByDesc('tanggal')
            ->get();

        $formatted = $requests->map(fn($r) => $this->formatJoinRequest($r));

        return response()->json([
            'success' => true,
            'data' => $formatted,
        ]);
    }

    public function createJoinRequest(Request $request)
    {
        $request->validate([
            'project_id' => 'required',
            'student_id' => 'required',
            'message' => 'nullable|string',
            'role_applied' => 'nullable|string',
        ]);

        $projectId = (int) preg_replace('/\D/', '', (string) $request->input('project_id'));
        $studentId = (int) preg_replace('/\D/', '', (string) $request->input('student_id'));

        if (!$projectId || !$studentId) {
            return response()->json(['success' => false, 'message' => 'project_id dan student_id tidak valid'], 422);
        }

        $project = Project::find($projectId);
        if (!$project) {
            return response()->json(['success' => false, 'message' => 'Proyek tidak ditemukan'], 404);
        }

        if ((int) $project->pembuat_id === $studentId) {
            return response()->json(['success' => false, 'message' => 'Pemilik proyek tidak dapat melamar ke proyek sendiri'], 422);
        }

        if ($project->remaining_slots <= 0) {
            return response()->json([
                'success' => false,
                'message' => 'Kuota anggota tim untuk proyek ini sudah penuh.',
            ], 422);
        }

        // Cek duplikasi lamaran aktif
        $existing = JoinRequest::where('proyek_id', $projectId)
            ->where('user_id', $studentId)
            ->where('jenis_pengajuan', '!=', 'undangan')
            ->whereIn('status', ['menunggu', 'diterima'])
            ->first();

        if ($existing) {
            return response()->json([
                'success' => false,
                'message' => 'Anda sudah memiliki permintaan aktif atau sudah bergabung pada proyek ini.',
            ], 422);
        }

        $roleApplied = $request->input('role_applied') ?: 'Anggota Tim';
        $message = $request->input('message') ?: '';

        $joinReq = JoinRequest::create([
            'proyek_id' => $projectId,
            'user_id' => $studentId,
            'jenis_pengajuan' => $roleApplied,
            'deskripsi' => $message,
            'tanggal' => now(),
            'status' => 'menunggu',
        ]);

        $joinReq->load(['project', 'student.user', 'student.profile']);

        // Kirim notifikasi sistem
        try {
            NotificationService::notifyJoinRequestReceived($joinReq);
            NotificationService::notifyJoinRequestSent($joinReq);
        } catch (\Throwable $e) {
            \Illuminate\Support\Facades\Log::warning('Gagal kirim notifikasi join request: ' . $e->getMessage());
        }

        return response()->json([
            'success' => true,
            'message' => 'Permintaan bergabung berhasil diajukan',
            'data' => $this->formatJoinRequest($joinReq),
        ], 201);
    }

    public function acceptJoinRequest($id)
    {
        $id = (int) preg_replace('/\D/', '', (string) $id);
        $req = JoinRequest::with(['project', 'student.user', 'student.profile'])->find($id);

        if (!$req) {
            return response()->json(['success' => false, 'message' => 'Permintaan bergabung tidak ditemukan'], 404);
        }

        if ($req->project && $req->project->remaining_slots <= 0) {
            return response()->json([
                'success' => false,
                'message' => 'Kuota anggota tim untuk proyek ini sudah penuh.',
            ], 422);
        }

        $req->status = 'diterima';
        $req->save();

        // Sinkronisasi jumlah anggota tim
        $acceptedCount = JoinRequest::where('proyek_id', $req->proyek_id)
            ->where('status', 'diterima')
            ->count();

        $team = ProjectMember::firstOrCreate(
            ['proyek_id' => $req->proyek_id],
            ['nama_tim' => $req->project?->title ?? 'Tim Proyek', 'deskripsi' => 'Tim proyek', 'jumlah_anggota' => 0, 'status' => 'aktif']
        );
        $team->jumlah_anggota = $acceptedCount;
        $team->save();

        try {
            NotificationService::notifyJoinRequestStatusUpdated($req, 'diterima');
        } catch (\Throwable $e) {
            \Illuminate\Support\Facades\Log::warning('Gagal kirim notifikasi accept join: ' . $e->getMessage());
        }

        return response()->json([
            'success' => true,
            'message' => 'Permintaan bergabung berhasil diterima',
            'data' => $this->formatJoinRequest($req),
        ]);
    }

    public function rejectJoinRequest(Request $request, $id)
    {
        $id = (int) preg_replace('/\D/', '', (string) $id);
        $req = JoinRequest::with(['project', 'student.user', 'student.profile'])->find($id);

        if (!$req) {
            return response()->json(['success' => false, 'message' => 'Permintaan bergabung tidak ditemukan'], 404);
        }

        $note = $request->input('response_note') ?? 'Mohon maaf, kuota untuk posisi ini sudah terpenuhi.';
        $req->status = 'ditolak';
        $req->deskripsi = trim(($req->deskripsi ? $req->deskripsi . "\n\n" : '') . 'Catatan: ' . $note);
        $req->save();

        try {
            NotificationService::notifyJoinRequestStatusUpdated($req, 'ditolak', $note);
        } catch (\Throwable $e) {
            \Illuminate\Support\Facades\Log::warning('Gagal kirim notifikasi reject join: ' . $e->getMessage());
        }

        return response()->json([
            'success' => true,
            'message' => 'Permintaan bergabung berhasil ditolak',
            'data' => $this->formatJoinRequest($req),
        ]);
    }

    public function cancelJoinRequest($id)
    {
        $id = (int) preg_replace('/\D/', '', (string) $id);
        $req = JoinRequest::find($id);

        if (!$req) {
            return response()->json(['success' => false, 'message' => 'Permintaan tidak ditemukan'], 404);
        }

        $req->delete();

        return response()->json([
            'success' => true,
            'message' => 'Permintaan bergabung berhasil dibatalkan',
        ]);
    }

    // =========================================================================
    // 2. UNDANGAN BERGABUNG (INVITATIONS)
    // =========================================================================

    public function getIncomingInvitations($userId)
    {
        $userId = (int) preg_replace('/\D/', '', (string) $userId);
        if (!$userId) {
            return response()->json(['success' => true, 'data' => []]);
        }

        $invitations = JoinRequest::with(['project.owner', 'student.user', 'student.profile'])
            ->where('user_id', $userId)
            ->where('jenis_pengajuan', 'undangan')
            ->orderByDesc('tanggal')
            ->get();

        $formatted = $invitations->map(fn($inv) => $this->formatInvitation($inv));

        return response()->json([
            'success' => true,
            'data' => $formatted,
        ]);
    }

    public function getOutgoingInvitations($userId)
    {
        $userId = (int) preg_replace('/\D/', '', (string) $userId);
        if (!$userId) {
            return response()->json(['success' => true, 'data' => []]);
        }

        $projectIds = Project::where('pembuat_id', $userId)->pluck('id');

        $invitations = JoinRequest::with(['project.owner', 'student.user', 'student.profile'])
            ->whereIn('proyek_id', $projectIds)
            ->where('jenis_pengajuan', 'undangan')
            ->orderByDesc('tanggal')
            ->get();

        $formatted = $invitations->map(fn($inv) => $this->formatInvitation($inv));

        return response()->json([
            'success' => true,
            'data' => $formatted,
        ]);
    }

    public function createInvitation(Request $request)
    {
        $request->validate([
            'project_id' => 'required',
            'invited_student_id' => 'required',
            'role_offered' => 'nullable|string',
            'message' => 'nullable|string',
        ]);

        $projectId = (int) preg_replace('/\D/', '', (string) $request->input('project_id'));
        $invitedStudentId = (int) preg_replace('/\D/', '', (string) $request->input('invited_student_id'));

        if (!$projectId || !$invitedStudentId) {
            return response()->json(['success' => false, 'message' => 'Data input tidak valid'], 422);
        }

        $project = Project::find($projectId);
        if (!$project) {
            return response()->json(['success' => false, 'message' => 'Proyek tidak ditemukan'], 404);
        }

        if ((int) $project->pembuat_id === $invitedStudentId) {
            return response()->json(['success' => false, 'message' => 'Tidak dapat mengundang pemilik proyek sendiri'], 422);
        }

        $invitedStudent = Student::with('profile')->find($invitedStudentId);
        if (!$invitedStudent) {
            return response()->json(['success' => false, 'message' => 'Mahasiswa target tidak ditemukan'], 404);
        }

        if (strtolower($invitedStudent->availability) === 'sibuk') {
            return response()->json([
                'success' => false,
                'message' => 'Gagal mengirim undangan. Mahasiswa sedang berstatus sibuk dan tidak menerima ajakan bergabung saat ini.',
            ], 422);
        }

        if ($project->remaining_slots <= 0) {
            return response()->json([
                'success' => false,
                'message' => 'Kuota anggota tim untuk proyek ini sudah penuh.',
            ], 422);
        }

        // Cek duplikasi undangan atau keanggotaan aktif
        $existing = JoinRequest::where('proyek_id', $projectId)
            ->where('user_id', $invitedStudentId)
            ->whereIn('status', ['menunggu', 'diterima'])
            ->first();

        if ($existing) {
            $msg = $existing->status === 'diterima'
                ? 'Mahasiswa ini sudah menjadi anggota tim proyek.'
                : 'Sudah ada undangan atau permohonan aktif yang menunggu respon.';
            return response()->json(['success' => false, 'message' => $msg], 422);
        }

        $roleOffered = $request->input('role_offered') ?: 'Anggota Tim';
        $msgText = $request->input('message') ?: '';
        $desc = trim($roleOffered . ': ' . $msgText);

        $inv = JoinRequest::create([
            'proyek_id' => $projectId,
            'user_id' => $invitedStudentId,
            'jenis_pengajuan' => 'undangan',
            'deskripsi' => $desc,
            'tanggal' => now(),
            'status' => 'menunggu',
        ]);

        $inv->load(['project.owner', 'student.user', 'student.profile']);

        try {
            NotificationService::notifyInvitationReceived($inv);
            NotificationService::notifyInvitationSent($inv);
        } catch (\Throwable $e) {
            \Illuminate\Support\Facades\Log::warning('Gagal kirim notifikasi invite: ' . $e->getMessage());
        }

        return response()->json([
            'success' => true,
            'message' => 'Undangan berhasil dikirimkan',
            'data' => $this->formatInvitation($inv),
        ], 201);
    }

    public function acceptInvitation($id)
    {
        $id = (int) preg_replace('/\D/', '', (string) $id);
        $inv = JoinRequest::with(['project.owner', 'student.user', 'student.profile'])
            ->where('jenis_pengajuan', 'undangan')
            ->find($id);

        if (!$inv) {
            return response()->json(['success' => false, 'message' => 'Undangan tidak ditemukan'], 404);
        }

        if (in_array($inv->status, ['diterima', 'accepted'])) {
            return response()->json([
                'success' => true,
                'message' => 'Undangan sudah diterima sebelumnya.',
                'data' => $this->formatInvitation($inv),
            ]);
        }

        if ($inv->project && $inv->project->remaining_slots <= 0) {
            return response()->json([
                'success' => false,
                'message' => 'Kuota anggota tim untuk proyek ini sudah penuh.',
            ], 422);
        }

        DB::transaction(function () use ($inv) {
            $inv->status = 'diterima';
            $inv->save();

            // Update jumlah anggota tim
            $acceptedCount = JoinRequest::where('proyek_id', $inv->proyek_id)
                ->whereIn('status', ['diterima', 'accepted'])
                ->count();

            $team = ProjectMember::firstOrCreate(
                ['proyek_id' => $inv->proyek_id],
                ['nama_tim' => $inv->project?->title ?? 'Tim Proyek', 'deskripsi' => 'Tim proyek', 'jumlah_anggota' => 0, 'status' => 'aktif']
            );
            $team->jumlah_anggota = $acceptedCount;
            $team->save();
        });

        $inv->refresh();

        try {
            NotificationService::notifyInvitationStatusUpdated($inv, 'diterima');
        } catch (\Throwable $e) {
            \Illuminate\Support\Facades\Log::warning('Gagal kirim notifikasi accept invite: ' . $e->getMessage());
        }

        return response()->json([
            'success' => true,
            'message' => 'Undangan berhasil diterima. Anda telah bergabung ke tim proyek.',
            'data' => $this->formatInvitation($inv),
        ]);
    }

    public function rejectInvitation(Request $request, $id)
    {
        $id = (int) preg_replace('/\D/', '', (string) $id);
        $inv = JoinRequest::with(['project.owner', 'student.user', 'student.profile'])
            ->where('jenis_pengajuan', 'undangan')
            ->find($id);

        if (!$inv) {
            return response()->json(['success' => false, 'message' => 'Undangan tidak ditemukan'], 404);
        }

        $reason = $request->input('decline_reason') ?? 'Mohon maaf, saat ini sedang fokus pada kegiatan lain.';
        $inv->status = 'ditolak';
        $inv->deskripsi = trim(($inv->deskripsi ? $inv->deskripsi . "\n\n" : '') . 'Alasan penolakan: ' . $reason);
        $inv->save();

        try {
            NotificationService::notifyInvitationStatusUpdated($inv, 'ditolak', $reason);
        } catch (\Throwable $e) {
            \Illuminate\Support\Facades\Log::warning('Gagal kirim notifikasi reject invite: ' . $e->getMessage());
        }

        return response()->json([
            'success' => true,
            'message' => 'Undangan telah ditolak',
            'data' => $this->formatInvitation($inv),
        ]);
    }

    public function cancelInvitation($id)
    {
        $id = (int) preg_replace('/\D/', '', (string) $id);
        $inv = JoinRequest::where('jenis_pengajuan', 'undangan')->find($id);

        if (!$inv) {
            return response()->json(['success' => false, 'message' => 'Undangan tidak ditemukan'], 404);
        }

        $inv->delete();

        return response()->json([
            'success' => true,
            'message' => 'Undangan berhasil ditarik/dibatalkan',
        ]);
    }

    // =========================================================================
    // 3. REKOMENDASI SAW (PROJECTS & CANDIDATES)
    // =========================================================================

    public function getProjectRecommendations($studentId)
    {
        $studentId = (int) preg_replace('/\D/', '', (string) $studentId);
        $student = Student::with(['user', 'profile'])->find($studentId);

        if (!$student) {
            return response()->json(['success' => false, 'message' => 'Mahasiswa tidak ditemukan'], 404);
        }

        // 1. Ambil proyek dengan eager loading dan hitung slot terisi aktual
        $projects = Project::with(['owner.student', 'category', 'team', 'memberCriteria', 'projectCriteria.criterion'])
            ->withCount([
                'joinRequests as filled_slots_count' => fn ($q) => $q->whereIn('status', ['diterima', 'accepted']),
            ])
            ->get();

        // 2. ID proyek di mana mahasiswa sudah menjadi anggota
        $joinedProjectIds = JoinRequest::where('user_id', $studentId)
            ->whereIn('status', ['diterima', 'accepted'])
            ->pluck('proyek_id')
            ->map(fn($id) => (int) $id)
            ->toArray();

        // 3. ID proyek di mana mahasiswa memiliki undangan aktif yang belum direspon
        $pendingInvitedProjectIds = JoinRequest::where('user_id', $studentId)
            ->where('jenis_pengajuan', 'undangan')
            ->whereIn('status', ['menunggu', 'pending'])
            ->pluck('proyek_id')
            ->map(fn($id) => (int) $id)
            ->toArray();

        // 4. Terapkan filter kelayakan sebelum perhitungan SAW
        $eligibleProjects = $projects->filter(function (Project $p) use ($studentId, $joinedProjectIds, $pendingInvitedProjectIds) {
            // Proyek harus aktif / open
            $isActive = in_array($p->status, ['open', 'aktif'], true)
                || in_array($p->getRawOriginal('status'), ['open', 'aktif'], true);
            if (!$isActive) {
                return false;
            }

            // Slot anggota masih tersedia (tidak penuh)
            if ($p->member_slots <= 0 || $p->filled_slots >= $p->member_slots || $p->remaining_slots <= 0) {
                return false;
            }

            // Bukan proyek milik sendiri
            if ((int) $p->pembuat_id === $studentId) {
                return false;
            }

            // Belum menjadi anggota
            if (in_array((int) $p->id, $joinedProjectIds, true)) {
                return false;
            }

            // Tidak sedang memiliki undangan aktif
            if (in_array((int) $p->id, $pendingInvitedProjectIds, true)) {
                return false;
            }

            return true;
        })->values();

        $ranked = SawCalculationService::rankProjectsForStudent($student, $eligibleProjects);

        $data = array_map(function ($item) {
            $p = $item['project'];
            return [
                'id' => (string) $p->id,
                'project_id' => (string) $p->id,
                'title' => $p->title,
                'nama_proyek' => $p->title,
                'description' => $p->description,
                'deskripsi' => $p->description,
                'category' => $p->category,
                'nama_kategori' => $p->category,
                'owner_id' => (string) $p->owner_id,
                'pembuat_id' => (string) $p->owner_id,
                'owner_name' => $p->owner_name,
                'nama_pembuat' => $p->owner_name,
                'prodi' => $p->prodi,
                'jurusan' => $p->prodi,
                'member_slots' => (int) $p->member_slots,
                'filled_slots' => (int) $p->filled_slots,
                'remaining_slots' => (int) $p->remaining_slots,
                'required_skills' => $p->required_skills ?? [],
                'target_programs' => $p->target_programs ?? [],
                'poster_url' => $p->poster_url,
                'min_gpa' => isset($p->min_gpa) ? (float) $p->min_gpa : null,
                'status' => $p->status,
                'preset' => $p->preset_rekomendasi ?? 'Standar Berimbang',
                'preset_rekomendasi' => $p->preset_rekomendasi ?? 'Standar Berimbang',
                'score' => $item['score'],
                'saw_score' => $item['score'],
                'match_percentage' => $item['matchPercentage'],
                'matched_skills' => $item['matchedSkills'],
                'match_reason' => $item['matchReason'],
                'criterion_contributions' => $item['criterionContributions'],
                'criterion_scores' => $item['rawValues'],
                'raw_values' => $item['rawValues'],
                'normalized_scores' => $item['normalizedValues'],
                'normalized_values' => $item['normalizedValues'],
            ];
        }, $ranked);

        return response()->json([
            'success' => true,
            'data' => $data,
        ]);
    }

    public function getCandidateRecommendations(Request $request, $projectId)
    {
        $projectId = (int) preg_replace('/\D/', '', (string) $projectId);
        $project = Project::with(['owner.student', 'category', 'team', 'memberCriteria'])->find($projectId);

        if (!$project) {
            return response()->json(['success' => false, 'message' => 'Proyek tidak ditemukan'], 404);
        }

        // 1. Tentukan preset bobot (prioritaskan query param jika ada override, fallback ke preset proyek)
        $presetParam = $request->query('preset');
        $presetName = $presetParam
            ? SawCalculationService::normalizePresetName($presetParam)
            : SawCalculationService::normalizePresetName($project->preset_rekomendasi ?? 'Standar Berimbang');
        $weights = SawCalculationService::getPresetWeights($presetName);

        // 2. Filter kandidat yang TIDAK boleh direkomendasikan:
        // - Pembuat proyek sendiri ($project->pembuat_id)
        // - Anggota yang sudah tergabung di proyek ini (status 'diterima' / 'accepted')
        // - Kandidat yang sudah memiliki undangan aktif yang belum direspon (status 'menunggu' / 'pending')
        $memberIds = JoinRequest::where('proyek_id', $projectId)
            ->whereIn('status', ['diterima', 'accepted'])
            ->pluck('user_id')
            ->toArray();

        $invitedIds = JoinRequest::where('proyek_id', $projectId)
            ->where('jenis_pengajuan', 'undangan')
            ->whereIn('status', ['menunggu', 'pending'])
            ->pluck('user_id')
            ->toArray();

        $excludedIds = array_values(array_unique(array_filter(array_merge(
            [(int) $project->pembuat_id],
            array_map('intval', $memberIds),
            array_map('intval', $invitedIds)
        ))));

        // 3. Eager load user & profile untuk mencegah N+1
        $candidates = Student::with(['user', 'profile'])
            ->whereNotIn('id', $excludedIds)
            ->get();

        if ($candidates->isEmpty()) {
            return response()->json([
                'success' => true,
                'message' => 'Tidak ada kandidat baru yang memenuhi kriteria untuk proyek ini.',
                'preset_used' => $presetName,
                'total_candidates' => 0,
                'data' => [],
            ]);
        }

        // 4. Hitung perangkingan SAW dengan bobot preset
        $ranked = SawCalculationService::rankCandidates($candidates, $project, $weights);

        // 5. Paginasi / limit opsional
        $limit = max(1, min(100, (int) $request->query('limit', 20)));
        $page = max(1, (int) $request->query('page', 1));
        $totalCandidates = count($ranked);
        $offset = ($page - 1) * $limit;
        $paginatedRanked = array_slice($ranked, $offset, $limit);

        $data = array_map(function ($item) use ($project) {
            $c = $item['student'];
            return [
                'candidate_id' => (string) $c->id,
                'project_id' => (string) $project->id,
                'name' => $c->name,
                'email' => $c->email,
                'nim' => $c->nim,
                'prodi' => $c->prodi,
                'cohort' => $c->cohort,
                'avatar' => $c->avatar,
                'gpa' => (float) $c->gpa,
                'skills' => $c->skills ?? [],
                'interests' => $c->interests ?? [],
                'availability' => $c->availability,
                'portfolio_items' => $c->portfolio_items,
                'score' => $item['score'],
                'match_percentage' => $item['matchPercentage'],
                'matched_skills' => $item['matchedSkills'],
                'criterion_scores' => $item['rawValues'],
                'raw_scores' => $item['rawValues'],
                'normalized_scores' => $item['normalizedValues'],
                'weighted_contributions' => $item['criterionContributions'],
                'criterion_contributions' => $item['criterionContributions'],
                'explanation' => 'Kecocokan keahlian dan profil kandidat sebesar ' . $item['matchPercentage'] . '%',
                'generated_at' => now()->toIso8601String(),
            ];
        }, $paginatedRanked);

        return response()->json([
            'success' => true,
            'preset_used' => $presetName,
            'current_page' => $page,
            'per_page' => $limit,
            'total' => $totalCandidates,
            'data' => $data,
        ]);
    }
}
