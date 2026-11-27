<?php

namespace App\Services;

use App\Models\Notification;
use App\Models\JoinRequest;
use App\Models\Project;
use App\Models\User;
use App\Models\Student;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Carbon\Carbon;

class NotificationService
{
    /**
     * Dapatkan seluruh User ID yang memiliki peran Admin
     */
    public static function getAdminUserIds(): array
    {
        $ids = DB::table('admin')->pluck('id')->map(fn($id) => (int) $id)->toArray();

        if (empty($ids)) {
            $adminUser = User::firstOrCreate(
                ['email' => 'admin@teammatch.ac.id'],
                [
                    'nama' => 'Koordinator Kampus',
                    'password' => Hash::make('password123'),
                    'status' => 'aktif',
                ]
            );
            DB::table('admin')->updateOrInsert(['id' => $adminUser->id], ['nip' => '197805122005011002']);
            $ids = [(int) $adminUser->id];
        }

        return $ids;
    }

    /**
     * Helper membuat notifikasi dengan proteksi idempotensi (relasi_id)
     */
    public static function createNotification(array $attributes): ?Notification
    {
        $userId = (int) ($attributes['user_id'] ?? 0);
        if (!$userId) {
            return null;
        }

        $relasiId = $attributes['relasi_id'] ?? null;

        if ($relasiId) {
            $existing = Notification::where('user_id', $userId)
                ->where('relasi_id', $relasiId)
                ->first();

            if ($existing) {
                return $existing;
            }
        }

        return Notification::create([
            'user_id' => $userId,
            'judul' => $attributes['judul'] ?? 'Pemberitahuan Sistem',
            'pesan' => $attributes['pesan'] ?? '',
            'tipe' => $attributes['tipe'] ?? 'info',
            'kategori' => $attributes['kategori'] ?? 'general',
            'relasi_id' => $relasiId,
            'data' => $attributes['data'] ?? null,
            'is_admin' => (bool) ($attributes['is_admin'] ?? false),
            'status' => 'belum_dibaca',
            'waktu' => $attributes['waktu'] ?? Carbon::now('Asia/Jakarta'),
        ]);
    }

    // =========================================================================
    // 1. PERMINTAAN BERGABUNG (JOIN REQUESTS)
    // =========================================================================

    /**
     * Mahasiswa menerima permintaan bergabung ke proyek dari mahasiswa lain (Owner Notification)
     */
    public static function notifyJoinRequestReceived(JoinRequest $req): ?Notification
    {
        $project = $req->project ?? Project::find($req->proyek_id);
        if (!$project || !$project->pembuat_id) {
            return null;
        }

        $student = $req->student ?? Student::find($req->user_id);
        $studentName = $student?->name ?? 'Seorang mahasiswa';
        $projectTitle = $project->title ?? ('Proyek #' . $project->id);
        $role = $req->role_applied ?: ($req->deskripsi ?: 'Anggota Tim');

        return self::createNotification([
            'user_id' => (int) $project->pembuat_id,
            'judul' => 'Permintaan Bergabung Masuk',
            'pesan' => "{$studentName} mengajukan permintaan bergabung ke proyek \"{$projectTitle}\" untuk posisi {$role}.",
            'tipe' => 'info',
            'kategori' => 'join_request',
            'relasi_id' => "join_req_in_{$req->id}",
            'data' => [
                'request_id' => (string) $req->id,
                'project_id' => (string) $project->id,
                'project_title' => $projectTitle,
                'student_id' => (string) $req->user_id,
                'student_name' => $studentName,
                'role' => $role,
                'target_tab' => 'join-requests',
            ],
            'is_admin' => false,
        ]);
    }

    /**
     * Mahasiswa mengirim permintaan bergabung ke suatu proyek (Applicant Confirmation Notification)
     */
    public static function notifyJoinRequestSent(JoinRequest $req): ?Notification
    {
        $project = $req->project ?? Project::find($req->proyek_id);
        $projectTitle = $project?->title ?? ('Proyek #' . $req->proyek_id);
        $role = $req->role_applied ?: ($req->deskripsi ?: 'Anggota Tim');

        return self::createNotification([
            'user_id' => (int) $req->user_id,
            'judul' => 'Permintaan Bergabung Terkirim',
            'pesan' => "Permintaan Anda untuk bergabung ke proyek \"{$projectTitle}\" sebagai {$role} berhasil dikirim.",
            'tipe' => 'info',
            'kategori' => 'join_request',
            'relasi_id' => "join_req_out_{$req->id}",
            'data' => [
                'request_id' => (string) $req->id,
                'project_id' => (string) $req->proyek_id,
                'project_title' => $projectTitle,
                'role' => $role,
                'target_tab' => 'join-requests',
            ],
            'is_admin' => false,
        ]);
    }

    /**
     * Mahasiswa yang mengirim permintaan menerima perubahan status permintaannya (Status Notification)
     */
    public static function notifyJoinRequestStatusUpdated(JoinRequest $req, string $status, ?string $note = null): ?Notification
    {
        $project = $req->project ?? Project::find($req->proyek_id);
        $projectTitle = $project?->title ?? ('Proyek #' . $req->proyek_id);

        $isAccepted = in_array(strtolower($status), ['diterima', 'accepted'], true);
        $statusLabel = $isAccepted ? 'diterima' : 'ditolak';

        $pesan = $isAccepted
            ? "Selamat! Permintaan bergabung Anda ke proyek \"{$projectTitle}\" telah disetujui."
            : "Mohon maaf, permintaan bergabung Anda ke proyek \"{$projectTitle}\" belum disetujui.";

        if ($note && trim($note) !== '') {
            $pesan .= " Catatan: {$note}";
        }

        return self::createNotification([
            'user_id' => (int) $req->user_id,
            'judul' => $isAccepted ? 'Permintaan Bergabung Diterima' : 'Permintaan Bergabung Ditolak',
            'pesan' => $pesan,
            'tipe' => $isAccepted ? 'success' : 'warning',
            'kategori' => 'join_request',
            'relasi_id' => "join_req_status_{$req->id}_{$statusLabel}",
            'data' => [
                'request_id' => (string) $req->id,
                'project_id' => (string) $req->proyek_id,
                'project_title' => $projectTitle,
                'status' => $statusLabel,
                'note' => $note,
                'target_tab' => $isAccepted ? 'my-projects' : 'join-requests',
            ],
            'is_admin' => false,
        ]);
    }

    // =========================================================================
    // 2. UNDANGAN BERGABUNG (INVITATIONS)
    // =========================================================================

    /**
     * Mahasiswa menerima undangan bergabung ke proyek dari pembuat proyek (Invitee Notification)
     */
    public static function notifyInvitationReceived(JoinRequest $inv): ?Notification
    {
        $project = $inv->project ?? Project::find($inv->proyek_id);
        $projectTitle = $project?->title ?? ('Proyek #' . $inv->proyek_id);
        $inviter = $project?->owner ?? User::find($project?->pembuat_id);
        $inviterName = $inviter?->nama ?? ($inviter?->name ?? 'Ketua Proyek');
        $role = $inv->role_applied ?: ($inv->deskripsi ?: 'Rekan Tim');

        return self::createNotification([
            'user_id' => (int) $inv->user_id,
            'judul' => 'Undangan Bergabung Baru',
            'pesan' => "{$inviterName} mengundang Anda bergabung ke proyek \"{$projectTitle}\" sebagai {$role}.",
            'tipe' => 'info',
            'kategori' => 'invitation',
            'relasi_id' => "inv_in_{$inv->id}",
            'data' => [
                'invitation_id' => (string) $inv->id,
                'project_id' => (string) $inv->proyek_id,
                'project_title' => $projectTitle,
                'inviter_name' => $inviterName,
                'role' => $role,
                'target_tab' => 'invitations',
            ],
            'is_admin' => false,
        ]);
    }

    /**
     * Mahasiswa mengirim undangan kepada mahasiswa lain (Inviter Confirmation Notification)
     */
    public static function notifyInvitationSent(JoinRequest $inv): ?Notification
    {
        $project = $inv->project ?? Project::find($inv->proyek_id);
        if (!$project || !$project->pembuat_id) {
            return null;
        }

        $invitedStudent = $inv->student ?? Student::find($inv->user_id);
        $invitedName = $invitedStudent?->name ?? 'Mahasiswa';
        $projectTitle = $project->title ?? ('Proyek #' . $project->id);
        $role = $inv->role_applied ?: ($inv->deskripsi ?: 'Rekan Tim');

        return self::createNotification([
            'user_id' => (int) $project->pembuat_id,
            'judul' => 'Undangan Bergabung Terkirim',
            'pesan' => "Undangan kolaborasi proyek \"{$projectTitle}\" untuk {$invitedName} ({$role}) berhasil dikirim.",
            'tipe' => 'info',
            'kategori' => 'invitation',
            'relasi_id' => "inv_out_{$inv->id}",
            'data' => [
                'invitation_id' => (string) $inv->id,
                'project_id' => (string) $project->id,
                'project_title' => $projectTitle,
                'invited_student_id' => (string) $inv->user_id,
                'invited_name' => $invitedName,
                'role' => $role,
                'target_tab' => 'invitations',
            ],
            'is_admin' => false,
        ]);
    }

    /**
     * Mahasiswa yang mengirim undangan menerima perubahan status undangan (Status Notification for Inviter)
     */
    public static function notifyInvitationStatusUpdated(JoinRequest $inv, string $status, ?string $reason = null): ?Notification
    {
        $project = $inv->project ?? Project::find($inv->proyek_id);
        if (!$project || !$project->pembuat_id) {
            return null;
        }

        $invitedStudent = $inv->student ?? Student::find($inv->user_id);
        $invitedName = $invitedStudent?->name ?? 'Mahasiswa';
        $projectTitle = $project->title ?? ('Proyek #' . $project->id);

        $isAccepted = in_array(strtolower($status), ['diterima', 'accepted'], true);
        $statusLabel = $isAccepted ? 'diterima' : 'ditolak';

        $pesan = $isAccepted
            ? "{$invitedName} telah menerima undangan bergabung ke proyek \"{$projectTitle}\"."
            : "{$invitedName} menolak undangan bergabung ke proyek \"{$projectTitle}\".";

        if ($reason && trim($reason) !== '') {
            $pesan .= " Catatan: {$reason}";
        }

        return self::createNotification([
            'user_id' => (int) $project->pembuat_id,
            'judul' => $isAccepted ? 'Undangan Tim Diterima' : 'Undangan Tim Ditolak',
            'pesan' => $pesan,
            'tipe' => $isAccepted ? 'success' : 'warning',
            'kategori' => 'invitation',
            'relasi_id' => "inv_status_{$inv->id}_{$statusLabel}",
            'data' => [
                'invitation_id' => (string) $inv->id,
                'project_id' => (string) $project->id,
                'project_title' => $projectTitle,
                'invited_student_id' => (string) $inv->user_id,
                'invited_name' => $invitedName,
                'status' => $statusLabel,
                'reason' => $reason,
                'target_tab' => $isAccepted ? 'my-projects' : 'invitations',
            ],
            'is_admin' => false,
        ]);
    }

    // =========================================================================
    // 3. PENGINGAT DEADLINE LOMBA (Tepat 3 Hari Sebelum Deadline)
    // =========================================================================

    /**
     * Kirim notifikasi pengingat deadline lomba tepat 3 hari sebelum batas waktu
     */
    public static function notifyCompetitionDeadline(int $recipientUserId, $competition): ?Notification
    {
        $comp = is_array($competition) ? (object) $competition : $competition;
        $compTitle = $comp->title ?? 'Kompetisi Kampus';
        $deadlineRaw = $comp->deadline ?? null;
        if (!$deadlineRaw) {
            return null;
        }

        $formattedDate = Carbon::parse($deadlineRaw)->translatedFormat('d F Y');
        $compId = (string) $comp->id;

        return self::createNotification([
            'user_id' => $recipientUserId,
            'judul' => 'Pengingat Deadline Lomba',
            'pesan' => "Batas waktu pendaftaran \"{$compTitle}\" tinggal 3 hari lagi ({$formattedDate}). Segera daftarkan tim Anda!",
            'tipe' => 'warning',
            'kategori' => 'competition',
            'relasi_id' => "comp_deadline_{$compId}_{$recipientUserId}",
            'data' => [
                'competition_id' => $compId,
                'competition_title' => $compTitle,
                'deadline' => $deadlineRaw,
                'target_tab' => 'competitions',
            ],
            'is_admin' => false,
        ]);
    }

    // =========================================================================
    // 4. NOTIFIKASI ADMIN
    // =========================================================================

    /**
     * Notifikasi Admin ketika mahasiswa mengajukan portofolio / sertifikat baru
     */
    public static function notifyAdminPortfolioSubmitted(int|string $studentId, string $studentName, string $itemTitle): array
    {
        $adminIds = self::getAdminUserIds();
        $notifications = [];
        $hash = md5(trim($itemTitle));

        foreach ($adminIds as $adminId) {
            $notif = self::createNotification([
                'user_id' => $adminId,
                'judul' => 'Pengajuan Verifikasi Portofolio',
                'pesan' => "Mahasiswa {$studentName} mengajukan sertifikat/portofolio baru \"{$itemTitle}\" untuk diverifikasi.",
                'tipe' => 'info',
                'kategori' => 'portfolio',
                'relasi_id' => "admin_portfolio_{$studentId}_{$hash}",
                'data' => [
                    'student_id' => (string) $studentId,
                    'student_name' => $studentName,
                    'item_title' => $itemTitle,
                    'target_tab' => 'saw',
                ],
                'is_admin' => true,
            ]);

            if ($notif) {
                $notifications[] = $notif;
            }
        }

        return $notifications;
    }

    /**
     * Notifikasi Admin ketika mahasiswa berhasil membuat proyek baru
     */
    public static function notifyAdminProjectCreated(Project $project): array
    {
        $adminIds = self::getAdminUserIds();
        $notifications = [];

        $owner = $project->owner ?? User::find($project->pembuat_id);
        $ownerName = $owner?->nama ?? ($owner?->name ?? 'Mahasiswa');
        $projectTitle = $project->title ?? ('Proyek #' . $project->id);

        foreach ($adminIds as $adminId) {
            $notif = self::createNotification([
                'user_id' => $adminId,
                'judul' => 'Proyek Baru Dibuat',
                'pesan' => "{$ownerName} baru saja menginisiasi lowongan proyek baru: \"{$projectTitle}\".",
                'tipe' => 'info',
                'kategori' => 'project',
                'relasi_id' => "admin_project_{$project->id}",
                'data' => [
                    'project_id' => (string) $project->id,
                    'project_title' => $projectTitle,
                    'owner_id' => (string) $project->pembuat_id,
                    'owner_name' => $ownerName,
                    'target_tab' => 'projects',
                ],
                'is_admin' => true,
            ]);

            if ($notif) {
                $notifications[] = $notif;
            }
        }

        return $notifications;
    }
}
