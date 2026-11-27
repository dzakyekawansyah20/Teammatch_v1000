<?php

namespace App\Livewire\Admin;

use App\Models\Project;
use App\Models\ProjectMember;
use App\Models\Student;
use App\Models\SawWeight;
use App\Models\ActivityLog;
use App\Models\Notification;
use App\Services\SawCalculationService;
use Illuminate\Support\Collection;
use Livewire\Component;
use Livewire\Attributes\Middleware;
use Livewire\Attributes\Url;
use Livewire\Attributes\Layout;

#[Layout('layouts.admin')]
#[Middleware('auth')]
#[Middleware('portal:admin')]
class AdminPortal extends Component
{
    #[Url]
    public string $activeTab = 'dashboard';

    public string $globalSearch = '';
    public string $statusFilter = 'all';
    public string $prodiFilter = 'all';

    // Modals
    public ?string $selectedProjectId = null;
    public ?string $takedownProjectId = null;
    public string $takedownReason = '';
    public ?string $interventionProjectId = null;
    public string $interventionStudentId = '';
    public string $interventionRole = 'Anggota Tim';
    public ?string $selectedStudentId = null;
    public ?string $selectedCompetitionId = null;
    public bool $isAddCompetitionModalOpen = false;
    public ?string $editCompId = null;
    public ?string $deleteCompId = null;
    public ?string $posterModalUrl = null;
    public ?string $posterModalTitle = null;

    // Competition Form
    public string $compTitle = '';
    public string $compCategory = 'Software Development';
    public string $compOrganizer = '';
    public string $compDeadline = '';
    public string $compPosterUrl = '';
    public string $compGuideUrl = '';
    public string $compDescription = '';
    public int $compTargetTeams = 5;

    // SAW Weights
    public array $sawWeights = [];
    public string $selectedSawProjectId = 'proj-1';

    // Toasts
    public array $toasts = [];

    public bool $isAdminNotifOpen = false;

    public function toggleAdminNotif()
    {
        $this->isAdminNotifOpen = !$this->isAdminNotifOpen;
    }

    public function markAdminNotificationAsRead(int|string $notificationId)
    {
        $notif = Notification::find($notificationId);
        if ($notif && $notif->is_admin) {
            $notif->markAsRead();

            // Redirect / set tab sesuai target
            $targetTab = $notif->data['target_tab'] ?? null;
            if ($targetTab === 'projects') {
                $this->setTab('projects');
                if (!empty($notif->data['project_id'])) {
                    $this->openProjectDetailModal((string) $notif->data['project_id']);
                }
            } elseif ($targetTab === 'saw' || $targetTab === 'portfolio') {
                $this->setTab('saw');
            }
        }
    }

    public function setSawPreset(string $preset)
    {
        switch ($preset) {
            case 'akademik':
                $this->sawWeights = [
                    'skill_match' => 0.20,
                    'interest_match' => 0.15,
                    'study_program_match' => 0.20,
                    'availability' => 0.10,
                    'experience' => 0.10,
                    'gpa' => 0.25,
                ];
                $this->showToast("Preset 'Fokus Akademik' diterapkan!");
                break;
            case 'pengalaman':
                $this->sawWeights = [
                    'skill_match' => 0.25,
                    'interest_match' => 0.15,
                    'study_program_match' => 0.10,
                    'availability' => 0.15,
                    'experience' => 0.30,
                    'gpa' => 0.05,
                ];
                $this->showToast("Preset 'Fokus Pengalaman' diterapkan!");
                break;
            case 'teknis':
                $this->sawWeights = [
                    'skill_match' => 0.40,
                    'interest_match' => 0.20,
                    'study_program_match' => 0.10,
                    'availability' => 0.15,
                    'experience' => 0.10,
                    'gpa' => 0.05,
                ];
                $this->showToast("Preset 'Fokus Keahlian Teknis' diterapkan!");
                break;
            case 'standar':
            default:
                $this->sawWeights = [
                    'skill_match' => 0.30,
                    'interest_match' => 0.20,
                    'study_program_match' => 0.15,
                    'availability' => 0.15,
                    'experience' => 0.10,
                    'gpa' => 0.10,
                ];
                $this->showToast("Preset 'Standar Berimbang' diterapkan!");
                break;
        }
    }

    public function removeProjectMember(int $memberId)
    {
        $member = ProjectMember::find($memberId);
        if ($member) {
            $name = $member->name;
            $member->delete();

            $this->showToast("Data tim '{$name}' berhasil dihapus.");
        }
    }

    public function resetDemoData()
    {
        $this->showToast('Reset data dinonaktifkan agar data database tidak terhapus.', 'warning');
    }

    public function mount()
    {
        $criteria = SawWeight::query()->orderBy('id')->get();
        if ($criteria->isNotEmpty()) {
            $this->sawWeights = $criteria->mapWithKeys(fn (SawWeight $criterion) => [
                SawCalculationService::criterionKey($criterion->nama_kriteria) => (float) $criterion->bobot,
            ])->all();
        } else {
            $this->sawWeights = [
                'skill_match' => 0.30,
                'interest_match' => 0.20,
                'study_program_match' => 0.15,
                'availability' => 0.15,
                'experience' => 0.10,
                'gpa' => 0.10,
            ];
        }
    }

    public function setTab(string $tab)
    {
        $this->activeTab = $tab;
    }

    public function showToast(string $message, string $type = 'success')
    {
        $id = uniqid('toast_');
        $this->toasts[] = [
            'id' => $id,
            'message' => $message,
            'type' => $type,
        ];
    }

    public function removeToast(string $id)
    {
        $this->toasts = array_values(array_filter($this->toasts, fn($t) => $t['id'] !== $id));
    }

    public function approveProject(string $id)
    {
        $project = Project::find($id);
        if ($project) {
            $project->update(['status' => 'approved']);
            $this->showToast("Proposal '{$project->title}' berhasil disetujui (Approved)!");
        }
        $this->closeAllModals();
    }

    public function rejectProject(string $id)
    {
        $project = Project::find($id);
        if ($project) {
            $project->update(['status' => 'rejected']);
            $this->showToast("Proposal '{$project->title}' ditolak.", 'warning');
        }
        $this->closeAllModals();
    }

    public function openTakeDownModal(string $id)
    {
        $this->takedownProjectId = $id;
        $this->takedownReason = 'Pelanggaran Ketentuan Proyek & Judol';
    }

    public function submitTakeDown()
    {
        if ($this->takedownProjectId) {
            $project = Project::find($this->takedownProjectId);
            if ($project) {
                $title = $project->title;
                $project->update(['status' => 'diturunkan']);
                $this->showToast("Proyek '{$title}' diturunkan: {$this->takedownReason}", 'warning');
            }
        }
        $this->closeAllModals();
    }

    public function openInterventionModal(string $projectId)
    {
        $this->interventionProjectId = $projectId;
        $unassigned = Student::query()->first();
        $this->interventionStudentId = $unassigned ? (string) $unassigned->id : '';
        $this->interventionRole = 'Anggota Tim';
    }

    public function submitIntervention()
    {
        $this->showToast('Tabel tim tidak menyimpan relasi anggota per mahasiswa, jadi intervensi belum dapat dicatat dengan benar.', 'warning');
        $this->closeAllModals();
    }

    public function simulateSiakadSync()
    {
        $this->showToast('Sinkronisasi SIAKAD belum dikonfigurasi.');
    }

    public function openAddCompetitionModal()
    {
        $this->showToast('Tabel kompetisi tidak tersedia pada database ini.', 'warning');
    }

    public function submitAddCompetition()
    {
        $this->showToast('Tabel kompetisi tidak tersedia pada database ini.', 'warning');
    }

    public function openEditCompetitionModal(string $id)
    {
        $this->showToast('Tabel kompetisi tidak tersedia pada database ini.', 'warning');
    }

    public function submitEditCompetition()
    {
        $this->showToast('Tabel kompetisi tidak tersedia pada database ini.', 'warning');
    }

    public function openDeleteCompetitionModal(string $id)
    {
        $this->showToast('Tabel kompetisi tidak tersedia pada database ini.', 'warning');
    }

    public function confirmDeleteCompetition()
    {
        $this->showToast('Tabel kompetisi tidak tersedia pada database ini.', 'warning');
    }

    public function openPosterModal(string $url, string $title)
    {
        $this->posterModalUrl = $url;
        $this->posterModalTitle = $title;
    }

    public function openProjectDetailModal(string $id)
    {
        $this->selectedProjectId = $id;
    }

    public function openStudentDetailModal(string $id)
    {
        $this->selectedStudentId = $id;
    }

    public function openCompetitionDetailModal(string $id)
    {
        $this->showToast('Tabel kompetisi tidak tersedia pada database ini.', 'warning');
    }

    public function closeAllModals()
    {
        $this->selectedProjectId = null;
        $this->takedownProjectId = null;
        $this->interventionProjectId = null;
        $this->selectedStudentId = null;
        $this->selectedCompetitionId = null;
        $this->isAddCompetitionModalOpen = false;
        $this->editCompId = null;
        $this->deleteCompId = null;
        $this->posterModalUrl = null;
    }

    public function saveSawWeights()
    {
        $total = array_sum($this->sawWeights);
        if (round($total, 2) != 1.00) {
            $this->showToast("Total bobot harus tepat 100% (saat ini " . round($total * 100) . "%). Harap sesuaikan!", 'warning');
            return;
        }

        $criteria = SawWeight::query()->orderBy('id')->get();
        if ($criteria->isEmpty()) {
            $this->showToast('Belum ada kriteria SAW pada tabel kriteria_saw.', 'warning');
            return;
        }

        foreach ($criteria as $criterion) {
            $key = SawCalculationService::criterionKey($criterion->nama_kriteria);
            if (array_key_exists($key, $this->sawWeights)) {
                $criterion->update(['bobot' => $this->sawWeights[$key]]);
            }
        }
        $this->showToast("Konfigurasi bobot SPK SAW berhasil disimpan & diterapkan!");
    }

    public function exportCsvReport()
    {
        $projects = Project::with('members')->get();
        $csv = "ID Proyek,Judul Proyek,Kategori,Inisiator,Prodi,Status,Kuota,Keterisian\n";
        foreach ($projects as $p) {
            $csv .= "\"{$p->id}\",\"{$p->title}\",\"{$p->category}\",\"{$p->owner_name}\",\"{$p->prodi}\",\"{$p->status}\",{$p->member_slots},{$p->filled_slots}\n";
        }

        return response()->streamDownload(function () use ($csv) {
            echo $csv;
        }, 'laporan_evaluasi_pjbl_' . date('Ymd_His') . '.csv', [
            'Content-Type' => 'text/csv',
        ]);
    }

    public function render()
    {
        $allProjects = Project::with(['owner.student', 'category', 'team', 'memberCriteria'])->get();
        $allStudents = Student::with(['user', 'profile'])->get();
        $search = mb_strtolower(trim($this->globalSearch));

        $projects = $allProjects->filter(function (Project $project) use ($search) {
            if ($this->statusFilter === 'pending' && $project->status !== 'pending') {
                return false;
            }
            if ($this->statusFilter === 'open' && $project->status !== 'open') {
                return false;
            }
            if ($this->statusFilter === 'completed' && $project->status !== 'completed') {
                return false;
            }
            if ($search !== '' && !str_contains(mb_strtolower(implode(' ', [
                $project->title,
                $project->owner_name,
                $project->category ?? '',
                $project->prodi ?? '',
            ])), $search)) {
                return false;
            }

            return true;
        })->values();

        $students = $allStudents->filter(function (Student $student) use ($search) {
            if ($this->prodiFilter !== 'all' && $student->prodi !== $this->prodiFilter) {
                return false;
            }
            if ($search !== '' && !str_contains(mb_strtolower(implode(' ', [
                $student->name,
                $student->nim,
                $student->prodi ?? '',
            ])), $search)) {
                return false;
            }

            return true;
        })->values();

        $competitions = collect();
        $activityLogs = ActivityLog::query()->orderByDesc('tanggal')->take(6)->get();
        $adminUnreadNotifCount = Notification::forAdmin()->unread()->count();
        $adminNotifications = Notification::forAdmin()->orderByDesc('waktu')->take(30)->get();

        $sawProject = $allProjects->firstWhere('id', $this->selectedSawProjectId) ?? $allProjects->first();
        $sawRankResults = $sawProject
            ? SawCalculationService::rankCandidates($allStudents, $sawProject, $this->sawWeights)
            : [];
        $pendingProjects = $allProjects->where('status', 'pending')->values();
        $urgentProjects = $allProjects
            ->filter(fn (Project $project) => $project->status === 'pending'
                || ($project->status === 'open' && $project->filled_slots < $project->member_slots))
            ->take(3)
            ->values();
        $studentsWithTeam = 0;
        $unassignedStudents = $allStudents;
        $prodiStats = $allStudents->groupBy(fn (Student $student) => $student->prodi ?: 'Belum diatur')
            ->map(fn (Collection $group, string $label) => [
                'label' => $label,
                'count' => $group->count(),
                'pct' => $allStudents->isNotEmpty() ? (int) round($group->count() / $allStudents->count() * 100) : 0,
                'color' => '#2563EB',
            ])->values();
        $skillDemands = collect();

        return view('livewire.admin.admin-portal', [
            'adminUnreadNotifCount' => $adminUnreadNotifCount,
            'adminNotifications' => $adminNotifications,
            'projects' => $projects,
            'students' => $students,
            'competitions' => $competitions,
            'activityLogs' => $activityLogs,
            'sawRankResults' => $sawRankResults,
            'allProjects' => $allProjects,
            'allStudents' => $allStudents,
            'pendingProjects' => $pendingProjects,
            'urgentProjects' => $urgentProjects,
            'activeProjects' => $allProjects->where('status', 'open')->count(),
            'studentsWithTeam' => $studentsWithTeam,
            'unassignedStudents' => $unassignedStudents,
            'prodiStats' => $prodiStats,
            'skillDemands' => $skillDemands,
        ]);
    }
}
