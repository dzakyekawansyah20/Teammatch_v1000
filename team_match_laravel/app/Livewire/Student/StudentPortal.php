<?php

namespace App\Livewire\Student;

use App\Models\Project;
use App\Models\Student;
use App\Models\Category;
use App\Models\MemberCriteria;
use App\Models\MatchingResult;
use App\Models\ProjectCriteria;
use App\Models\ProjectMember;
use App\Models\ProjectRecommendation;
use App\Models\JoinRequest;
use App\Models\Message;
use App\Models\Notification;
use App\Models\Profile;
use App\Models\StudentBookmark;
use App\Jobs\SendInvitationNotificationJob;
use App\Services\SawCalculationService;
use App\Services\NotificationService;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Str;
use Livewire\Attributes\Locked;
use Livewire\Attributes\Middleware;
use Livewire\Component;
use Livewire\WithFileUploads;
use Livewire\Attributes\Url;
use Livewire\Attributes\Layout;

#[Layout('layouts.student')]
#[Middleware('auth')]
#[Middleware('portal:student')]
class StudentPortal extends Component
{
    use WithFileUploads;
    #[Url]
    public string $activeTab = 'home';

    // Current Student Account (Switchable demo)
    #[Locked]
    public string $currentStudentId = '';

    // Discovery & Search Filters
    public string $searchQuery = '';
    public string $selectedCategory = 'Semua';
    public string $filterProgram = 'Semua';
    public string $filterCohort = 'Semua';
    public string $filterStatus = 'Semua';
    public bool $isFilterDrawerOpen = false;

    // Sub-tab Navigation
    public string $myProjectsSubTab = 'initiated'; // 'initiated' | 'joined'
    public string $joinReqSubTab = 'incoming';     // 'incoming' | 'outgoing'
    public string $invitationSubTab = 'incoming';  // 'incoming' | 'sent'
    public string $profileSubTab = 'about';        // 'about' | 'portfolio'

    // Chat State
    public string $chatSearchQuery = '';
    public string $chatFilter = 'all';             // 'all' | 'unread' | 'pinned'
    public ?string $activeChatPartnerId = null;
    public string $messageText = '';
    public array $pinnedChatUserIds = ['student-2'];

    // SAW Recommendations State
    public string $sawProjectId = '';
    public string $sawWeightPreset = 'standar';
    public array $customSawWeights = [];
    public ?string $breakdownCandidateId = null;
    public ?string $breakdownProjectId = null;

    // Modals
    public ?string $selectedProjectId = null;
    public ?string $selectedCandidateId = null;
    public ?string $selectedCompetitionId = null;
    public ?array $selectedCertificateItem = null;

    // Apply Project Modal Form
    public string $applyRole = '';
    public string $applyMessage = 'Halo, saya tertarik bergabung pada proyek ini dan memiliki keterampilan yang relevan.';

    // Project Form Modal
    public bool $isProjectFormOpen = false;
    public ?string $editingProjectId = null;
    public string $formTitle = '';
    public string $formDescription = '';
    public string $formCategory = 'IoT & Lingkungan';
    public string $formProdi = 'TRPL';
    public string $formPreset = 'Standar Berimbang';
    public int $formMemberSlots = 4;
    public string $formDeadline = '';
    public string $formPosterUrl = '';
    public $formPosterFile = null;
    public string $formRequiredSkillsInput = '';
    public array $formTargetPrograms = ['TRPL'];
    public array $formTargetCohorts = [2022];
    public array $formCriteriaWeights = [
        'skill_match' => 0.30,
        'study_program_match' => 0.25,
        'availability' => 0.15,
        'experience' => 0.25,
        'gpa' => 0.05,
    ];
    public array $lockedSawWeights = [];
    public array $lockedFormWeights = [];

    // Invite Candidate Modal
    public ?string $inviteCandidateTargetId = null;
    public string $inviteCandidateProjectId = '';
    public string $inviteRoleOffered = 'Frontend Developer';
    public string $inviteMessage = 'Halo! Portofolio dan keahlianmu sangat cocok dengan kriteria tim kami. Tertarik untuk bergabung?';

    // Decline / Reject Modals
    public ?string $declineInvModalId = null;
    public string $declineInvReason = 'Jadwal kuliah dan beban proyek saat ini sudah penuh.';
    public ?string $rejectJoinReqModalId = null;
    public string $rejectJoinReqReason = 'Mohon maaf, kuota untuk posisi ini sudah terpenuhi.';
    public ?string $cancelJoinReqModalId = null;
    public ?string $cancelInvModalId = null;

    // Edit Profile Modal
    public bool $isEditProfileModalOpen = false;
    public string $editBio = '';
    public string $editProdi = 'TRPL';
    public array $editSkills = [];
    public string $editSkillsInput = '';
    public string $editAvailability = 'tersedia';
    public string $editGpa = '3.50';
    public string $editLinksInput = '';
    public $editAvatarFile = null;
    public $editPortfolioFile = null;
    public string $editPortfolioTitle = '';
    public string $editPortfolioDesc = '';
    public string $editPortfolioLink = '';
    public array $officialSkills = [
        'Backend', 'Frontend', 'UI/UX', 'Mobile Dev', 'Flutter', 'IoT', 'Machine Learning', 'Data Science', 'DevOps'
    ];

    // Competitions Filters
    public string $compCategoryFilter = 'Semua';
    public string $compSearchQuery = '';

    // Toasts
    public array $toasts = [];

    public function mount()
    {
        $this->currentStudentId = (string) auth()->id();
        $this->activeChatPartnerId = null;
        $myFirstProject = Project::where('pembuat_id', $this->currentStudentId)->first();
        $this->sawProjectId = $myFirstProject ? (string) $myFirstProject->id : '';
        $this->inviteCandidateProjectId = $this->sawProjectId;
        $this->formDeadline = date('Y-m-d', strtotime('+30 days'));

        $normPreset = SawCalculationService::normalizePresetName($myFirstProject?->preset_rekomendasi ?? 'Standar Berimbang');
        $this->sawWeightPreset = $normPreset;
        $this->customSawWeights = SawCalculationService::getPresetWeights($normPreset);
    }

    public function setTab(string $tab)
    {
        $this->activeTab = $tab;
        $this->closeAllModals();
    }

    public function showToast(string $message, string $type = 'success')
    {
        $this->toasts[] = [
            'id' => uniqid('toast_'),
            'message' => $message,
            'type' => $type,
        ];
    }

    public function removeToast(string $id)
    {
        $this->toasts = array_values(array_filter($this->toasts, fn($t) => $t['id'] !== $id));
    }

    public function resetDemoData()
    {
        $this->showToast('Reset data dinonaktifkan agar data database tidak terhapus.', 'warning');
    }

    // Sub-tab Setters
    public function setMyProjectsSubTab(string $tab)
    {
        $this->myProjectsSubTab = $tab;
    }

    public function setJoinReqSubTab(string $tab)
    {
        $this->joinReqSubTab = $tab;
    }

    public function setInvitationSubTab(string $tab)
    {
        $this->invitationSubTab = $tab;
    }

    public function setProfileSubTab(string $tab)
    {
        $this->profileSubTab = $tab;
    }

    // Filter Drawer
    public function toggleFilterDrawer()
    {
        $this->isFilterDrawerOpen = !$this->isFilterDrawerOpen;
    }

    public function resetDiscoveryFilters()
    {
        $this->filterProgram = 'Semua';
        $this->filterCohort = 'Semua';
        $this->filterStatus = 'Semua';
        $this->searchQuery = '';
        $this->selectedCategory = 'Semua';
        $this->isFilterDrawerOpen = false;
        $this->showToast('Filter jelajah proyek direset.');
    }

    // Chat Functions
    public function selectChatPartner(string $partnerId)
    {
        $this->activeChatPartnerId = $partnerId;
        $myId = (int) ($this->currentStudentId ?: auth()->id());
        if ($myId && $partnerId) {
            Message::where('pengirim_id', (int) $partnerId)
                ->where('penerima_id', $myId)
                ->where('dibaca', false)
                ->update(['dibaca' => true]);
        }
    }

    public function closeChat(): void
    {
        $this->activeChatPartnerId = null;
    }

    public function sendMessage()
    {
        $text = trim($this->messageText);
        if (!$text || !$this->activeChatPartnerId) {
            return;
        }

        $myId = (int) ($this->currentStudentId ?: auth()->id());

        Message::create([
            'pengirim_id' => $myId,
            'penerima_id' => (int) $this->activeChatPartnerId,
            'pesan' => $text,
            'waktu' => now()->setTimezone('Asia/Jakarta'),
            'dibaca' => false,
        ]);

        $this->messageText = '';
        $this->dispatch('message-sent');
    }

    public function sendQuickReply(string $text)
    {
        $this->messageText = $text;
        $this->sendMessage();
    }

    public function togglePinChat(string $partnerId)
    {
        if (in_array($partnerId, $this->pinnedChatUserIds)) {
            $this->pinnedChatUserIds = array_values(array_diff($this->pinnedChatUserIds, [$partnerId]));
            $this->showToast('Obrolan dilepas dari sematan');
        } else {
            $this->pinnedChatUserIds[] = $partnerId;
            $this->showToast('Obrolan disematkan di daftar teratas');
        }
    }

    public function deleteChatHistory(string $partnerId)
    {
        Message::where(function($q) use ($partnerId) {
            $q->where('pengirim_id', $this->currentStudentId)->where('penerima_id', $partnerId);
        })->orWhere(function($q) use ($partnerId) {
            $q->where('pengirim_id', $partnerId)->where('penerima_id', $this->currentStudentId);
        })->delete();

        $this->showToast('Riwayat percakapan berhasil dihapus.');
    }

    public function deleteMessage(int $messageId)
    {
        $myId = (int) ($this->currentStudentId ?: auth()->id());
        $message = Message::find($messageId);

        if (!$message) {
            $this->showToast('Pesan tidak ditemukan.', 'error');
            return;
        }

        // Otorisasi: Pastikan pengguna hanya dapat menghapus pesan miliknya sendiri
        if ((int) $message->pengirim_id !== $myId) {
            $this->showToast('Anda tidak memiliki izin untuk menghapus pesan ini.', 'error');
            return;
        }

        $message->delete();
        $this->showToast('Pesan berhasil dihapus.');
    }

    public function openChatWith(string $partnerId)
    {
        $this->activeChatPartnerId = $partnerId;
        $this->activeTab = 'chat';
        $this->closeAllModals();
    }

    // Apply to Project
    public function openProjectDetail(string $id)
    {
        $this->selectedProjectId = $id;
        $proj = Project::find($id);
        if ($proj && !empty($proj->required_skills)) {
            $this->applyRole = $proj->required_skills[0] ?? 'Anggota Tim';
        } else {
            $this->applyRole = 'Anggota Tim';
        }
    }

    public function submitApply(string $projectId)
    {
        $project = Project::find($projectId);
        if (!$project) {
            $this->showToast('Proyek tidak ditemukan.', 'warning');
            return;
        }

        if ($project->remaining_slots <= 0) {
            $this->showToast('Gagal mengajukan lamaran. Kuota anggota tim untuk proyek ini sudah penuh.', 'error');
            return;
        }

        $existing = JoinRequest::where('proyek_id', $projectId)
            ->where('user_id', $this->currentStudentId)
            ->where('jenis_pengajuan', '!=', 'undangan')
            ->whereIn('status', ['menunggu', 'diterima'])
            ->first();

        if ($existing) {
            $msg = $existing->status === 'diterima'
                ? 'Anda sudah resmi bergabung ke dalam tim proyek ini.'
                : 'Anda sudah memiliki permohonan aktif yang menunggu konfirmasi untuk proyek ini.';
            $this->showToast($msg, 'warning');
            return;
        }

        $joinReq = JoinRequest::create([
            'proyek_id' => $projectId,
            'user_id' => $this->currentStudentId,
            'jenis_pengajuan' => $this->applyRole ?: 'Anggota Tim',
            'deskripsi' => $this->applyMessage,
            'tanggal' => now(),
            'status' => 'menunggu',
        ]);

        $joinReq->load(['project', 'student.user', 'student.profile']);
        try {
            NotificationService::notifyJoinRequestReceived($joinReq);
            NotificationService::notifyJoinRequestSent($joinReq);
        } catch (\Throwable $e) {
            \Illuminate\Support\Facades\Log::warning('Gagal notifikasi web join request: ' . $e->getMessage());
        }

        $this->showToast('Lamaran bergabung berhasil dikirimkan ke Ketua Proyek!');
        $this->closeAllModals();
    }

    public function cancelJoinRequest(string $requestId)
    {
        $req = JoinRequest::find($requestId);
        if ($req) {
            $req->delete();
            $this->showToast('Permintaan bergabung telah dibatalkan.');
        }
    }

    public function acceptJoinRequest(string $requestId)
    {
        $req = JoinRequest::with('project', 'student')->find($requestId);
        if ($req && $req->project) {
            if ($req->project->remaining_slots <= 0) {
                $this->showToast('Gagal menerima lamaran. Kuota anggota tim untuk proyek ini sudah penuh.', 'error');
                return;
            }

            $req->update(['status' => 'diterima']);

            $acceptedCount = JoinRequest::where('proyek_id', $req->proyek_id)
                ->where('status', 'diterima')
                ->count();
            $team = ProjectMember::firstOrCreate(
                ['proyek_id' => $req->proyek_id],
                ['nama_tim' => $req->project->title ?? 'Tim Proyek', 'deskripsi' => 'Tim proyek', 'jumlah_anggota' => 0, 'status' => 'aktif']
            );
            $team->jumlah_anggota = $acceptedCount;
            $team->save();

            try {
                NotificationService::notifyJoinRequestStatusUpdated($req, 'diterima');
            } catch (\Throwable $e) {
                \Illuminate\Support\Facades\Log::warning('Gagal notifikasi web accept join: ' . $e->getMessage());
            }

            $this->showToast("Lamaran {$req->student?->name} diterima dan resmi bergabung ke tim!");
        }
    }

    public function openRejectJoinReqModal(string $requestId)
    {
        $this->rejectJoinReqModalId = $requestId;
        $this->rejectJoinReqReason = 'Mohon maaf, kuota untuk posisi ini sudah terpenuhi oleh pelamar lain.';
    }

    public function submitRejectJoinReq()
    {
        if ($this->rejectJoinReqModalId) {
            $req = JoinRequest::find($this->rejectJoinReqModalId);
            if ($req) {
                $req->update([
                    'status' => 'ditolak',
                    'deskripsi' => trim(($req->deskripsi ? $req->deskripsi . "\n\n" : '') . 'Catatan: ' . $this->rejectJoinReqReason),
                ]);

                try {
                    $req->load(['project', 'student.user', 'student.profile']);
                    NotificationService::notifyJoinRequestStatusUpdated($req, 'ditolak', $this->rejectJoinReqReason);
                } catch (\Throwable $e) {
                    \Illuminate\Support\Facades\Log::warning('Gagal notifikasi web reject join: ' . $e->getMessage());
                }

                $this->showToast("Permintaan bergabung ditolak.");
            }
        }
        $this->rejectJoinReqModalId = null;
    }

    // Recommendations Navigation
    public function openProjectRecommendations(string $projectId)
    {
        $this->sawProjectId = $projectId;
        $proj = Project::find($projectId);
        if ($proj) {
            $normalized = SawCalculationService::normalizePresetName($proj->preset_rekomendasi ?? 'Standar Berimbang');
            $this->sawWeightPreset = $normalized;
            $this->customSawWeights = SawCalculationService::getPresetWeights($normalized);
        }
        $this->activeTab = 'recommendations';
        $this->closeAllModals();
    }

    // Invitations
    public function openInviteCandidateModal(string $candidateId)
    {
        $targetStudent = Student::with('profile')->find($candidateId);
        if ($targetStudent && strtolower($targetStudent->availability) === 'sibuk') {
            $this->showToast('Mahasiswa sedang berstatus sibuk dan tidak menerima ajakan bergabung.', 'warning');
            return;
        }

        $this->inviteCandidateTargetId = $candidateId;
        $myProjs = Project::where('pembuat_id', $this->currentStudentId)->get();
        if ($myProjs->isNotEmpty()) {
            $availableProj = $myProjs->first(fn($p) => $p->remaining_slots > 0);
            $this->inviteCandidateProjectId = $availableProj ? (string) $availableProj->id : (string) $myProjs->first()->id;
        }
    }

    public function submitInvitation()
    {
        if (!$this->inviteCandidateTargetId || !$this->inviteCandidateProjectId) {
            $this->showToast('Pilih proyek dan target mahasiswa terlebih dahulu.', 'warning');
            return;
        }

        $project = Project::find($this->inviteCandidateProjectId);
        if (!$project) {
            $this->showToast('Proyek tidak ditemukan.', 'warning');
            return;
        }

        if ((int) $project->pembuat_id !== (int) auth()->id()) {
            $this->showToast('Hanya pembuat proyek yang berhak mengundang anggota tim.', 'error');
            return;
        }

        if ($project->remaining_slots <= 0) {
            $this->showToast('Gagal mengirim undangan. Kuota anggota tim untuk proyek ini sudah penuh.', 'error');
            return;
        }

        if ((int) $this->inviteCandidateTargetId === (int) auth()->id()) {
            $this->showToast('Anda tidak dapat mengundang diri Anda sendiri.', 'warning');
            return;
        }

        $targetStudent = Student::with('profile')->find($this->inviteCandidateTargetId);
        if (!$targetStudent) {
            $this->showToast('Mahasiswa target tidak ditemukan.', 'warning');
            return;
        }

        if (strtolower($targetStudent->availability) === 'sibuk') {
            $this->showToast('Gagal mengirim undangan. Mahasiswa sedang berstatus sibuk dan tidak menerima ajakan bergabung saat ini.', 'error');
            return;
        }

        // Cek anggota sudah diterima
        $alreadyMember = JoinRequest::where('proyek_id', $project->id)
            ->where('user_id', $this->inviteCandidateTargetId)
            ->whereIn('status', ['diterima', 'accepted'])
            ->exists();
        if ($alreadyMember) {
            $this->showToast('Mahasiswa ini sudah menjadi anggota tim proyek ini.', 'warning');
            return;
        }

        // Cek undangan aktif
        $alreadyInvited = JoinRequest::where('proyek_id', $project->id)
            ->where('user_id', $this->inviteCandidateTargetId)
            ->where('jenis_pengajuan', 'undangan')
            ->whereIn('status', ['menunggu', 'pending'])
            ->exists();
        if ($alreadyInvited) {
            $this->showToast('Undangan untuk mahasiswa ini sudah pernah dikirim dan masih menunggu konfirmasi.', 'warning');
            return;
        }

        $inv = JoinRequest::create([
            'proyek_id' => $project->id,
            'user_id' => $this->inviteCandidateTargetId,
            'jenis_pengajuan' => 'undangan',
            'deskripsi' => trim($this->inviteRoleOffered . ': ' . $this->inviteMessage),
            'tanggal' => now(),
            'status' => 'menunggu',
        ]);

        $inv->load(['project.owner', 'student.user', 'student.profile']);
        try {
            NotificationService::notifyInvitationReceived($inv);
            NotificationService::notifyInvitationSent($inv);
        } catch (\Throwable $e) {
            \Illuminate\Support\Facades\Log::warning('Gagal notifikasi web invite: ' . $e->getMessage());
        }

        Cache::increment("saw_project_ver_{$project->id}");

        $invitedStudent = Student::find($this->inviteCandidateTargetId);
        SendInvitationNotificationJob::dispatch(
            (int) $this->inviteCandidateTargetId,
            (string) $project->title,
            (string) (auth()->user()?->nama ?? 'Ketua Tim'),
            (string) $this->inviteRoleOffered
        );
        $this->showToast("Undangan kolaborasi berhasil dikirimkan ke {$invitedStudent?->name}!");
        $this->inviteCandidateTargetId = null;
        $this->closeAllModals();
    }

    public function acceptInvitation(string $invitationId)
    {
        $inv = JoinRequest::with('project')
            ->where('jenis_pengajuan', 'undangan')
            ->find($invitationId);
        if ($inv && $inv->project) {
            if ($inv->project->remaining_slots <= 0) {
                $this->showToast('Gagal menerima undangan. Kuota anggota tim untuk proyek ini sudah penuh.', 'error');
                return;
            }

            DB::transaction(function () use ($inv) {
                $inv->update(['status' => 'diterima']);

                $acceptedCount = JoinRequest::where('proyek_id', $inv->proyek_id)
                    ->whereIn('status', ['diterima', 'accepted'])
                    ->count();

                $team = ProjectMember::firstOrCreate(
                    ['proyek_id' => $inv->proyek_id],
                    [
                        'nama_tim' => $inv->project->title ?? 'Tim Proyek',
                        'deskripsi' => 'Tim proyek',
                        'jumlah_anggota' => 0,
                        'status' => 'aktif'
                    ]
                );
                $team->jumlah_anggota = $acceptedCount;
                $team->save();
            });

            try {
                $inv->load(['project.owner', 'student.user', 'student.profile']);
                NotificationService::notifyInvitationStatusUpdated($inv, 'diterima');
            } catch (\Throwable $e) {
                \Illuminate\Support\Facades\Log::warning('Gagal notifikasi web accept invite: ' . $e->getMessage());
            }

            $this->showToast("Undangan untuk '{$inv->project->title}' berhasil diterima! Anda telah bergabung ke tim.");
        }
    }

    public function openDeclineInvModal(string $invitationId)
    {
        $this->declineInvModalId = $invitationId;
        $this->declineInvReason = 'Jadwal kuliah dan beban tugas PJBL saat ini sudah penuh.';
    }

    public function submitDeclineInvitation()
    {
        if ($this->declineInvModalId) {
            $inv = JoinRequest::where('jenis_pengajuan', 'undangan')->find($this->declineInvModalId);
            if ($inv) {
                $inv->update([
                    'status' => 'ditolak',
                    'deskripsi' => trim(($inv->deskripsi ? $inv->deskripsi . "\n\n" : '') . 'Alasan penolakan: ' . $this->declineInvReason),
                ]);

                try {
                    $inv->load(['project.owner', 'student.user', 'student.profile']);
                    NotificationService::notifyInvitationStatusUpdated($inv, 'ditolak', $this->declineInvReason);
                } catch (\Throwable $e) {
                    \Illuminate\Support\Facades\Log::warning('Gagal notifikasi web reject invite: ' . $e->getMessage());
                }

                $this->showToast("Tawaran undangan proyek telah ditolak.");
            }
            $this->declineInvModalId = null;
            $this->closeAllModals();
        }
    }

    public function markNotificationAsRead(int|string $notificationId)
    {
        $notif = Notification::find($notificationId);
        if ($notif && (int) $notif->user_id === (int) $this->currentStudentId) {
            $notif->markAsRead();

            // Jika ada target tab di data, arahkan ke tab tersebut
            $targetTab = $notif->data['target_tab'] ?? null;
            if ($targetTab && in_array($targetTab, ['join-requests', 'invitations', 'my-projects', 'competitions', 'chat', 'recommendations', 'discovery', 'home'])) {
                $this->setTab($targetTab);
            }
        }
    }

    public function cancelInvitation(string $invitationId)
    {
        $inv = JoinRequest::where('jenis_pengajuan', 'undangan')->find($invitationId);
        if ($inv) {
            $inv->delete();
            $this->showToast('Undangan berhasil ditarik/dibatalkan.');
        }
    }

    // SAW Weight Presets
    public function setSawPreset(string $preset)
    {
        $rawLower = strtolower(trim($preset));
        if ($rawLower === 'kustom' || $rawLower === 'custom') {
            $this->sawWeightPreset = 'Kustom';
            if (empty($this->customSawWeights)) {
                $this->customSawWeights = SawCalculationService::getPresetWeights('Standar Berimbang');
            }
            $this->showToast("Mode filter 'Custom SAW' aktif. Geser slider bobot sesuai kebutuhan.");
            return;
        }

        $normalized = SawCalculationService::normalizePresetName($preset);
        $this->sawWeightPreset = $normalized;
        $this->customSawWeights = SawCalculationService::getPresetWeights($normalized);

        if (!empty($this->sawProjectId)) {
            $proj = Project::find($this->sawProjectId);
            if ($proj && (int) $proj->pembuat_id === (int) auth()->id()) {
                $proj->update(['preset_rekomendasi' => $normalized]);
                Cache::increment("saw_project_ver_{$proj->id}");
            }
        }

        $this->showToast("Preset bobot '{$normalized}' diterapkan!");
    }

    public function toggleSawWeightLock(string $key)
    {
        $allKeys = ['skill_match', 'study_program_match', 'availability', 'experience', 'gpa'];
        if (!in_array($key, $allKeys, true)) {
            return;
        }
        if (in_array($key, $this->lockedSawWeights, true)) {
            $this->lockedSawWeights = array_values(array_diff($this->lockedSawWeights, [$key]));
        } else {
            $this->lockedSawWeights[] = $key;
        }
    }

    public function toggleFormWeightLock(string $key)
    {
        $allKeys = ['skill_match', 'study_program_match', 'availability', 'experience', 'gpa'];
        if (!in_array($key, $allKeys, true)) {
            return;
        }
        if (in_array($key, $this->lockedFormWeights, true)) {
            $this->lockedFormWeights = array_values(array_diff($this->lockedFormWeights, [$key]));
        } else {
            $this->lockedFormWeights[] = $key;
        }
    }

    public function updateCustomSawWeight(string $key, int $percent)
    {
        if (in_array($key, $this->lockedSawWeights, true)) {
            return;
        }
        if (empty($this->customSawWeights)) {
            $this->customSawWeights = SawCalculationService::getPresetWeights('Standar Berimbang');
        }
        $rebalanced = $this->rebalanceSawWeights($this->customSawWeights, $key, $percent, $this->lockedSawWeights);
        if ($rebalanced !== null) {
            $this->sawWeightPreset = 'Kustom';
            $this->customSawWeights = $rebalanced;
        }
    }

    public function updateFormCustomWeight(string $key, int $percent)
    {
        if (in_array($key, $this->lockedFormWeights, true)) {
            return;
        }
        if (empty($this->formCriteriaWeights)) {
            $this->formCriteriaWeights = SawCalculationService::getPresetWeights('Standar Berimbang');
        }
        $rebalanced = $this->rebalanceSawWeights($this->formCriteriaWeights, $key, $percent, $this->lockedFormWeights);
        if ($rebalanced !== null) {
            $this->formPreset = 'Custom';
            $this->formCriteriaWeights = $rebalanced;
        }
    }

    private function rebalanceSawWeights(array $currentWeights, string $key, int $percent, array $lockedKeys = []): ?array
    {
        $allKeys = ['skill_match', 'study_program_match', 'availability', 'experience', 'gpa'];
        if (!in_array($key, $allKeys, true)) {
            return null;
        }

        $lockedOtherKeys = array_values(array_filter($allKeys, fn ($k) => $k !== $key && in_array($k, $lockedKeys, true)));
        $unlockedOtherKeys = array_values(array_filter($allKeys, fn ($k) => $k !== $key && !in_array($k, $lockedKeys, true)));

        $allocatedUnits = [];
        $lockedOtherUnitsSum = 0;
        foreach ($lockedOtherKeys as $k) {
            $u = max(0, min(20, (int) round(((float) ($currentWeights[$k] ?? 0.0) * 100) / 5)));
            $allocatedUnits[$k] = $u;
            $lockedOtherUnitsSum += $u;
        }

        $maxAvailableForChanged = max(0, 20 - $lockedOtherUnitsSum);
        if (empty($unlockedOtherKeys)) {
            // Semua kriteria lain terkunci, nilai kriteria ini harus sama dengan sisa agar total tetap 100%
            $newUnits = $maxAvailableForChanged;
        } else {
            $newUnits = max(0, min($maxAvailableForChanged, (int) round($percent / 5)));
        }

        $allocatedUnits[$key] = $newUnits;
        $remainingUnits = max(0, $maxAvailableForChanged - $newUnits);

        $currentOtherUnits = [];
        $currentOtherUnitsSum = 0;
        foreach ($unlockedOtherKeys as $k) {
            $u = max(0, min(20, (int) round(((float) ($currentWeights[$k] ?? 0.0) * 100) / 5)));
            $currentOtherUnits[$k] = $u;
            $currentOtherUnitsSum += $u;
        }

        if (!empty($unlockedOtherKeys)) {
            if ($remainingUnits <= 0) {
                foreach ($unlockedOtherKeys as $k) {
                    $allocatedUnits[$k] = 0;
                }
            } elseif ($currentOtherUnitsSum === 0) {
                $base = intdiv($remainingUnits, count($unlockedOtherKeys));
                $rem = $remainingUnits % count($unlockedOtherKeys);
                foreach ($unlockedOtherKeys as $idx => $k) {
                    $allocatedUnits[$k] = $base + ($idx < $rem ? 1 : 0);
                }
            } else {
                $sumAllocated = 0;
                $largestKey = null;
                $maxVal = -1;

                foreach ($unlockedOtherKeys as $k) {
                    $oldU = $currentOtherUnits[$k];
                    $scaled = (int) round(($oldU * $remainingUnits) / $currentOtherUnitsSum);
                    $allocatedUnits[$k] = $scaled;
                    $sumAllocated += $scaled;
                    if ($scaled > $maxVal) {
                        $maxVal = $scaled;
                        $largestKey = $k;
                    }
                }

                $diff = $remainingUnits - $sumAllocated;
                if ($diff > 0 && $largestKey !== null) {
                    $allocatedUnits[$largestKey] = min(20, $allocatedUnits[$largestKey] + $diff);
                } elseif ($diff < 0) {
                    $toDeduct = -$diff;
                    $sortedKeys = $unlockedOtherKeys;
                    usort($sortedKeys, fn ($a, $b) => $allocatedUnits[$b] <=> $allocatedUnits[$a]);
                    foreach ($sortedKeys as $k) {
                        if ($toDeduct <= 0) {
                            break;
                        }
                        $cur = $allocatedUnits[$k];
                        $deduct = min($cur, $toDeduct);
                        $allocatedUnits[$k] = $cur - $deduct;
                        $toDeduct -= $deduct;
                    }
                }
            }
        }

        $newWeights = [];
        foreach ($allKeys as $k) {
            $newWeights[$k] = round((($allocatedUnits[$k] ?? 0) * 5) / 100.0, 2);
        }

        return $newWeights;
    }

    public function updatedSawProjectId($value)
    {
        $proj = Project::with('projectCriteria.criterion')->find($value);
        if ($proj) {
            $rawPreset = strtolower(trim((string) ($proj->preset_rekomendasi ?? '')));
            if (in_array($rawPreset, ['custom', 'kustom'], true)) {
                $this->sawWeightPreset = 'Kustom';
                $loaded = $this->extractFiveSawWeights($proj);
                $this->customSawWeights = $loaded ?: SawCalculationService::getPresetWeights('Standar Berimbang');
            } else {
                $normalized = SawCalculationService::normalizePresetName($proj->preset_rekomendasi ?? 'Standar Berimbang');
                $this->sawWeightPreset = $normalized;
                $this->customSawWeights = SawCalculationService::getPresetWeights($normalized);
            }
        }
    }

    public function updatedFormPreset($value)
    {
        $rawLower = strtolower(trim((string) $value));
        if (in_array($rawLower, ['custom', 'kustom'], true)) {
            $this->formPreset = 'Custom';
            if (empty($this->formCriteriaWeights)) {
                $this->formCriteriaWeights = SawCalculationService::getPresetWeights('Standar Berimbang');
            }
            return;
        }
        $this->formPreset = SawCalculationService::normalizePresetName($value);
        $this->formCriteriaWeights = SawCalculationService::getPresetWeights($this->formPreset);
    }

    private function extractFiveSawWeights(Project $proj): array
    {
        $raw = $proj->criteria_weights ?? [];
        if (empty($raw)) {
            return [];
        }
        $defaults = SawCalculationService::getPresetWeights('Standar Berimbang');
        $mapped = [];
        foreach (array_keys($defaults) as $k) {
            if (isset($raw[$k])) {
                $mapped[$k] = (float) $raw[$k];
            }
        }
        return count($mapped) === 5 ? $mapped : [];
    }

    // Saw Breakdown Modal
    public function openSawBreakdown(string $studentId, string $projectId)
    {
        $this->breakdownCandidateId = $studentId;
        $this->breakdownProjectId = $projectId;
    }

    public function closeSawBreakdown()
    {
        $this->breakdownCandidateId = null;
        $this->breakdownProjectId = null;
    }

    // Candidate Detail Modal
    public function openCandidateDetail(string $id)
    {
        $this->selectedCandidateId = $id;
    }

    public function removePosterImage(): void
    {
        $this->formPosterFile = null;
        $this->formPosterUrl = '';
    }

    public function toggleTargetProgram(string $prodi): void
    {
        $prodi = strtoupper(trim($prodi));
        $validProdis = ['TRPL', 'TRI', 'TRE', 'MI'];
        if (!in_array($prodi, $validProdis, true)) {
            return;
        }

        if (in_array($prodi, $this->formTargetPrograms, true)) {
            // Minimal 1 prodi harus terpilih
            if (count($this->formTargetPrograms) > 1) {
                $this->formTargetPrograms = array_values(array_filter($this->formTargetPrograms, fn($p) => $p !== $prodi));
            } else {
                $this->showToast('Minimal 1 Program Studi harus dipilih.', 'warning');
            }
        } else {
            // Maksimal 4 prodi
            if (count($this->formTargetPrograms) < 4) {
                $this->formTargetPrograms[] = $prodi;
            }
        }

        $this->formProdi = implode(', ', $this->formTargetPrograms);
    }

    // Project Form (Create / Edit)
    public function openProjectForm(?string $id = null)
    {
        $curr = Student::find($this->currentStudentId);
        if ($id) {
            $proj = Project::find($id);
            if ($proj) {
                $this->editingProjectId = $proj->id;
                $this->formTitle = $proj->title;
                $this->formDescription = $proj->description;
                $this->formCategory = (string) ($proj->category ?? '');
                $this->formMemberSlots = $proj->member_slots;
                $this->formDeadline = $proj->deadline ?: date('Y-m-d', strtotime('+30 days'));
                $this->formPosterUrl = $proj->poster_url ?: '';
                $this->formPosterFile = null;
                $this->formRequiredSkillsInput = implode(', ', $proj->required_skills ?: []);
                $this->formProdi = $proj->jurusan ?: ($proj->prodi ?: 'TRPL');
                $targetProgs = $proj->target_programs;
                if (!empty($targetProgs)) {
                    $this->formTargetPrograms = $targetProgs;
                } elseif (!empty($this->formProdi)) {
                    $this->formTargetPrograms = array_values(array_unique(array_filter(array_map('trim', explode(',', $this->formProdi)))));
                } else {
                    $this->formTargetPrograms = ['TRPL'];
                }
                $this->formTargetCohorts = $proj->target_cohorts ?: ($curr?->cohort ? [$curr->cohort] : [2022]);
                $rawPreset = strtolower(trim((string) ($proj->preset_rekomendasi ?? '')));
                if (in_array($rawPreset, ['custom', 'kustom'], true)) {
                    $this->formPreset = 'Custom';
                    $loaded = $this->extractFiveSawWeights($proj);
                    $this->formCriteriaWeights = $loaded ?: SawCalculationService::getPresetWeights('Standar Berimbang');
                } else {
                    $this->formPreset = SawCalculationService::normalizePresetName($proj->preset_rekomendasi ?? 'Standar Berimbang');
                    $this->formCriteriaWeights = SawCalculationService::getPresetWeights($this->formPreset);
                }
            }
        } else {
            $this->editingProjectId = null;
            $this->formTitle = '';
            $this->formDescription = '';
            $this->formCategory = 'IoT & Lingkungan';
            $this->formProdi = $curr?->jurusan ?: ($curr?->prodi ?: 'TRPL');
            $this->formMemberSlots = 4;
            $this->formDeadline = date('Y-m-d', strtotime('+30 days'));
            $this->formPosterUrl = '';
            $this->formPosterFile = null;
            $this->formRequiredSkillsInput = 'Flutter, UI/UX, Backend API';
            $this->formTargetPrograms = [$this->formProdi];
            $this->formTargetCohorts = $curr?->cohort ? [$curr->cohort] : [2022];
            $this->formPreset = 'Standar Berimbang';
            $this->formCriteriaWeights = SawCalculationService::getPresetWeights('Standar Berimbang');
        }
        $this->isProjectFormOpen = true;
    }

    public function submitProjectForm()
    {
        $curr = Student::find($this->currentStudentId);
        if (!$curr) {
            $this->showToast('Data mahasiswa belum tersedia di database.', 'warning');
            return;
        }

        // Validasi Target Program Studi (1 - 4 prodi)
        $validProdis = ['TRPL', 'TRI', 'TRE', 'MI'];
        $cleanPrograms = array_values(array_intersect($validProdis, array_map('strtoupper', $this->formTargetPrograms)));
        if (empty($cleanPrograms)) {
            $this->showToast('Pilih minimal 1 Program Studi target proyek.', 'warning');
            return;
        }
        $this->formTargetPrograms = $cleanPrograms;
        $this->formProdi = implode(', ', $this->formTargetPrograms);

        $skills = array_filter(array_map('trim', explode(',', $this->formRequiredSkillsInput)));
        $trimmedCategory = trim($this->formCategory ?? '');
        $categoryId = null;
        if ($trimmedCategory !== '') {
            $category = Category::firstOrCreate(['nama_kategori' => $trimmedCategory]);
            $categoryId = $category->id;
        }
        $targetSlots = max(1, (int) ($this->formMemberSlots ?: 4));

        $isCustomPreset = in_array(strtolower(trim($this->formPreset)), ['custom', 'kustom'], true);
        if ($isCustomPreset) {
            $presetNorm = 'Custom';
        } else {
            $presetNorm = SawCalculationService::normalizePresetName($this->formPreset);
            if (!in_array($presetNorm, ['Standar Berimbang', 'Fokus Akademik', 'Fokus Portofolio', 'Fokus Keahlian'])) {
                $presetNorm = 'Standar Berimbang';
            }
        }

        // Upload berkas poster proyek jika pengguna mengunggah gambar baru
        $savedPosterPath = $this->formPosterUrl ?: null;
        if ($this->formPosterFile) {
            $this->validate([
                'formPosterFile' => 'image|mimes:jpeg,png,jpg,webp|max:5120',
            ], [
                'formPosterFile.image' => 'File harus berupa gambar.',
                'formPosterFile.mimes' => 'Format gambar yang diperbolehkan: JPG, JPEG, PNG, WEBP.',
                'formPosterFile.max' => 'Ukuran gambar maksimal 5 MB.',
            ]);

            $destDir = public_path('uploads/project-posters');
            File::ensureDirectoryExists($destDir, 0755, true);
            $ext = strtolower($this->formPosterFile->getClientOriginalExtension() ?: 'jpg');
            $filename = 'poster_' . time() . '_' . Str::random(8) . '.' . $ext;
            $targetFullPath = $destDir . DIRECTORY_SEPARATOR . $filename;
            $sourcePath = $this->formPosterFile->getRealPath();

            if ($sourcePath && file_exists($sourcePath)) {
                if (!@copy($sourcePath, $targetFullPath)) {
                    $streamIn = fopen($sourcePath, 'rb');
                    $streamOut = fopen($targetFullPath, 'wb');
                    if ($streamIn && $streamOut) {
                        stream_copy_to_stream($streamIn, $streamOut);
                        fclose($streamIn);
                        fclose($streamOut);
                    }
                }
            }
            @chmod($targetFullPath, 0644);
            $savedPosterPath = 'uploads/project-posters/' . $filename;
        }

        if ($this->editingProjectId) {
            $proj = Project::find($this->editingProjectId);
            if ($proj) {
                DB::transaction(function () use ($proj, $categoryId, $skills, $targetSlots, $presetNorm, $savedPosterPath) {
                    $updateData = [
                        'nama_proyek' => $this->formTitle,
                        'deskripsi' => $this->formDescription,
                        'kategori_id' => $categoryId,
                    ];
                    if (Schema::hasColumn('proyek', 'member_slots')) {
                        $updateData['member_slots'] = $targetSlots;
                    }
                    if (Schema::hasColumn('proyek', 'jurusan')) {
                        $updateData['jurusan'] = $this->formProdi;
                    }
                    if (Schema::hasColumn('proyek', 'preset_rekomendasi')) {
                        $updateData['preset_rekomendasi'] = $presetNorm;
                    }
                    if (Schema::hasColumn('proyek', 'poster_url')) {
                        $oldPoster = $proj->poster_url;
                        $updateData['poster_url'] = $savedPosterPath;
                        if (!empty($oldPoster) && $savedPosterPath !== $oldPoster && !str_starts_with($oldPoster, 'http') && str_contains($oldPoster, 'uploads/project-posters/')) {
                            $oldFile = public_path($oldPoster);
                            if (file_exists($oldFile)) {
                                @unlink($oldFile);
                            }
                        }
                    }
                    $proj->update($updateData);

                    MemberCriteria::where('proyek_id', $proj->id)->delete();
                    $this->saveMemberCriteriaSlots($proj->id, $skills, $targetSlots);
                    $this->saveCustomProjectCriteria($proj->id, $presetNorm);
                });
                Cache::increment("saw_project_ver_{$proj->id}");
                $this->showToast("Proyek '{$this->formTitle}' berhasil diperbarui!");
            }
        } else {
            DB::transaction(function () use ($curr, $categoryId, $skills, $targetSlots, $presetNorm, $savedPosterPath) {
                $createData = [
                    'pembuat_id' => $curr->id,
                    'kategori_id' => $categoryId,
                    'nama_proyek' => $this->formTitle,
                    'deskripsi' => $this->formDescription,
                    'status' => 'aktif',
                ];
                if (Schema::hasColumn('proyek', 'member_slots')) {
                    $createData['member_slots'] = $targetSlots;
                }
                if (Schema::hasColumn('proyek', 'jurusan')) {
                    $createData['jurusan'] = $this->formProdi;
                }
                if (Schema::hasColumn('proyek', 'preset_rekomendasi')) {
                    $createData['preset_rekomendasi'] = $presetNorm;
                }
                if (Schema::hasColumn('proyek', 'poster_url')) {
                    $createData['poster_url'] = $savedPosterPath;
                }
                $project = Project::create($createData);

                $this->saveMemberCriteriaSlots($project->id, $skills, $targetSlots);
                $this->saveCustomProjectCriteria($project->id, $presetNorm);

                ProjectMember::create([
                    'proyek_id' => $project->id,
                    'nama_tim' => $this->formTitle,
                    'deskripsi' => 'Tim proyek',
                    'jumlah_anggota' => 0,
                    'status' => 'aktif',
                ]);

                try {
                    NotificationService::notifyAdminProjectCreated($project);
                } catch (\Throwable $e) {
                    \Illuminate\Support\Facades\Log::warning('Gagal notifikasi admin project created: ' . $e->getMessage());
                }
            });

            $this->showToast("Proyek baru '{$this->formTitle}' berhasil diinisiasi!");
        }

        $this->closeAllModals();
        $this->activeTab = 'my-projects';
    }

    protected function saveCustomProjectCriteria(int $projectId, string $presetNorm): void
    {
        if (!Schema::hasTable('kriteria_proyek') || !Schema::hasTable('kriteria')) {
            return;
        }
        ProjectCriteria::where('proyek_id', $projectId)->delete();
        if ($presetNorm !== 'Custom') {
            return;
        }
        $weights = !empty($this->formCriteriaWeights)
            ? $this->formCriteriaWeights
            : SawCalculationService::getPresetWeights('Standar Berimbang');
        foreach ($weights as $key => $val) {
            $crit = Criterion::firstOrCreate(
                ['nama_kriteria' => $key],
                ['bobot_default' => (float) $val, 'tipe' => 'benefit']
            );
            ProjectCriteria::create([
                'proyek_id' => $projectId,
                'kriteria_id' => $crit->id,
                'bobot' => (float) $val,
            ]);
        }
    }

    protected function saveMemberCriteriaSlots(int $projectId, array $skills, int $targetSlots): void
    {
        $skills = array_values(array_filter(array_map('trim', $skills)));
        if (empty($skills)) {
            MemberCriteria::create([
                'proyek_id' => $projectId,
                'keahlian' => 'Anggota Tim',
                'jumlah_anggota' => max(1, $targetSlots),
            ]);
            return;
        }

        $numSkills = count($skills);
        $totalSlots = max($targetSlots, $numSkills);
        $baseSlots = intdiv($totalSlots, $numSkills);
        $remainder = $totalSlots % $numSkills;

        foreach ($skills as $index => $skill) {
            $slots = $baseSlots + ($index < $remainder ? 1 : 0);
            MemberCriteria::create([
                'proyek_id' => $projectId,
                'keahlian' => $skill,
                'jumlah_anggota' => $slots,
            ]);
        }
    }

    public function toggleCloseProject(string $id)
    {
        $proj = Project::find($id);
        if ($proj) {
            $newStatus = $proj->status === 'open' ? 'completed' : 'open';
            $proj->update(['status' => $newStatus]);
            $msg = $newStatus === 'completed' ? 'Proyek ditutup / selesai' : 'Proyek dibuka kembali untuk lamaran baru';
            $this->showToast($msg);
        }
    }

    public function deleteProject(string $id)
    {
        $proj = Project::find($id);
        if ($proj) {
            $title = $proj->title;
            DB::transaction(function () use ($proj) {
                JoinRequest::where('proyek_id', $proj->id)->delete();
                ProjectRecommendation::where('proyek_id', $proj->id)->delete();
                MatchingResult::where('proyek_id', $proj->id)->delete();
                ProjectCriteria::where('proyek_id', $proj->id)->delete();
                MemberCriteria::where('proyek_id', $proj->id)->delete();
                ProjectMember::where('proyek_id', $proj->id)->delete();
                $proj->delete();
            });
            $this->showToast("Proyek '{$title}' berhasil dihapus.");
        }
        $this->closeAllModals();
    }

    // Profile Edit
    public function openEditProfileModal()
    {
        $curr = Student::with(['user', 'profile'])->find($this->currentStudentId);
        if ($curr) {
            $this->editBio = $curr->bio ?? '';
            $rawProdi = $curr->prodi ?: ($curr->jurusan ?: 'TRPL');
            $upperProdi = strtoupper(trim((string) $rawProdi));
            $this->editProdi = in_array($upperProdi, ['TRPL', 'TRI', 'TRE', 'MI']) ? $upperProdi : 'TRPL';
            $this->editSkills = is_array($curr->skills) ? $curr->skills : array_values(array_filter(array_map('trim', explode(',', $curr->skills ?? ''))));
            $this->editSkillsInput = implode(', ', $this->editSkills);
            $this->editAvailability = strtolower($curr->availability ?? 'tersedia');
            $this->editGpa = number_format((float) ($curr->gpa ?? 3.50), 2, '.', '');
            $this->editLinksInput = implode(', ', $curr->portfolio_links ?? []);
        }
        $this->editAvatarFile = null;
        $this->editPortfolioFile = null;
        $this->editPortfolioTitle = '';
        $this->editPortfolioDesc = '';
        $this->editPortfolioLink = '';
        $this->isEditProfileModalOpen = true;
    }

    public function toggleEditSkill(string $skill): void
    {
        if (in_array($skill, $this->editSkills)) {
            $this->editSkills = array_values(array_diff($this->editSkills, [$skill]));
        } else {
            $this->editSkills[] = $skill;
        }
        $this->editSkillsInput = implode(', ', $this->editSkills);
    }

    public function removeEditSkill(string $skill): void
    {
        $this->editSkills = array_values(array_diff($this->editSkills, [$skill]));
        $this->editSkillsInput = implode(', ', $this->editSkills);
    }

    /**
     * Menyimpan berkas unggahan (Livewire TemporaryUploadedFile atau UploadedFile)
     * ke direktori tujuan secara aman dengan copy stream tanpa batasan move_uploaded_file().
     */
    protected function saveUploadedFile($file, string $destinationDir, string $targetFilename): string
    {
        File::ensureDirectoryExists($destinationDir, 0755, true);

        if (!is_writable($destinationDir)) {
            throw new \RuntimeException("Direktori penyimpanan [{$destinationDir}] tidak dapat ditulisi (not writable).");
        }

        $targetFullPath = rtrim($destinationDir, '/\\') . DIRECTORY_SEPARATOR . $targetFilename;

        $sourcePath = null;
        if (method_exists($file, 'getRealPath') && !empty($file->getRealPath())) {
            $sourcePath = $file->getRealPath();
        } elseif (method_exists($file, 'getPathname') && !empty($file->getPathname())) {
            $sourcePath = $file->getPathname();
        }

        if ($sourcePath && file_exists($sourcePath)) {
            if (!@copy($sourcePath, $targetFullPath)) {
                $streamIn = fopen($sourcePath, 'rb');
                $streamOut = fopen($targetFullPath, 'wb');
                if (!$streamIn || !$streamOut) {
                    throw new \RuntimeException("Gagal menyalin berkas ke lokasi tujuan [{$targetFullPath}].");
                }
                stream_copy_to_stream($streamIn, $streamOut);
                fclose($streamIn);
                fclose($streamOut);
            }
        } else {
            throw new \RuntimeException("Berkas sementara tidak ditemukan di server.");
        }

        if (!file_exists($targetFullPath) || filesize($targetFullPath) === 0) {
            throw new \RuntimeException("Gagal memverifikasi berkas yang telah disimpan.");
        }

        @chmod($targetFullPath, 0644);

        return $targetFullPath;
    }

    public function submitEditProfile()
    {
        // 1. Validasi berkas dan nilai IPK
        $this->validate([
            'editAvatarFile' => 'nullable|image|mimes:jpeg,png,jpg,webp|max:5120',
            'editPortfolioFile' => 'nullable|file|mimes:pdf,docx,doc,zip,jpg,jpeg,png|max:10240',
            'editGpa' => 'nullable|numeric|min:0.00|max:4.00',
        ], [
            'editAvatarFile.image' => 'Berkas foto profil harus berupa file gambar valid.',
            'editAvatarFile.mimes' => 'Format foto profil yang diizinkan adalah JPG, JPEG, PNG, atau WEBP.',
            'editAvatarFile.max' => 'Ukuran foto profil tidak boleh melebihi 5 MB.',
            'editPortfolioFile.file' => 'Berkas portofolio tidak valid.',
            'editPortfolioFile.mimes' => 'Format berkas portofolio harus PDF, DOCX, DOC, ZIP, JPG, JPEG, atau PNG.',
            'editPortfolioFile.max' => 'Ukuran berkas portofolio tidak boleh melebihi 10 MB.',
            'editGpa.numeric' => 'Nilai IPK harus berupa angka numerik.',
            'editGpa.min' => 'Nilai IPK minimal adalah 0.00.',
            'editGpa.max' => 'Nilai IPK maksimal adalah 4.00.',
        ]);

        $curr = Student::find($this->currentStudentId);
        if (!$curr) {
            $this->showToast('Data mahasiswa tidak ditemukan.', 'error');
            $this->isEditProfileModalOpen = false;
            return;
        }

        $userId = (int) $curr->id;
        $user = DB::table('users')->where('id', $userId)->first();
        $oldAvatar = $user ? $user->foto_profil : null;

        $newAvatarRelativePath = null;
        $newAvatarFullPath = null;
        $newPortfolioFullPath = null;

        try {
            // 2. Upload Avatar jika ada
            if ($this->editAvatarFile) {
                $ext = strtolower($this->editAvatarFile->getClientOriginalExtension() ?: 'jpg');
                $filename = 'avatar_' . $userId . '_' . time() . '_' . Str::random(6) . '.' . $ext;
                $destination = public_path('uploads/avatars');

                $newAvatarFullPath = $this->saveUploadedFile($this->editAvatarFile, $destination, $filename);
                $newAvatarRelativePath = 'uploads/avatars/' . $filename;
            }

            // 3. Upload Portofolio jika ada
            $portfolioItems = $curr->portfolio_items ?? [];
            if ($this->editPortfolioFile) {
                $origName = $this->editPortfolioFile->getClientOriginalName();
                $safeName = preg_replace('/[^a-zA-Z0-9._-]/', '', $origName);
                if (empty($safeName)) {
                    $safeName = 'dokumen.' . ($this->editPortfolioFile->getClientOriginalExtension() ?: 'pdf');
                }
                $filename = 'porto_' . $userId . '_' . time() . '_' . Str::random(6) . '_' . $safeName;
                $destination = public_path('uploads/portfolios');

                $newPortfolioFullPath = $this->saveUploadedFile($this->editPortfolioFile, $destination, $filename);
                $publicUrl = url('uploads/portfolios/' . $filename);

                $portfolioItems[] = [
                    'id' => 'porto-' . uniqid(),
                    'title' => $this->editPortfolioTitle ?: $origName,
                    'link' => $publicUrl,
                    'file_name' => $safeName,
                    'file_url' => $publicUrl,
                    'type' => 'file',
                    'description' => $this->editPortfolioDesc ?: 'Berkas portofolio mahasiswa',
                    'uploaded_at' => now()->toIso8601String(),
                    'verification_status' => 'menunggu',
                    'status' => 'menunggu',
                    'reviewer_notes' => null,
                    'verified_at' => null,
                    'verified_by' => null,
                ];
            } elseif (!empty(trim($this->editPortfolioLink))) {
                $linkUrl = trim($this->editPortfolioLink);
                $portfolioItems[] = [
                    'id' => 'porto-' . uniqid(),
                    'title' => $this->editPortfolioTitle ?: 'Portofolio Tautan',
                    'link' => $linkUrl,
                    'file_url' => $linkUrl,
                    'type' => 'link',
                    'description' => $this->editPortfolioDesc ?: 'Tautan proyek eksternal',
                    'uploaded_at' => now()->toIso8601String(),
                    'verification_status' => 'menunggu',
                    'status' => 'menunggu',
                    'reviewer_notes' => null,
                    'verified_at' => null,
                    'verified_by' => null,
                ];
            }

            // 4. Olah data prodi, keahlian, IPK, ketersediaan, tautan
            $skills = !empty($this->editSkills)
                ? $this->editSkills
                : array_filter(array_map('trim', explode(',', $this->editSkillsInput)));
            $skills = array_values(array_unique($skills));
            $links = array_filter(array_map('trim', explode(',', $this->editLinksInput)));
            $avail = in_array(strtolower($this->editAvailability), ['tersedia', 'terbatas', 'sibuk'])
                ? strtolower($this->editAvailability)
                : 'tersedia';
            $ipkVal = round(max(0.00, min(4.00, (float) ($this->editGpa ?: 3.50))), 2);

            $profil = DB::table('profil')->where('user_id', $userId)->first();
            $extra = [];
            if ($profil && !empty($profil->pengalaman)) {
                $dec = json_decode($profil->pengalaman, true);
                if (is_array($dec)) $extra = $dec;
            }
            $extra['ketersediaan'] = $avail;
            $extra['ipk'] = $ipkVal;
            $extra['tautan'] = implode(', ', $links);

            $updateData = [
                'bio' => $this->editBio,
                'keahlian' => implode(', ', $skills),
                'portofolio' => json_encode($portfolioItems),
                'pengalaman' => json_encode($extra),
            ];
            if (Schema::hasColumn('profil', 'ketersediaan')) $updateData['ketersediaan'] = $avail;
            if (Schema::hasColumn('profil', 'ipk')) $updateData['ipk'] = $ipkVal;
            if (Schema::hasColumn('profil', 'tautan')) $updateData['tautan'] = implode(', ', $links);

            DB::transaction(function () use ($userId, $newAvatarRelativePath, $profil, $updateData) {
                if ($newAvatarRelativePath !== null) {
                    DB::table('users')->where('id', $userId)->update(['foto_profil' => $newAvatarRelativePath]);
                }

                if (!empty($this->editProdi)) {
                    DB::table('mahasiswa')->where('id', $userId)->update(['jurusan' => $this->editProdi]);
                }

                if ($profil) {
                    DB::table('profil')->where('user_id', $userId)->update($updateData);
                } else {
                    $updateData['user_id'] = $userId;
                    DB::table('profil')->insert($updateData);
                }
            });

            Cache::increment('saw_global_ver');

            // Notifikasi ke Admin jika ada portofolio baru yang diunggah
            if ($this->editPortfolioFile || !empty(trim($this->editPortfolioLink))) {
                try {
                    $itemTitle = $this->editPortfolioTitle ?: ($this->editPortfolioFile ? $this->editPortfolioFile->getClientOriginalName() : 'Tautan Portofolio');
                    NotificationService::notifyAdminPortfolioSubmitted((int) $curr->id, (string) $curr->name, (string) $itemTitle);
                } catch (\Throwable $e) {
                    \Illuminate\Support\Facades\Log::warning('Gagal notifikasi admin portfolio: ' . $e->getMessage());
                }
            }

            // 5. Hapus avatar lama hanya jika berhasil disimpan dan berbeda
            if ($newAvatarRelativePath !== null && !empty($oldAvatar) && !str_starts_with($oldAvatar, 'http') && str_contains($oldAvatar, 'uploads/avatars/')) {
                $oldFile = public_path($oldAvatar);
                if (file_exists($oldFile) && $oldFile !== $newAvatarFullPath) {
                    @unlink($oldFile);
                }
            }

            // Reset input file
            $this->editAvatarFile = null;
            $this->editPortfolioFile = null;
            $this->editPortfolioTitle = '';
            $this->editPortfolioDesc = '';
            $this->editPortfolioLink = '';

            $this->showToast('Profil mahasiswa berhasil diperbarui!');
            $this->isEditProfileModalOpen = false;
        } catch (\Illuminate\Validation\ValidationException $ve) {
            throw $ve;
        } catch (\Throwable $e) {
            // Bersihkan file baru jika database gagal (mencegah orphan files)
            if ($newAvatarFullPath && file_exists($newAvatarFullPath)) {
                @unlink($newAvatarFullPath);
            }
            if ($newPortfolioFullPath && file_exists($newPortfolioFullPath)) {
                @unlink($newPortfolioFullPath);
            }

            $this->showToast('Gagal menyimpan profil: ' . $e->getMessage(), 'error');
        }
    }

    public function deletePortfolioItem(string $itemId)
    {
        $userId = (int) ($this->currentStudentId ?: auth()->id());
        $profil = DB::table('profil')->where('user_id', $userId)->first();
        if ($profil && !empty($profil->portofolio)) {
            $items = json_decode($profil->portofolio, true);
            if (is_array($items)) {
                $filtered = [];
                foreach ($items as $it) {
                    if (($it['id'] ?? '') === $itemId) {
                        if (!empty($it['link']) && str_contains($it['link'], 'uploads/portfolios/')) {
                            $parts = explode('uploads/portfolios/', $it['link']);
                            $filePath = public_path('uploads/portfolios/' . end($parts));
                            if (file_exists($filePath)) @unlink($filePath);
                        }
                    } else {
                        $filtered[] = $it;
                    }
                }
                DB::table('profil')->where('user_id', $userId)->update(['portofolio' => json_encode(array_values($filtered))]);
                Cache::increment('saw_global_ver');
                $this->showToast('Portofolio berhasil dihapus.');
            }
        }
    }

    public function openCertificateModal(string $itemId)
    {
        $curr = Student::find($this->currentStudentId);
        $items = $curr->portfolio_items ?? [];
        foreach ($items as $item) {
            if ($item['id'] === $itemId) {
                $this->selectedCertificateItem = $item;
                break;
            }
        }
    }

    // Bookmarks & Reminders & Sharing
    public function shareProject(string $projectId)
    {
        $this->showToast('Tautan lowongan proyek disalin ke clipboard!');
    }

    public function toggleProjectBookmark(string $projectId)
    {
        $userId = (int) ($this->currentStudentId ?: auth()->id());
        if (!$userId) return;

        if (Schema::hasTable('student_bookmarks')) {
            $existing = DB::table('student_bookmarks')
                ->where('user_id', $userId)
                ->where('proyek_id', (int) $projectId)
                ->first();

            if ($existing) {
                DB::table('student_bookmarks')->where('id', $existing->id)->delete();
                $this->showToast('Proyek dihapus dari simpanan.');
            } else {
                DB::table('student_bookmarks')->insert([
                    'user_id' => $userId,
                    'proyek_id' => (int) $projectId,
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);
                $this->showToast('Proyek berhasil disimpan ke profil!');
            }
        } else {
            $profil = DB::table('profil')->where('user_id', $userId)->first();
            $extra = [];
            if ($profil && !empty($profil->pengalaman)) {
                $dec = json_decode($profil->pengalaman, true);
                if (is_array($dec)) $extra = $dec;
            }
            $bms = isset($extra['bookmarks']) && is_array($extra['bookmarks']) ? $extra['bookmarks'] : [];
            $pIdStr = (string) $projectId;
            if (in_array($pIdStr, $bms)) {
                $bms = array_values(array_filter($bms, fn($b) => (string)$b !== $pIdStr));
                $this->showToast('Proyek dihapus dari simpanan.');
            } else {
                $bms[] = $pIdStr;
                $bms = array_values(array_unique($bms));
                $this->showToast('Proyek berhasil disimpan ke profil!');
            }
            $extra['bookmarks'] = $bms;
            if ($profil) {
                DB::table('profil')->where('user_id', $userId)->update(['pengalaman' => json_encode($extra)]);
            } else {
                DB::table('profil')->insert(['user_id' => $userId, 'pengalaman' => json_encode($extra)]);
            }
        }
    }

    public function toggleCompetitionBookmark(string $compId)
    {
        $this->showToast('Tabel kompetisi dan bookmark tidak tersedia pada database ini.', 'warning');
    }

    public function toggleCompetitionReminder(string $compId)
    {
        $this->showToast('Tabel kompetisi dan pengingat tidak tersedia pada database ini.', 'warning');
    }

    public function openCompetitionDetail(string $id)
    {
        $this->showToast('Database saat ini belum menyediakan tabel kompetisi.', 'warning');
    }

    public function closeAllModals()
    {
        $this->selectedProjectId = null;
        $this->selectedCandidateId = null;
        $this->selectedCompetitionId = null;
        $this->isProjectFormOpen = false;
        $this->isEditProfileModalOpen = false;
        $this->selectedCertificateItem = null;
        $this->declineInvModalId = null;
        $this->rejectJoinReqModalId = null;
        $this->cancelJoinReqModalId = null;
        $this->cancelInvModalId = null;
        $this->inviteCandidateTargetId = null;
        $this->breakdownCandidateId = null;
        $this->breakdownProjectId = null;
    }

    public function render()
    {
        $studentId = $this->currentStudentId !== '' ? $this->currentStudentId : null;
        $needsAllStudents = in_array($this->activeTab, ['recommendations', 'chat'], true)
            || !empty($this->selectedCandidateId)
            || !empty($this->breakdownCandidateId);

        if ($needsAllStudents) {
            $allStudents = Student::with(['user', 'profile'])->get();
            $currentStudent = $studentId ? $allStudents->firstWhere('id', (int) $studentId) : null;
        } else {
            $allStudents = collect();
            $currentStudent = $studentId
                ? Student::with(['user', 'profile'])->find($studentId)
                : null;
        }
        $projects = Project::with(['owner.student', 'category', 'team', 'memberCriteria', 'projectCriteria.criterion'])
            ->withCount([
                'joinRequests as filled_slots_count' => fn ($q) => $q->whereIn('status', ['diterima', 'accepted']),
            ])
            ->get();

        $discoveryProjects = $projects->filter(function (Project $project) {
            if ($this->selectedCategory !== 'Semua' && $project->category !== $this->selectedCategory) {
                return false;
            }
            if ($this->filterProgram !== 'Semua' && $project->prodi !== $this->filterProgram) {
                return false;
            }
            if ($this->filterCohort !== 'Semua' && (string) $project->owner?->student?->cohort !== $this->filterCohort) {
                return false;
            }
            if ($this->filterStatus === 'Buka' && $project->status !== 'open') {
                return false;
            }
            if ($this->filterStatus === 'Penuh' && $project->filled_slots < $project->member_slots) {
                return false;
            }
            if ($this->searchQuery !== '') {
                $query = mb_strtolower($this->searchQuery);
                $haystack = mb_strtolower(implode(' ', [
                    $project->title,
                    $project->description,
                    $project->owner_name,
                    $project->category ?? '',
                ]));
                if (!str_contains($haystack, $query)) {
                    return false;
                }
            }

            return true;
        })->values();

        $competitions = collect();
        $urgentCompetitions = collect();

        $myInitiated = $studentId
            ? $projects->where('pembuat_id', (int) $studentId)->values()
            : collect();
        $myJoinedIds = $studentId
            ? JoinRequest::where('user_id', $studentId)
                ->whereIn('status', ['diterima', 'accepted'])
                ->pluck('proyek_id')
                ->map(fn($id) => (int) $id)
                ->toArray()
            : [];
        $myJoined = $projects
            ->whereIn('id', $myJoinedIds)
            ->where('pembuat_id', '!=', (int) $studentId)
            ->values();

        $myPendingInvitationProjectIds = $studentId
            ? JoinRequest::where('user_id', $studentId)
                ->where('jenis_pengajuan', 'undangan')
                ->whereIn('status', ['menunggu', 'pending'])
                ->pluck('proyek_id')
                ->map(fn($id) => (int) $id)
                ->toArray()
            : [];

        // Filter kelayakan awal rekomendasi proyek untuk Beranda mahasiswa
        $recommendationCandidates = $projects->filter(function (Project $project) use ($studentId, $myJoinedIds, $myPendingInvitationProjectIds) {
            // 1. Proyek masih aktif atau masih menerima anggota
            $isActive = in_array($project->status, ['open', 'aktif'], true)
                || in_array($project->getRawOriginal('status'), ['open', 'aktif'], true);
            if (!$isActive) {
                return false;
            }

            // 2 & 3. Slot anggota masih tersedia dan belum mencapai jumlah anggota maksimal
            if ($project->member_slots <= 0 || $project->filled_slots >= $project->member_slots || $project->remaining_slots <= 0) {
                return false;
            }

            // 4. Mahasiswa yang sedang login bukan pemilik proyek
            if ($studentId && (int) $project->pembuat_id === (int) $studentId) {
                return false;
            }

            // 5. Mahasiswa belum menjadi anggota proyek tersebut
            if ($studentId && in_array((int) $project->id, $myJoinedIds, true)) {
                return false;
            }

            // 6. Mahasiswa tidak sedang memiliki undangan aktif untuk proyek tersebut
            if ($studentId && in_array((int) $project->id, $myPendingInvitationProjectIds, true)) {
                return false;
            }

            return true;
        })->values();

        // Hitung nilai SAW personal untuk proyek-proyek yang lolos filter
        $recommendedRankings = ($currentStudent && $recommendationCandidates->isNotEmpty())
            ? SawCalculationService::rankProjectsForStudent($currentStudent, $recommendationCandidates)
            : [];
        $recommendedProjects = collect($recommendedRankings)->pluck('project');

        // Tentukan sawProject hanya dari proyek inisiasi pengguna
        $sawProject = null;
        if ($myInitiated->isNotEmpty()) {
            if (!empty($this->sawProjectId)) {
                $sawProject = $myInitiated->firstWhere('id', (int) $this->sawProjectId);
            }
            if (!$sawProject) {
                $sawProject = $myInitiated->first();
                $this->sawProjectId = (string) $sawProject->id;
            }
        } else {
            $this->sawProjectId = '';
        }

        // HANYA hitung rekomendasi SAW jika user sedang membuka tab 'recommendations' DAN memiliki proyek
        $recommendations = [];
        $breakdownData = null;
        if ($this->activeTab === 'recommendations' && $sawProject) {
            $acceptedMemberIds = JoinRequest::where('proyek_id', $sawProject->id)
                ->whereIn('status', ['diterima', 'accepted'])
                ->pluck('user_id')
                ->map(fn($id) => (int) $id)
                ->toArray();

            $pendingInvitedIds = JoinRequest::where('proyek_id', $sawProject->id)
                ->where('jenis_pengajuan', 'undangan')
                ->whereIn('status', ['menunggu', 'pending'])
                ->pluck('user_id')
                ->map(fn($id) => (int) $id)
                ->toArray();

            $excludedIds = array_unique(array_merge(
                [(int) $sawProject->pembuat_id, (int) $studentId],
                $acceptedMemberIds,
                $pendingInvitedIds
            ));

            $candidates = $allStudents
                ->reject(fn (Student $student) => in_array((int) $student->id, $excludedIds, true))
                ->values();

            $activeWeights = !empty($this->customSawWeights)
                ? $this->customSawWeights
                : SawCalculationService::getPresetWeights($sawProject->preset_rekomendasi ?? 'Standar Berimbang');

            $globalVer = (int) Cache::get('saw_global_ver', 1);
            $sawVer = (int) Cache::get("saw_project_ver_{$sawProject->id}", 1);
            $cacheKey = 'saw_rank_' . $sawProject->id . '_g' . $globalVer . '_v' . $sawVer . '_' . md5(json_encode([$excludedIds, $activeWeights]));

            $cachedRows = Cache::remember($cacheKey, now()->addMinutes(5), function () use ($candidates, $sawProject, $activeWeights) {
                $ranked = SawCalculationService::rankCandidates($candidates, $sawProject, $activeWeights);
                return array_map(fn (array $row) => [
                    'student_id' => (int) $row['student']->id,
                    'score' => $row['score'],
                    'matchPercentage' => $row['matchPercentage'],
                    'criterionContributions' => $row['criterionContributions'],
                    'rawValues' => $row['rawValues'],
                    'normalizedValues' => $row['normalizedValues'],
                    'matchedSkills' => $row['matchedSkills'],
                ], $ranked);
            });

            $studentMap = $candidates->keyBy('id');
            $recommendations = [];
            foreach ($cachedRows as $row) {
                $stuObj = $studentMap->get($row['student_id']);
                if ($stuObj) {
                    $row['student'] = $stuObj;
                    $recommendations[] = $row;
                }
            }

            if ($this->breakdownCandidateId) {
                $breakdownData = collect($recommendations)->first(
                    fn (array $item) => (string) $item['student']->id === (string) $this->breakdownCandidateId,
                );
            }
        }

        $rankedProjects = ($this->activeTab === 'home')
            ? $recommendedProjects
            : (($currentStudent && $this->activeTab === 'discovery')
                ? collect(SawCalculationService::rankProjectsForStudent($currentStudent, $discoveryProjects))->pluck('project')
                : $discoveryProjects);

        $needsRequestLists = in_array($this->activeTab, ['home', 'join-requests', 'invitations'], true);
        if ($needsRequestLists && $studentId) {
            $incomingJoinRequests = JoinRequest::with(['project', 'student.user', 'student.profile'])
                ->whereIn('proyek_id', $myInitiated->pluck('id'))
                ->where('jenis_pengajuan', '!=', 'undangan')
                ->orderByDesc('tanggal')
                ->get();
            $outgoingJoinRequests = JoinRequest::with(['project', 'student.user', 'student.profile'])
                ->where('user_id', $studentId)
                ->where('jenis_pengajuan', '!=', 'undangan')
                ->orderByDesc('tanggal')
                ->get();
            $incomingInvitations = JoinRequest::with('project')
                ->where('user_id', $studentId)
                ->where('jenis_pengajuan', 'undangan')
                ->orderByDesc('tanggal')
                ->get();
            $sentInvitations = JoinRequest::with('project')
                ->whereIn('proyek_id', $myInitiated->pluck('id'))
                ->where('jenis_pengajuan', 'undangan')
                ->orderByDesc('tanggal')
                ->get();
            $pendingInvitationCount = $incomingInvitations->where('status', 'pending')->count();
            $incomingJoinRequestCount = $incomingJoinRequests->where('status', 'pending')->count();
        } else {
            $incomingJoinRequests = collect();
            $outgoingJoinRequests = collect();
            $incomingInvitations = collect();
            $sentInvitations = collect();
            $pendingInvitationCount = $studentId
                ? JoinRequest::where('user_id', $studentId)
                    ->where('jenis_pengajuan', 'undangan')
                    ->whereIn('status', ['menunggu', 'pending'])
                    ->count()
                : 0;
            $incomingJoinRequestCount = ($studentId && $myInitiated->isNotEmpty())
                ? JoinRequest::whereIn('proyek_id', $myInitiated->pluck('id'))
                    ->where('jenis_pengajuan', '!=', 'undangan')
                    ->whereIn('status', ['menunggu', 'pending'])
                    ->count()
                : 0;
        }

        $bookmarkedProjectIds = [];
        if ($studentId) {
            if (Schema::hasTable('student_bookmarks')) {
                $bookmarkedProjectIds = DB::table('student_bookmarks')
                    ->where('user_id', (int) $studentId)
                    ->pluck('proyek_id')
                    ->map('strval')
                    ->toArray();
            } else {
                $rawPengalaman = $currentStudent?->profile?->pengalaman;
                if (!empty($rawPengalaman)) {
                    $dec = json_decode($rawPengalaman, true);
                    if (is_array($dec) && isset($dec['bookmarks']) && is_array($dec['bookmarks'])) {
                        $bookmarkedProjectIds = array_map('strval', $dec['bookmarks']);
                    }
                }
            }
        }
        $bookmarkedCompIds = [];
        $reminderCompIds = [];
        $bookmarkedProjects = $projects->whereIn('id', $bookmarkedProjectIds)->values();

        $chatPartners = collect();
        $activeChatPartner = null;
        $currentChatMessages = collect();

        if ($this->activeTab === 'chat') {
            $lastMessageByPartner = [];
            $unreadCountByPartner = [];
            if ($studentId) {
                $sid = (int) $studentId;
                $allMyMessages = Message::where('pengirim_id', $sid)
                    ->orWhere('penerima_id', $sid)
                    ->orderByDesc('waktu')
                    ->get();

                foreach ($allMyMessages as $msg) {
                    $partnerId = ((int) $msg->pengirim_id === $sid)
                        ? (int) $msg->penerima_id
                        : (int) $msg->pengirim_id;

                    if (!isset($lastMessageByPartner[$partnerId])) {
                        $lastMessageByPartner[$partnerId] = $msg;
                    }
                    if ((int) $msg->penerima_id === $sid && !$msg->dibaca) {
                        $unreadCountByPartner[$partnerId] = ($unreadCountByPartner[$partnerId] ?? 0) + 1;
                    }
                }
            }

            $chatPartners = $allStudents
                ->reject(fn (Student $student) => $studentId !== null && $student->id === (int) $studentId)
                ->map(function (Student $student) use ($lastMessageByPartner, $unreadCountByPartner) {
                    $pid = (int) $student->id;
                    return [
                        'student' => $student,
                        'lastMessage' => $lastMessageByPartner[$pid] ?? null,
                        'unreadCount' => $unreadCountByPartner[$pid] ?? 0,
                        'isPinned' => in_array((string) $student->id, array_map('strval', $this->pinnedChatUserIds), true),
                    ];
                });
            if ($this->chatSearchQuery !== '') {
                $query = mb_strtolower($this->chatSearchQuery);
                $chatPartners = $chatPartners->filter(fn (array $partner) =>
                    str_contains(mb_strtolower($partner['student']->name), $query)
                    || str_contains(mb_strtolower((string) $partner['student']->prodi), $query)
                );
            }
            if ($this->chatFilter === 'pinned') {
                $chatPartners = $chatPartners->where('isPinned', true);
            } elseif ($this->chatFilter === 'unread') {
                $chatPartners = $chatPartners->where('unreadCount', '>', 0);
            } elseif ($this->chatFilter === 'all') {
                $chatPartners = $chatPartners->filter(fn (array $partner) =>
                    $partner['lastMessage'] !== null
                    || ($this->activeChatPartnerId && (string) $partner['student']->id === (string) $this->activeChatPartnerId)
                );
            }
            $chatPartners = $chatPartners->sortByDesc(fn (array $partner) =>
                ($partner['isPinned'] ? 10000000000 : 0)
                + ($partner['lastMessage']?->waktu ? \Carbon\Carbon::parse($partner['lastMessage']->waktu)->timestamp : 0)
            )->values();

            $activeChatPartner = $this->activeChatPartnerId
                ? $allStudents->firstWhere('id', (int) $this->activeChatPartnerId)
                : null;

            if ($activeChatPartner && $studentId) {
                Message::where('pengirim_id', (int) $activeChatPartner->id)
                    ->where('penerima_id', (int) $studentId)
                    ->where('dibaca', false)
                    ->update(['dibaca' => true]);
            }

            $currentChatMessages = $activeChatPartner && $studentId
                ? Message::where(function ($query) use ($activeChatPartner, $studentId) {
                    $query->where('pengirim_id', (int) $studentId)->where('penerima_id', (int) $activeChatPartner->id);
                })->orWhere(function ($query) use ($activeChatPartner, $studentId) {
                    $query->where('pengirim_id', (int) $activeChatPartner->id)->where('penerima_id', (int) $studentId);
                })->orderBy('waktu')->get()
                : collect();
        }

        $urgentCompCount = 0;
        $unreadMessageCount = 0;
        $unreadNotificationCount = $studentId
            ? Notification::forUser($studentId)->unread()->count()
            : 0;

        $notifications = $studentId
            ? Notification::forUser($studentId)->orderByDesc('waktu')->take(50)->get()
            : collect();

        return view('livewire.student.student-portal', [
            'currentStudent' => $currentStudent,
            'allStudents' => $allStudents,
            'projects' => $rankedProjects,
            'recommendedProjects' => $recommendedProjects,
            'recommendedRankings' => $recommendedRankings,
            'discoveryProjects' => $discoveryProjects,
            'competitions' => $competitions,
            'urgentCompetitions' => $urgentCompetitions,
            'recommendations' => $recommendations,
            'sawProject' => $sawProject,
            'breakdownData' => $breakdownData,
            'myInitiated' => $myInitiated,
            'myJoined' => $myJoined,
            'incomingJoinRequests' => $incomingJoinRequests,
            'outgoingJoinRequests' => $outgoingJoinRequests,
            'incomingInvitations' => $incomingInvitations,
            'sentInvitations' => $sentInvitations,
            'bookmarkedProjectIds' => $bookmarkedProjectIds,
            'bookmarkedCompIds' => $bookmarkedCompIds,
            'reminderCompIds' => $reminderCompIds,
            'bookmarkedProjects' => $bookmarkedProjects,
            'chatPartners' => $chatPartners,
            'activeChatPartner' => $activeChatPartner,
            'currentChatMessages' => $currentChatMessages,
            'pendingInvitationCount' => $pendingInvitationCount,
            'incomingJoinRequestCount' => $incomingJoinRequestCount,
            'urgentCompCount' => $urgentCompCount,
            'unreadMessageCount' => $unreadMessageCount,
            'unreadNotificationCount' => $unreadNotificationCount,
            'notifications' => $notifications,
        ]);
    }
}
