<?php

namespace App\Http\Controllers;

use App\Jobs\SendInvitationNotificationJob;
use App\Models\JoinRequest;
use App\Models\Project;
use App\Models\Student;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;

class StudentInviteController extends Controller
{
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'target_student_id' => ['required', 'integer'],
            'project_id' => ['required', 'integer'],
            'role_offered' => ['required', 'string', 'max:120'],
            'message' => ['nullable', 'string', 'max:1000'],
        ]);

        $authUser = auth()->user();
        $senderId = (int) $authUser->id;
        $targetId = (int) $validated['target_student_id'];
        $projectId = (int) $validated['project_id'];

        $project = Project::withCount([
            'joinRequests as filled_slots_count' => fn ($q) => $q->whereIn('status', ['diterima', 'accepted']),
        ])->find($projectId);

        if (!$project) {
            return response()->json(['message' => 'Proyek tidak ditemukan.'], 404);
        }

        if ((int) $project->pembuat_id !== $senderId) {
            return response()->json(['message' => 'Hanya pembuat proyek yang berhak mengundang anggota tim.'], 403);
        }

        if ($project->remaining_slots <= 0) {
            return response()->json(['message' => 'Gagal mengirim undangan. Kuota anggota tim untuk proyek ini sudah penuh.'], 422);
        }

        if ($targetId === $senderId) {
            return response()->json(['message' => 'Anda tidak dapat mengundang diri Anda sendiri.'], 422);
        }

        $targetStudent = Student::with('profile')->find($targetId);
        if (!$targetStudent) {
            return response()->json(['message' => 'Mahasiswa target tidak ditemukan.'], 404);
        }

        if (strtolower($targetStudent->availability) === 'sibuk') {
            return response()->json([
                'success' => false,
                'message' => 'Gagal mengirim undangan. Mahasiswa sedang berstatus sibuk dan tidak menerima ajakan bergabung saat ini.',
            ], 422);
        }

        $alreadyMember = JoinRequest::where('proyek_id', $project->id)
            ->where('user_id', $targetId)
            ->whereIn('status', ['diterima', 'accepted'])
            ->exists();

        if ($alreadyMember) {
            return response()->json(['message' => 'Mahasiswa ini sudah menjadi anggota tim proyek ini.'], 422);
        }

        $alreadyInvited = JoinRequest::where('proyek_id', $project->id)
            ->where('user_id', $targetId)
            ->where('jenis_pengajuan', 'undangan')
            ->whereIn('status', ['menunggu', 'pending'])
            ->exists();

        if ($alreadyInvited) {
            return response()->json(['message' => 'Undangan untuk mahasiswa ini sudah pernah dikirim dan masih menunggu konfirmasi.'], 422);
        }

        $role = trim($validated['role_offered']);
        $msg = trim((string) ($validated['message'] ?? ''));

        JoinRequest::create([
            'proyek_id' => $project->id,
            'user_id' => $targetId,
            'jenis_pengajuan' => 'undangan',
            'deskripsi' => $msg !== '' ? "{$role}: {$msg}" : $role,
            'tanggal' => now(),
            'status' => 'menunggu',
        ]);

        // Invalidate SAW cache for this project so next full load reflects updated candidate exclusion
        Cache::increment("saw_project_ver_{$project->id}");

        $invitedStudent = Student::with('user')->find($targetId);

        // Dispatch notification asynchronously (ShouldQueue)
        SendInvitationNotificationJob::dispatch(
            $targetId,
            (string) $project->title,
            (string) ($authUser->nama ?? 'Ketua Tim'),
            $role
        );

        return response()->json([
            'success' => true,
            'message' => 'Undangan kolaborasi berhasil dikirimkan ke ' . ($invitedStudent?->name ?: 'kandidat') . '!',
            'target_student_id' => $targetId,
            'project_id' => $project->id,
        ], 201);
    }
}
