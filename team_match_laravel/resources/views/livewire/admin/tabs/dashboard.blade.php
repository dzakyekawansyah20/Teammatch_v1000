@php
    $totalProjects = $allProjects->count();
    $assignedRatio = $allStudents->count() > 0 ? (int) round(($studentsWithTeam / $allStudents->count()) * 100) : 0;
    $urgentCompetitions = collect();
@endphp

<div style="padding-bottom: 60px;">
    <!-- 1. Header Greeting (Identik Web Mahasiswa HomeView) -->
    <div style="margin-bottom: 22px;">
        <div style="display: flex; align-items: center; gap: 8px; color: var(--color-primary); font-weight: 700; font-size: 13px; margin-bottom: 4px;">
            <i data-lucide="sparkles" style="width: 16px; height: 16px;"></i>
            <span>Portal Tata Kelola</span>
        </div>
        <h1 style="font-size: 26px; font-weight: 800; color: var(--color-text-primary); letter-spacing: -0.5px; line-height: 1.25;">
            Selamat Datang, Koordinator<br />
            Kelola <span style="color: var(--color-primary);">Ekosistem Tim & Validasi Proyek</span>
        </h1>
        <p style="font-size: 13px; color: var(--color-text-secondary); margin-top: 4px;">
            Semester Ganjil 2026/2027 • Pemantauan Kolaborasi Mahasiswa, Moderasi Proposal & Rekomendasi
        </p>
    </div>

    <!-- 2. Hero Feature Banner (Pusat Kendali Moderasi & Rekomendasi) -->
    <div
        class="tm-card tm-card-blue-stroke"
        style="padding: 22px 26px; background: linear-gradient(135deg, #EFF6FF 0%, #DBEAFE 50%, #EFF6FF 100%); border-radius: 24px; border: 1.5px solid #BFDBFE; box-shadow: 0 4px 20px -2px rgba(37, 99, 235, 0.08); margin-bottom: 24px;"
    >
        <!-- Top Row -->
        <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 16px; flex-wrap: wrap; gap: 10px;">
            <div style="display: flex; align-items: center; gap: 12px;">
                <div style="width: 44px; height: 44px; border-radius: 50%; background-color: var(--color-primary); color: #FFFFFF; display: flex; align-items: center; justify-content: center; box-shadow: 0 4px 12px rgba(37, 99, 235, 0.28); flex-shrink: 0;">
                    <i data-lucide="folder-kanban" style="width: 22px; height: 22px;"></i>
                </div>
                <div>
                    <h3 style="font-size: 17px; font-weight: 800; color: var(--color-text-primary);">
                        Pusat Kendali Moderasi & Rekomendasi
                    </h3>
                    <p style="font-size: 12px; color: var(--color-text-secondary); margin-top: 1px;">
                        Verifikasi cepat pengajuan proyek dan distribusi anggota tim mahasiswa
                    </p>
                </div>
            </div>

            <span style="padding: 5px 14px; background-color: {{ $urgentProjects->count() > 0 ? '#2563EB' : 'var(--color-success)' }}; color: #FFFFFF; border-radius: 9999px; font-size: 12px; font-weight: 700; box-shadow: 0 2px 8px rgba(37, 99, 235, 0.2);">
                {{ $urgentProjects->count() }} Proyek Butuh Tindak Lanjut
            </span>
        </div>

        <!-- Middle Row: Urgent Project Highlight Card -->
        @if($urgentProjects->isNotEmpty())
            @php $topUrgent = $urgentProjects->first(); @endphp
            <div
                wire:click="openProjectDetailModal('{{ $topUrgent->id }}')"
                style="background-color: #FFFFFF; border-radius: 16px; padding: 14px 18px; border: 1px solid #BFDBFE; display: flex; align-items: center; justify-content: space-between; cursor: pointer; margin-bottom: 16px; box-shadow: 0 2px 8px rgba(15, 23, 42, 0.04); transition: all 0.2s ease;"
                class="tm-card-interactive"
            >
                <div style="display: flex; align-items: center; gap: 14px; min-width: 0;">
                    <div style="width: 40px; height: 40px; border-radius: 12px; background-color: {{ $topUrgent->status === 'pending' ? '#FEF3C7' : '#FEE2E2' }}; color: {{ $topUrgent->status === 'pending' ? '#D97706' : '#DC2626' }}; display: flex; align-items: center; justify-content: center; flex-shrink: 0;">
                        <i data-lucide="{{ $topUrgent->status === 'pending' ? 'clock' : 'alert-triangle' }}" style="width: 20px; height: 20px;"></i>
                    </div>
                    <div style="min-width: 0;">
                        <div style="display: flex; align-items: center; gap: 8px; flex-wrap: wrap;">
                            <span style="font-size: 14px; font-weight: 800; color: var(--color-text-primary); white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">
                                {{ $topUrgent->title }}
                            </span>
                            <span class="badge {{ $topUrgent->status === 'pending' ? 'badge-warning' : 'badge-danger' }}" style="font-size: 10.5px;">
                                {{ $topUrgent->status === 'pending' ? 'Menunggu Approval Dosen' : 'Kekurangan Anggota' }}
                            </span>
                        </div>
                        <div style="font-size: 12px; color: var(--color-text-secondary); margin-top: 2px;">
                            Inisiator: <strong>{{ $topUrgent->owner_name }}</strong> ({{ $topUrgent->prodi }}) • Kuota: {{ $topUrgent->filled_slots }}/{{ $topUrgent->member_slots }} Anggota
                        </div>
                    </div>
                </div>

                <div style="display: flex; align-items: center; gap: 8px; flex-shrink: 0;">
                    <span style="font-size: 12.5px; font-weight: 700; color: var(--color-primary);">
                        Review & ACC
                    </span>
                    <i data-lucide="chevron-right" style="width: 18px; height: 18px; color: var(--color-primary);"></i>
                </div>
            </div>
        @endif

        <!-- Bottom Row -->
        <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 10px;">
            <div style="display: inline-flex; align-items: center; gap: 6px; padding: 5px 14px; background-color: #FFFFFF; border-radius: 9999px; border: 1px solid #BFDBFE; font-size: 12px; font-weight: 700; color: var(--color-primary);">
                <i data-lucide="sparkles" style="width: 14px; height: 14px;"></i>
                <span>{{ $activeProjects }} Proyek Aktif Terverifikasi</span>
            </div>

            <div wire:click="setTab('projects')" style="display: flex; align-items: center; gap: 4px; font-size: 13px; font-weight: 700; color: var(--color-primary); cursor: pointer;">
                <span>Buka Seluruh Proyek</span>
                <i data-lucide="chevron-right" style="width: 16px; height: 16px;"></i>
            </div>
        </div>
    </div>

    <!-- 3. Quick Action Stadium Pills (Identik 1:1 Web Mahasiswa) -->
    <div style="margin-bottom: 28px;">
        <div style="display: flex; align-items: center; justify-content: center; gap: 12px; flex-wrap: wrap;">
            <!-- Pill 1: Moderasi Proyek -->
            <div wire:click="setTab('projects')" style="padding: 9px 20px; background-color: #FFFFFF; border: 1.5px solid #BFDBFE; border-radius: 9999px; display: inline-flex; align-items: center; gap: 8px; cursor: pointer; box-shadow: 0 2px 8px rgba(37, 99, 235, 0.05);" class="tm-card-interactive">
                <i data-lucide="folder-kanban" style="width: 17px; height: 17px; color: var(--color-primary);"></i>
                <span style="font-size: 13px; font-weight: 700; color: #1E3A8A;">Moderasi Proyek</span>
                @if($pendingProjects->count() > 0)
                    <span style="background-color: #D97706; color: #FFFFFF; border-radius: 50%; width: 20px; height: 20px; display: inline-flex; align-items: center; justify-content: center; font-size: 10.5px; font-weight: 800;">
                        {{ $pendingProjects->count() }}
                    </span>
                @endif
            </div>

            <!-- Pill 2: Sinkron SIAKAD -->
            <div wire:click="simulateSiakadSync" style="padding: 9px 20px; background-color: #FFFFFF; border: 1.5px solid #BFDBFE; border-radius: 9999px; display: inline-flex; align-items: center; gap: 8px; cursor: pointer; box-shadow: 0 2px 8px rgba(37, 99, 235, 0.05);" class="tm-card-interactive">
                <i data-lucide="refresh-cw" style="width: 17px; height: 17px; color: var(--color-primary);"></i>
                <span style="font-size: 13px; font-weight: 700; color: #1E3A8A;">Sinkron SIAKAD</span>
            </div>

            <!-- Pill 3: Konfigurasi SAW -->
            <div wire:click="setTab('saw')" style="padding: 9px 20px; background-color: #FFFFFF; border: 1.5px solid #BFDBFE; border-radius: 9999px; display: inline-flex; align-items: center; gap: 8px; cursor: pointer; box-shadow: 0 2px 8px rgba(37, 99, 235, 0.05);" class="tm-card-interactive">
                <i data-lucide="sliders" style="width: 17px; height: 17px; color: var(--color-primary);"></i>
                <span style="font-size: 13px; font-weight: 700; color: #1E3A8A;">Konfigurasi Rekomendasi</span>
            </div>

            <!-- Pill 4: Katalog Lomba -->
            <div wire:click="setTab('competitions')" style="padding: 9px 20px; background-color: #FFFFFF; border: 1.5px solid #BFDBFE; border-radius: 9999px; display: inline-flex; align-items: center; gap: 8px; cursor: pointer; box-shadow: 0 2px 8px rgba(37, 99, 235, 0.05);" class="tm-card-interactive">
                <i data-lucide="trophy" style="width: 17px; height: 17px; color: var(--color-primary);"></i>
                <span style="font-size: 13px; font-weight: 700; color: #1E3A8A;">Katalog Lomba ({{ $competitions->count() }})</span>
            </div>

            <!-- Pill 5: Ekspor CSV -->
            <div wire:click="exportCsvReport" style="padding: 9px 20px; background-color: #FFFFFF; border: 1.5px solid #BFDBFE; border-radius: 9999px; display: inline-flex; align-items: center; gap: 8px; cursor: pointer; box-shadow: 0 2px 8px rgba(37, 99, 235, 0.05);" class="tm-card-interactive">
                <i data-lucide="download" style="width: 17px; height: 17px; color: var(--color-primary);"></i>
                <span style="font-size: 13px; font-weight: 700; color: #1E3A8A;">Ekspor Laporan CSV</span>
            </div>
        </div>
    </div>

    <!-- 4. KPI Cards Grid -->
    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 16px; margin-bottom: 32px;">
        <!-- Card 1 -->
        <div class="tm-card tm-card-interactive tm-card-blue-stroke" style="padding: 20px 22px;">
            <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 14px;">
                <span style="font-size: 11px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.06em; color: var(--color-text-secondary);">
                    Total Proyek
                </span>
                <div style="width: 40px; height: 40px; border-radius: 12px; background-color: var(--color-primary-pale); color: var(--color-primary); display: flex; align-items: center; justify-content: center;">
                    <i data-lucide="folder-git-2" style="width: 20px; height: 20px;"></i>
                </div>
            </div>
            <div style="display: flex; align-items: baseline; gap: 8px;">
                <span style="font-size: 28px; font-weight: 900; color: var(--color-text-primary); letter-spacing: -0.5px;">
                    {{ $totalProjects }}
                </span>
                <span class="badge badge-success" style="font-size: 11px;">
                    {{ $activeProjects }} Aktif
                </span>
            </div>
            <p style="font-size: 11.5px; color: var(--color-text-muted); margin-top: 6px;">
                Terdaftar di platform semester ini
            </p>
        </div>

        <!-- Card 2 -->
        <div class="tm-card tm-card-interactive tm-card-blue-stroke" style="padding: 20px 22px;">
            <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 14px;">
                <span style="font-size: 11px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.06em; color: var(--color-text-secondary);">
                    Mahasiswa Terdaftar
                </span>
                <div style="width: 40px; height: 40px; border-radius: 12px; background-color: #EEF2FF; color: #4F46E5; display: flex; align-items: center; justify-content: center;">
                    <i data-lucide="graduation-cap" style="width: 20px; height: 20px;"></i>
                </div>
            </div>
            <div style="display: flex; align-items: baseline; gap: 8px;">
                <span style="font-size: 28px; font-weight: 900; color: var(--color-text-primary); letter-spacing: -0.5px;">
                    {{ $allStudents->count() }}
                </span>
                <span class="badge badge-primary" style="font-size: 11px;">
                    4 Program Studi
                </span>
            </div>
            <p style="font-size: 11.5px; color: var(--color-text-muted); margin-top: 6px;">
                Data sinkron otomatis dari SIAKAD
            </p>
        </div>

        <!-- Card 3 -->
        <div class="tm-card tm-card-interactive tm-card-blue-stroke" style="padding: 20px 22px;">
            <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 14px;">
                <span style="font-size: 11px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.06em; color: var(--color-text-secondary);">
                    Tingkat Keterisian Tim
                </span>
                <div style="width: 40px; height: 40px; border-radius: 12px; background-color: var(--color-secondary-pale); color: var(--color-success); display: flex; align-items: center; justify-content: center;">
                    <i data-lucide="pie-chart" style="width: 20px; height: 20px;"></i>
                </div>
            </div>
            <div style="display: flex; align-items: baseline; gap: 8px;">
                <span style="font-size: 28px; font-weight: 900; color: var(--color-text-primary); letter-spacing: -0.5px;">
                    {{ $assignedRatio }}%
                </span>
                <span class="badge badge-success" style="font-size: 11px;">
                    +14% minggu ini
                </span>
            </div>
            <div style="margin-top: 6px; display: flex; align-items: center; gap: 8px;">
                <div style="flex: 1; height: 6px; background-color: #F1F5F9; border-radius: 3px; overflow: hidden;">
                    <div style="width: {{ $assignedRatio }}%; height: 100%; background-color: var(--color-success); border-radius: 3px;"></div>
                </div>
                <span style="font-size: 11px; font-weight: 700; color: var(--color-text-secondary);">
                    {{ $studentsWithTeam }}/{{ $allStudents->count() }}
                </span>
            </div>
        </div>

        <!-- Card 4 -->
        <div class="tm-card tm-card-interactive" style="padding: 20px 22px; border: {{ $unassignedStudents->count() > 0 ? '1.5px solid #FCD34D' : '1px solid var(--color-border)' }}; background-color: {{ $unassignedStudents->count() > 0 ? '#FFFDF5' : '#FFFFFF' }};">
            <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 14px;">
                <span style="font-size: 11px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.06em; color: var(--color-text-secondary);">
                    Mahasiswa Tanpa Tim
                </span>
                <div style="width: 40px; height: 40px; border-radius: 12px; background-color: #FEF3C7; color: #D97706; display: flex; align-items: center; justify-content: center;">
                    <i data-lucide="user-x" style="width: 20px; height: 20px;"></i>
                </div>
            </div>
            <div style="display: flex; align-items: baseline; gap: 8px;">
                <span style="font-size: 28px; font-weight: 900; color: #D97706; letter-spacing: -0.5px;">
                    {{ $unassignedStudents->count() }}
                </span>
                <span class="badge badge-warning" style="font-size: 11px;">
                    Perlu Intervensi
                </span>
            </div>
            <p style="font-size: 11.5px; color: var(--color-text-muted); margin-top: 6px;">
                Gunakan fitur intervensi koordinator
            </p>
        </div>
    </div>

    <!-- 5. Proyek Butuh Validasi Proposal & Intervensi Grid (Identik ProjectCard Web Mahasiswa) -->
    <div style="margin-bottom: 36px;">
        <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 18px; flex-wrap: wrap; gap: 10px;">
            <div>
                <h2 style="font-size: 20px; font-weight: 800; color: var(--color-text-primary);">
                    Proyek Butuh Validasi Proposal & Intervensi
                </h2>
                <p style="font-size: 13px; color: var(--color-text-secondary); margin-top: 2px;">
                    Tinjau proposal tertunda dan pasangkan anggota tim untuk lowongan yang belum terpenuhi
                </p>
            </div>

            <div wire:click="setTab('projects')" style="font-size: 13.5px; font-weight: 700; color: var(--color-primary); cursor: pointer; display: flex; align-items: center; gap: 4px;">
                <span>Kelola Semua Proyek ({{ $totalProjects }})</span>
                <i data-lucide="chevron-right" style="width: 16px; height: 16px;"></i>
            </div>
        </div>

        <div class="projects-grid">
            @foreach($urgentProjects as $project)
                @php
                    $remainingSlots = max(0, $project->member_slots - $project->filled_slots);
                    $isPending = $project->status === 'pending';
                    $categoryClass = match($project->category) {
                        'IoT & Lingkungan' => 'badge-success',
                        'EdTech' => 'badge-sky',
                        'Healthcare' => 'badge-warning',
                        'Artificial Intelligence' => 'badge-purple',
                        default => 'badge-primary',
                    };
                    $initials = collect(explode(' ', $project->owner_name))->map(fn($w) => $w[0] ?? '')->take(2)->join('');
                @endphp
                <div class="tm-card tm-card-interactive tm-card-blue-stroke" style="border-radius: 20px; background-color: #FFFFFF; overflow: hidden; display: flex; flex-direction: column; justify-content: space-between; box-shadow: var(--shadow-card);">
                    <div>
                        <!-- Cover Pamflet -->
                        @if($project->poster_url)
                            <div wire:click="openProjectDetailModal('{{ $project->id }}')" style="position: relative; height: 140px; overflow: hidden; background-color: #F1F5F9; cursor: pointer;">
                                <img src="{{ $project->poster_url }}" alt="{{ $project->title }}" style="width: 100%; height: 100%; object-fit: cover; display: block;" />
                                <div style="position: absolute; inset: 0; background: linear-gradient(to top, rgba(15, 23, 42, 0.45) 0%, transparent 60%);"></div>
                                <div style="position: absolute; top: 10px; right: 10px; background-color: rgba(15, 23, 42, 0.7); backdrop-filter: blur(4px); color: #FFFFFF; font-size: 11px; font-weight: 700; padding: 3px 8px; border-radius: 9999px; display: flex; align-items: center; gap: 4px;">
                                    <i data-lucide="image" style="width: 11px; height: 11px;"></i>
                                    <span>Pamflet Proyek</span>
                                </div>
                            </div>
                        @else
                            <div style="height: 100px; background: linear-gradient(135deg, #EFF6FF 0%, #DBEAFE 100%); display: flex; align-items: center; justify-content: space-between; padding: 16px 20px; border-bottom: 1px solid #BFDBFE;">
                                <div style="display: flex; align-items: center; gap: 8px; color: var(--color-primary);">
                                    <i data-lucide="folder-kanban" style="width: 24px; height: 24px;"></i>
                                    <span style="font-size: 13px; font-weight: 800;">Proposal Proyek</span>
                                </div>
                                <span class="badge {{ $isPending ? 'badge-warning' : 'badge-danger' }}" style="font-size: 11px;">
                                    {{ $isPending ? 'Menunggu Approval' : 'Kekurangan Anggota' }}
                                </span>
                            </div>
                        @endif

                        <!-- Body Content -->
                        <div style="padding: 18px 20px;">
                            <!-- Badges -->
                            <div style="display: flex; align-items: center; justify-content: space-between; gap: 8px; margin-bottom: 10px;">
                                <span class="badge {{ $categoryClass }}">
                                    {{ $project->category }}
                                </span>
                                <span class="badge" style="background-color: {{ $isPending ? '#FEF3C7' : ($remainingSlots > 0 ? 'var(--color-primary-pale)' : '#F1F5F9') }}; color: {{ $isPending ? '#D97706' : ($remainingSlots > 0 ? 'var(--color-primary)' : 'var(--color-text-muted)') }}; border: 1px solid {{ $isPending ? '#FDE68A' : ($remainingSlots > 0 ? 'var(--color-primary-light)' : '#E2E8F0') }};">
                                    <i data-lucide="users" style="width: 12px; height: 12px;"></i>
                                    <span>{{ $isPending ? 'Status: Pending' : "Sisa {$remainingSlots} dari {$project->member_slots} Slot" }}</span>
                                </span>
                            </div>

                            <h3 wire:click="openProjectDetailModal('{{ $project->id }}')" style="font-size: 16.5px; font-weight: 800; color: var(--color-text-primary); line-height: 1.35; margin-bottom: 6px; cursor: pointer;">
                                {{ $project->title }}
                            </h3>

                            <p style="font-size: 12.5px; color: var(--color-text-secondary); line-height: 1.45; margin-bottom: 14px; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;">
                                {{ $project->description }}
                            </p>

                            <!-- Skills Chips -->
                            <div style="display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 14px;">
                                @foreach(array_slice($project->required_skills ?? [], 0, 3) as $sk)
                                    <span style="font-size: 11px; font-weight: 600; color: var(--color-text-primary); background-color: var(--color-surface-variant); padding: 3px 8px; border-radius: 8px; border: 1px solid #E2E8F0;">
                                        {{ $sk }}
                                    </span>
                                @endforeach
                            </div>

                            <!-- Creator Row -->
                            <div style="display: flex; align-items: center; gap: 10px; padding-top: 10px; border-top: 1px solid var(--color-border-subtle);">
                                <div style="width: 32px; height: 32px; border-radius: 50%; background: linear-gradient(135deg, #2563EB 0%, #1D4ED8 100%); color: #FFFFFF; display: flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 800; flex-shrink: 0;">
                                    {{ $initials }}
                                </div>
                                <div style="min-width: 0; flex: 1;">
                                    <div style="font-size: 12.5px; font-weight: 700; color: var(--color-text-primary); white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">
                                        {{ $project->owner_name }}
                                    </div>
                                    <div style="font-size: 11px; color: var(--color-text-muted);">
                                        {{ $project->prodi }} • {{ $project->filled_slots }}/{{ $project->member_slots }} Anggota
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Footer Buttons -->
                    <div style="padding: 12px 20px; background-color: #F8FAFC; border-top: 1px solid var(--color-border-subtle); display: flex; align-items: center; gap: 8px;">
                        <button wire:click="openProjectDetailModal('{{ $project->id }}')" class="btn btn-sm btn-primary" style="flex: 1; justify-content: center;">
                            <i data-lucide="file-search" style="width: 14px; height: 14px;"></i>
                            <span>{{ $isPending ? 'Tinjau & Validasi' : 'Lihat Detail' }}</span>
                        </button>
                        <button wire:click="openInterventionModal('{{ $project->id }}')" class="btn btn-sm btn-outline" style="padding: 6px 12px;" title="Intervensi Anggota">
                            <i data-lucide="user-plus" style="width: 15px; height: 15px;"></i>
                            <span>Intervensi</span>
                        </button>
                    </div>
                </div>
            @endforeach
        </div>
    </div>

    <!-- 6. Mahasiswa Butuh Penempatan Tim -->
    <div style="margin-bottom: 36px;">
        <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 18px; flex-wrap: wrap; gap: 10px;">
            <div>
                <div style="display: flex; align-items: center; gap: 8px;">
                    <h2 style="font-size: 20px; font-weight: 800; color: var(--color-text-primary);">
                        Mahasiswa Butuh Penempatan Tim
                    </h2>
                    <span class="badge badge-warning" style="font-size: 11px;">
                        {{ $unassignedStudents->count() }} Mahasiswa
                    </span>
                </div>
                <p style="font-size: 13px; color: var(--color-text-secondary); margin-top: 2px;">
                    Daftar mahasiswa yang belum memiliki kelompok dan siap diintervensi oleh koordinator
                </p>
            </div>

            <div wire:click="setTab('students')" style="font-size: 13.5px; font-weight: 700; color: var(--color-primary); cursor: pointer; display: flex; align-items: center; gap: 4px;">
                <span>Buka Seluruh Mahasiswa</span>
                <i data-lucide="chevron-right" style="width: 16px; height: 16px;"></i>
            </div>
        </div>

        @if($unassignedStudents->isEmpty())
            <div class="tm-card" style="padding: 32px; text-align: center; background-color: #FFFFFF; border-radius: 18px;">
                <div style="width: 48px; height: 48px; border-radius: 50%; background-color: var(--color-secondary-pale); color: var(--color-success); display: inline-flex; align-items: center; justify-content: center; margin-bottom: 10px;">
                    <i data-lucide="check-circle-2" style="width: 24px; height: 24px;"></i>
                </div>
                <h4 style="font-size: 15.5px; font-weight: 800; color: var(--color-text-primary);">Semua Mahasiswa Telah Terdistribusi</h4>
                <p style="font-size: 12.5px; color: var(--color-text-secondary); margin-top: 4px;">
                    Seluruh mahasiswa aktif telah tergabung dalam kelompok proyek semester ini.
                </p>
            </div>
        @else
            <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(320px, 1fr)); gap: 16px;">
                @foreach($unassignedStudents->take(3) as $stu)
                    @php $stuInitials = collect(explode(' ', $stu->name))->map(fn($w) => $w[0] ?? '')->take(2)->join(''); @endphp
                    <div class="tm-card tm-card-interactive tm-card-blue-stroke" style="padding: 18px 20px; border-radius: 18px; background-color: #FFFFFF; display: flex; flex-direction: column; justify-content: space-between; gap: 14px;">
                        <div>
                            <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 12px;">
                                <div style="display: flex; align-items: center; gap: 12px;">
                                    <div style="width: 42px; height: 42px; border-radius: 14px; background: linear-gradient(135deg, #4F46E5 0%, #3B82F6 100%); color: #FFFFFF; display: flex; align-items: center; justify-content: center; font-size: 15px; font-weight: 800; flex-shrink: 0; box-shadow: 0 3px 10px rgba(79, 70, 229, 0.25);">
                                        {{ $stuInitials }}
                                    </div>
                                    <div>
                                        <h4 wire:click="openStudentDetailModal('{{ $stu->id }}')" style="font-size: 15px; font-weight: 800; color: var(--color-text-primary); cursor: pointer;">
                                            {{ $stu->name }}
                                        </h4>
                                        <div style="font-size: 12px; color: var(--color-text-secondary); margin-top: 1px;">
                                            NIM: {{ $stu->nim }} • {{ $stu->prodi }}
                                        </div>
                                    </div>
                                </div>
                                <span class="badge badge-success" style="font-size: 11px; font-weight: 800;">
                                    IPK {{ number_format($stu->gpa, 2) }}
                                </span>
                            </div>

                            <div style="display: flex; flex-wrap: wrap; gap: 5px; margin-bottom: 10px;">
                                @foreach(array_slice($stu->skills ?? [], 0, 3) as $sk)
                                    <span style="font-size: 11px; font-weight: 600; color: var(--color-primary-dark); background-color: var(--color-primary-pale); padding: 2px 8px; border-radius: 6px; border: 1px solid var(--color-primary-light);">
                                        {{ $sk }}
                                    </span>
                                @endforeach
                            </div>
                        </div>

                        <div style="display: flex; align-items: center; gap: 8px; padding-top: 10px; border-top: 1px solid var(--color-border-subtle);">
                            <button wire:click="openInterventionModal('{{ $urgentProjects->first()->id ?? $totalProjects }}')" class="btn btn-sm btn-primary" style="flex: 1; justify-content: center;">
                                <i data-lucide="user-plus" style="width: 14px; height: 14px;"></i>
                                <span>Pasangkan ke Tim</span>
                            </button>
                            <button wire:click="openStudentDetailModal('{{ $stu->id }}')" class="btn btn-sm btn-outline">
                                <span>Profil</span>
                            </button>
                        </div>
                    </div>
                @endforeach
            </div>
        @endif
    </div>

    <!-- 7. Urgent Competitions Grid -->
    @if($urgentCompetitions->isNotEmpty())
        <div style="margin-bottom: 36px;">
            <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 18px; flex-wrap: wrap; gap: 10px;">
                <div style="display: flex; align-items: center; gap: 8px;">
                    <div style="width: 32px; height: 32px; border-radius: 10px; background-color: #FEF3C7; color: #D97706; display: flex; align-items: center; justify-content: center;">
                        <i data-lucide="trophy" style="width: 18px; height: 18px;"></i>
                    </div>
                    <div>
                        <h2 style="font-size: 18px; font-weight: 800; color: var(--color-text-primary);">
                            Batas Pendaftaran Lomba Mendekat
                        </h2>
                        <p style="font-size: 12px; color: var(--color-text-secondary);">
                            Pengingat delegasi tim mahasiswa untuk kompetisi berskala nasional & internasional
                        </p>
                    </div>
                </div>

                <div wire:click="setTab('competitions')" style="font-size: 13px; font-weight: 700; color: var(--color-primary); cursor: pointer; display: flex; align-items: center; gap: 4px;">
                    <span>Katalog Lengkap ({{ $competitions->count() }})</span>
                    <i data-lucide="chevron-right" style="width: 16px; height: 16px;"></i>
                </div>
            </div>

            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 16px;">
                @foreach($urgentCompetitions as $comp)
                    @php $diffDays = (int) ceil((strtotime($comp->deadline) - time()) / 86400); @endphp
                    <div wire:click="openCompetitionDetailModal('{{ $comp->id }}')" class="tm-card tm-card-interactive tm-card-blue-stroke" style="padding: 16px 18px; border-radius: 18px; background-color: #FFFFFF; cursor: pointer; display: flex; align-items: center; justify-content: space-between; gap: 14px;">
                        <div style="display: flex; align-items: center; gap: 14px; min-width: 0;">
                            @if($comp->poster_url)
                                <img src="{{ $comp->poster_url }}" alt="{{ $comp->title }}" style="width: 52px; height: 52px; border-radius: 12px; object-fit: cover; flex-shrink: 0; border: 1px solid #BFDBFE;" />
                            @else
                                <div style="width: 52px; height: 52px; border-radius: 12px; background-color: #EFF6FF; color: var(--color-primary); display: flex; align-items: center; justify-content: center; flex-shrink: 0; border: 1px solid #BFDBFE;">
                                    <i data-lucide="trophy" style="width: 24px; height: 24px;"></i>
                                </div>
                            @endif

                            <div style="min-width: 0;">
                                <div style="display: flex; align-items: center; gap: 8px;">
                                    <span class="badge badge-sky" style="font-size: 10px;">{{ $comp->category }}</span>
                                    <span class="badge badge-danger" style="font-size: 10px;">Sisa {{ $diffDays }} Hari</span>
                                </div>
                                <h4 style="font-size: 14px; font-weight: 800; color: var(--color-text-primary); margin-top: 4px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">
                                    {{ $comp->title }}
                                </h4>
                                <p style="font-size: 11.5px; color: var(--color-text-muted); margin-top: 1px;">
                                    {{ $comp->organizer }} • {{ $comp->registered_teams }} Tim Terdaftar
                                </p>
                            </div>
                        </div>

                        <i data-lucide="chevron-right" style="width: 18px; height: 18px; color: var(--color-primary); flex-shrink: 0;"></i>
                    </div>
                @endforeach
            </div>
        </div>
    @endif

    <!-- 8. Visual Analytics Grid -->
    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(360px, 1fr)); gap: 20px; margin-bottom: 32px;">
        <!-- Sebaran Prodi -->
        <div class="tm-card tm-card-blue-stroke" style="padding: 24px; border-radius: 20px;">
            <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 20px;">
                <div>
                    <h3 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary);">
                        Distribusi Tim per Program Studi
                    </h3>
                    <p style="font-size: 12px; color: var(--color-text-muted); margin-top: 2px;">
                        Persentase sebaran inisiasi proyek
                    </p>
                </div>
                <div style="width: 38px; height: 38px; border-radius: 12px; background-color: var(--color-primary-pale); color: var(--color-primary); display: flex; align-items: center; justify-content: center;">
                    <i data-lucide="layers" style="width: 18px; height: 18px;"></i>
                </div>
            </div>

            <div style="display: flex; flex-direction: column; gap: 16px;">
                @foreach($prodiStats as $item)
                    <div>
                        <div style="display: flex; justify-content: space-between; font-size: 12.5px; margin-bottom: 6px;">
                            <div style="display: flex; align-items: center; gap: 8px;">
                                <span style="width: 10px; height: 10px; border-radius: 50%; background-color: {{ $item['color'] }};"></span>
                                <span style="font-weight: 700; color: var(--color-text-primary);">{{ $item['label'] }}</span>
                            </div>
                            <span style="font-weight: 800; color: {{ $item['color'] }};">{{ $item['count'] }} Proyek ({{ $item['pct'] }}%)</span>
                        </div>
                        <div style="width: 100%; height: 8px; background-color: #F1F5F9; border-radius: 4px; overflow: hidden;">
                            <div style="width: {{ $item['pct'] }}%; height: 100%; background-color: {{ $item['color'] }}; border-radius: 4px;"></div>
                        </div>
                    </div>
                @endforeach
            </div>
        </div>

        <!-- Top Skill Demands -->
        <div class="tm-card tm-card-blue-stroke" style="padding: 24px; border-radius: 20px;">
            <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 20px;">
                <div>
                    <h3 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary);">
                        Keahlian Paling Banyak Dicari
                    </h3>
                    <p style="font-size: 12px; color: var(--color-text-muted); margin-top: 2px;">
                        Posisi terbuka yang dibutuhkan oleh tim mahasiswa
                    </p>
                </div>
                <span class="badge badge-primary" style="font-size: 11px; padding: 4px 10px;">
                    Radar Rekomendasi
                </span>
            </div>

            <div style="display: flex; flex-direction: column; gap: 16px;">
                @foreach($skillDemands as $item)
                    <div>
                        <div style="display: flex; justify-content: space-between; font-size: 12.5px; margin-bottom: 6px;">
                            <span style="font-weight: 700; color: var(--color-text-primary);">{{ $item['skill'] }}</span>
                            <span style="font-weight: 800; color: var(--color-primary);">{{ $item['count'] }} Posisi Terbuka</span>
                        </div>
                        <div style="width: 100%; height: 8px; background-color: #F1F5F9; border-radius: 4px; overflow: hidden;">
                            <div style="width: {{ $item['pct'] }}%; height: 100%; background: linear-gradient(90deg, #2563EB 0%, #60A5FA 100%); border-radius: 4px;"></div>
                        </div>
                    </div>
                @endforeach
            </div>
        </div>
    </div>

    <!-- 9. Log Aktivitas Real-time -->
    <div class="tm-card tm-card-blue-stroke" style="padding: 24px; border-radius: 20px;">
        <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 18px; padding-bottom: 14px; border-bottom: 1px solid var(--color-border);">
            <div style="display: flex; align-items: center; gap: 10px;">
                <div style="width: 36px; height: 36px; border-radius: 10px; background-color: var(--color-primary-pale); color: var(--color-primary); display: flex; align-items: center; justify-content: center;">
                    <i data-lucide="activity" style="width: 18px; height: 18px;"></i>
                </div>
                <div>
                    <h3 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary);">
                        Log Aktivitas Sistem Terkini
                    </h3>
                    <p style="font-size: 12px; color: var(--color-text-muted); margin-top: 1px;">
                        Pembaruan langsung dari aplikasi mobile dan portal web
                    </p>
                </div>
            </div>
            <span class="badge badge-success" style="font-size: 11px;">
                <i data-lucide="check-circle-2" style="width: 12px; height: 12px;"></i>
                <span>Real-time</span>
            </span>
        </div>

        <div style="display: flex; flex-direction: column; gap: 10px;">
            @foreach($activityLogs as $log)
                @php
                    $isSuccess = $log->type === 'success';
                    $isWarning = $log->type === 'warning';
                @endphp
                <div style="display: flex; align-items: center; justify-content: space-between; padding: 12px 16px; border-radius: 14px; background-color: var(--color-surface-variant); border: 1px solid var(--color-border-subtle);">
                    <div style="display: flex; align-items: center; gap: 12px;">
                        <div style="width: 32px; height: 32px; border-radius: 50%; background-color: {{ $isSuccess ? 'var(--color-secondary-pale)' : ($isWarning ? '#FEF3C7' : 'var(--color-primary-pale)') }}; color: {{ $isSuccess ? 'var(--color-success)' : ($isWarning ? '#D97706' : 'var(--color-primary)') }}; display: flex; align-items: center; justify-content: center; flex-shrink: 0;">
                            <i data-lucide="{{ $isSuccess ? 'check-circle-2' : ($isWarning ? 'alert-triangle' : 'activity') }}" style="width: 16px; height: 16px;"></i>
                        </div>
                        <div>
                            <h5 style="font-size: 13px; font-weight: 700; color: var(--color-text-primary);">
                                {{ $log->action }}
                            </h5>
                            <p style="font-size: 12px; color: var(--color-text-secondary); margin-top: 2px;">
                                {{ $log->detail }}
                            </p>
                        </div>
                    </div>
                    <span style="font-size: 11.5px; color: var(--color-text-muted); white-space: nowrap;">
                        {{ $log->time }}
                    </span>
                </div>
            @endforeach
        </div>
    </div>
</div>
