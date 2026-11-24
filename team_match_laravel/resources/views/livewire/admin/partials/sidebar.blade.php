<aside class="app-sidebar">
    <!-- Brand Header -->
    <div style="height: 68px; padding: 0 20px; border-bottom: 1px solid var(--color-border); display: flex; alignItems: center; justifyContent: space-between;">
        <div style="display: flex; align-items: center; gap: 12px;">
            <div style="width: 38px; height: 38px; border-radius: 12px; background: #FFFFFF; border: 1.5px solid #BFDBFE; display: flex; align-items: center; justify-content: center; box-shadow: 0 4px 12px rgba(37, 99, 235, 0.15); flex-shrink: 0; overflow: hidden; padding: 2px;">
                <img src="{{ asset('logon.png') }}" alt="TeamMatch" style="width: 100%; height: 100%; object-fit: contain;">
            </div>
            <div>
                <h1 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary); line-height: 1.1;">
                    TeamMatch
                </h1>
                <span style="font-size: 10px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.06em; color: var(--color-primary); background-color: var(--color-primary-pale); padding: 2px 6px; border-radius: 4px; display: inline-block; margin-top: 2px;">
                    Portal Tata Kelola
                </span>
            </div>
        </div>
    </div>

    <!-- Navigation Groups -->
    <div style="flex: 1; padding: 18px 14px; overflow-y: auto; display: flex; flex-direction: column; gap: 20px;">
        <!-- Group 1: Monitoring & Verifikasi -->
        <div>
            <div style="font-size: 11px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.05em; color: var(--color-text-muted); padding: 0 10px; margin-bottom: 8px;">
                Tata Kelola Utama
            </div>
            <nav style="display: flex; flex-direction: column; gap: 4px;">
                <!-- Dashboard -->
                <button
                    wire:click="setTab('dashboard')"
                    style="width: 100%; display: flex; align-items: center; justify-content: space-between; padding: 10px 14px; border-radius: 12px; border: none; font-size: 13.5px; font-weight: 700; cursor: pointer; transition: all 0.15s ease; background-color: {{ $activeTab === 'dashboard' ? 'var(--color-primary-pale)' : 'transparent' }}; color: {{ $activeTab === 'dashboard' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                >
                    <div style="display: flex; align-items: center; gap: 10px;">
                        <i data-lucide="layout-dashboard" style="width: 18px; height: 18px; color: {{ $activeTab === 'dashboard' ? 'var(--color-primary)' : 'inherit' }};"></i>
                        <span>Dashboard Ekosistem</span>
                    </div>
                </button>

                <!-- Moderasi Proyek -->
                <button
                    wire:click="setTab('projects')"
                    style="width: 100%; display: flex; align-items: center; justify-content: space-between; padding: 10px 14px; border-radius: 12px; border: none; font-size: 13.5px; font-weight: 700; cursor: pointer; transition: all 0.15s ease; background-color: {{ $activeTab === 'projects' ? 'var(--color-primary-pale)' : 'transparent' }}; color: {{ $activeTab === 'projects' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                >
                    <div style="display: flex; align-items: center; gap: 10px;">
                        <i data-lucide="folder-kanban" style="width: 18px; height: 18px; color: {{ $activeTab === 'projects' ? 'var(--color-primary)' : 'inherit' }};"></i>
                        <span>Moderasi Proyek</span>
                    </div>
                    @php $pendingCount = \App\Models\Project::where('status', 'menunggu')->count(); @endphp
                    @if($pendingCount > 0)
                        <span style="background-color: #D97706; color: #FFFFFF; font-size: 11px; font-weight: 800; border-radius: 999px; padding: 1px 7px;">
                            {{ $pendingCount }}
                        </span>
                    @endif
                </button>

                <!-- Basis Data Mahasiswa -->
                <button
                    wire:click="setTab('students')"
                    style="width: 100%; display: flex; align-items: center; justify-content: space-between; padding: 10px 14px; border-radius: 12px; border: none; font-size: 13.5px; font-weight: 700; cursor: pointer; transition: all 0.15s ease; background-color: {{ $activeTab === 'students' ? 'var(--color-primary-pale)' : 'transparent' }}; color: {{ $activeTab === 'students' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                >
                    <div style="display: flex; align-items: center; gap: 10px;">
                        <i data-lucide="users" style="width: 18px; height: 18px; color: {{ $activeTab === 'students' ? 'var(--color-primary)' : 'inherit' }};"></i>
                        <span>Basis Data Mahasiswa</span>
                    </div>
                    @php $studentCount = \App\Models\Student::count(); @endphp
                    @if($studentCount > 0)
                        <span style="background-color: #FEF3C7; color: #B45309; font-size: 11px; font-weight: 800; border-radius: 999px; padding: 1px 7px;">
                            {{ $studentCount }}
                        </span>
                    @endif
                </button>
            </nav>
        </div>

        <!-- Group 2: Program & Prestasi -->
        <div>
            <div style="font-size: 11px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.05em; color: var(--color-text-muted); padding: 0 10px; margin-bottom: 8px;">
                Prestasi & Algoritma
            </div>
            <nav style="display: flex; flex-direction: column; gap: 4px;">
                <!-- Katalog Lomba -->
                <button
                    wire:click="setTab('competitions')"
                    style="width: 100%; display: flex; align-items: center; justify-content: space-between; padding: 10px 14px; border-radius: 12px; border: none; font-size: 13.5px; font-weight: 700; cursor: pointer; transition: all 0.15s ease; background-color: {{ $activeTab === 'competitions' ? 'var(--color-primary-pale)' : 'transparent' }}; color: {{ $activeTab === 'competitions' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                >
                    <div style="display: flex; align-items: center; gap: 10px;">
                        <i data-lucide="trophy" style="width: 18px; height: 18px; color: {{ $activeTab === 'competitions' ? 'var(--color-primary)' : 'inherit' }};"></i>
                        <span>Katalog Lomba</span>
                    </div>
                </button>

                <!-- Konfigurasi SAW -->
                <button
                    wire:click="setTab('saw')"
                    style="width: 100%; display: flex; align-items: center; justify-content: space-between; padding: 10px 14px; border-radius: 12px; border: none; font-size: 13.5px; font-weight: 700; cursor: pointer; transition: all 0.15s ease; background-color: {{ $activeTab === 'saw' ? 'var(--color-primary-pale)' : 'transparent' }}; color: {{ $activeTab === 'saw' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                >
                    <div style="display: flex; align-items: center; gap: 10px;">
                        <i data-lucide="sliders" style="width: 18px; height: 18px; color: {{ $activeTab === 'saw' ? 'var(--color-primary)' : 'inherit' }};"></i>
                        <span>Konfigurasi SPK SAW</span>
                    </div>
                    <span style="background-color: var(--color-secondary-light); color: #166534; font-size: 10.5px; font-weight: 800; border-radius: 6px; padding: 1px 6px;">
                        Aktif
                    </span>
                </button>

                <!-- Laporan & IKU -->
                <button
                    wire:click="setTab('reports')"
                    style="width: 100%; display: flex; align-items: center; justify-content: space-between; padding: 10px 14px; border-radius: 12px; border: none; font-size: 13.5px; font-weight: 700; cursor: pointer; transition: all 0.15s ease; background-color: {{ $activeTab === 'reports' ? 'var(--color-primary-pale)' : 'transparent' }}; color: {{ $activeTab === 'reports' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                >
                    <div style="display: flex; align-items: center; gap: 10px;">
                        <i data-lucide="file-text" style="width: 18px; height: 18px; color: {{ $activeTab === 'reports' ? 'var(--color-primary)' : 'inherit' }};"></i>
                        <span>Laporan Capaian IKU</span>
                    </div>
                </button>
            </nav>
        </div>
    </div>

    <!-- Bottom User Profile Card -->
    <div style="padding: 14px; border-top: 1px solid var(--color-border); background-color: rgba(248, 250, 252, 0.6);">
        <div style="display: flex; align-items: center; gap: 10px; padding: 8px 10px; border-radius: 12px; background-color: #FFFFFF; border: 1px solid var(--color-border);">
            <div style="width: 36px; height: 36px; border-radius: 50%; background: linear-gradient(135deg, #3B82F6 0%, #1D4ED8 100%); color: #FFFFFF; display: flex; align-items: center; justify-content: center; font-weight: 800; font-size: 13px; flex-shrink: 0;">
                KP
            </div>
            <div style="min-width: 0; flex: 1;">
                <div style="font-size: 12.5px; font-weight: 800; color: var(--color-text-primary); white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">
                    {{ auth()->user()->name }}
                </div>
                <div style="font-size: 11px; color: var(--color-text-muted);">
                    {{ auth()->user()->email }}
                </div>
            </div>
        </div>

        <form method="POST" action="{{ route('logout') }}" style="margin-top: 10px;">
            @csrf
            <button type="submit" class="btn btn-sm btn-outline" style="width: 100%; display: flex; align-items: center; justify-content: center; gap: 6px; border-radius: 10px; padding: 8px;">
                <i data-lucide="log-out" style="width: 13px; height: 13px;"></i>
                <span>Keluar</span>
            </button>
        </form>

        <button
            type="button"
            wire:click="resetDemoData"
            onclick="confirm('Kembalikan seluruh basis data ke kondisi awal seeder demo?') || event.stopImmediatePropagation()"
            class="btn btn-sm btn-outline"
            style="width: 100%; display: flex; align-items: center; justify-content: center; gap: 6px; font-size: 11px; color: var(--color-text-secondary); margin-top: 10px; border-radius: 10px; padding: 8px;"
        >
            <i data-lucide="rotate-ccw" style="width: 13px; height: 13px;"></i>
            <span>Reset Data Awal Demo</span>
        </button>
    </div>
</aside>
