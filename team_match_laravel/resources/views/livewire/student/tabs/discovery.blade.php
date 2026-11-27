<div style="width: 100%; box-sizing: border-box;">
    <!-- Top Bar: Title & Action -->
    <div
        style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 18px; flex-wrap: wrap; gap: 12px;"
    >
        <div>
            <h1 style="font-size: 26px; font-weight: 800; letter-spacing: -0.5px;">
                Jelajah Lowongan Proyek
            </h1>
            <p style="font-size: 13.5px; color: var(--color-text-secondary); margin-top: 2px;">
                Temukan lowongan tim yang sedang mencari keahlian Anda atau inisiasi proyek baru
            </p>
        </div>

        <button
            type="button"
            wire:click="openProjectForm"
            class="btn btn-primary"
            style="display: flex; align-items: center; gap: 8px; font-size: 13px; font-weight: 700; padding: 10px 18px; border-radius: 12px; box-shadow: 0 4px 14px rgba(37, 99, 235, 0.28);"
        >
            <i data-lucide="plus-circle" style="width: 17px; height: 17px;"></i>
            <span>Inisiasi Proyek Baru</span>
        </button>
    </div>

    <!-- Search Bar & Filter Drawer Toggle -->
    <div style="display: flex; align-items: center; gap: 10px; margin-bottom: 14px; flex-wrap: wrap;">
        <div style="flex: 1; min-width: 260px; position: relative;">
            <i data-lucide="search" style="position: absolute; left: 14px; top: 50%; transform: translateY(-50%); width: 16px; height: 16px; color: var(--color-text-muted);"></i>
            <input
                type="text"
                wire:model.live.debounce.250ms="searchQuery"
                placeholder="Cari judul proyek, topik penelitian, atau keahlian (contoh: Flutter, IoT)..."
                class="input-field"
                style="height: 44px; padding-left: 40px; border-radius: 14px; font-size: 13.5px;"
            />
            @if(!empty($searchQuery))
                <button
                    type="button"
                    wire:click="$set('searchQuery', '')"
                    class="btn-icon"
                    style="position: absolute; right: 10px; top: 50%; transform: translateY(-50%); width: 24px; height: 24px; border: none;"
                >
                    <i data-lucide="x" style="width: 14px; height: 14px;"></i>
                </button>
            @endif
        </div>

        @php
            $hasActiveFilters = $filterProgram !== 'Semua' || $filterCohort !== 'Semua' || $filterStatus !== 'Semua';
        @endphp
        <button
            type="button"
            wire:click="toggleFilterDrawer"
            class="btn {{ $hasActiveFilters ? 'btn-primary' : 'btn-outline' }}"
            style="height: 44px; border-radius: 14px; padding: 0 18px; display: flex; align-items: center; gap: 8px; font-size: 13px; font-weight: 700; flex-shrink: 0;"
        >
            <i data-lucide="sliders-horizontal" style="width: 16px; height: 16px;"></i>
            <span>{{ $hasActiveFilters ? 'Filter Aktif' : 'Buka Filter' }}</span>
            @if($hasActiveFilters)
                <span style="width: 8px; height: 8px; border-radius: 50%; background-color: #FFFFFF;"></span>
            @endif
        </button>

        @if($hasActiveFilters)
            <button
                type="button"
                wire:click="resetDiscoveryFilters"
                class="btn btn-sm btn-outline"
                style="height: 44px; border-radius: 14px; padding: 0 14px; font-size: 12px; color: var(--color-error); border-color: #FECACA;"
            >
                <i data-lucide="rotate-ccw" style="width: 14px; height: 14px;"></i>
                <span>Reset</span>
            </button>
        @endif
    </div>

    <!-- Category Filter Chips -->
    <div class="category-chips-scroll">
        @php
            $categories = [
                'Semua',
                'IoT & Lingkungan',
                'EdTech',
                'Healthcare',
                'Artificial Intelligence',
                'Mobile App',
                'Sistem Informasi',
                'FinTech',
                'UI/UX Design',
                'Software Dev',
                'Data Science',
                'Business',
                'KTI',
            ];
        @endphp
        @foreach($categories as $cat)
            <button
                type="button"
                wire:click="$set('selectedCategory', '{{ $cat }}')"
                style="padding: 7px 16px; border-radius: 9999px; font-size: 12.5px; font-weight: 700; white-space: nowrap; border: 1.5px solid {{ $selectedCategory === $cat ? 'var(--color-primary)' : '#BFDBFE' }}; background-color: {{ $selectedCategory === $cat ? 'var(--color-primary)' : '#FFFFFF' }}; color: {{ $selectedCategory === $cat ? '#FFFFFF' : '#1E3A8A' }}; cursor: pointer; transition: all 0.15s ease;"
            >
                {{ $cat }}
            </button>
        @endforeach
    </div>

    <!-- Active Filters Summary Tag Bar -->
    @if($hasActiveFilters)
        <div style="display: flex; align-items: center; gap: 8px; margin-bottom: 18px; flex-wrap: wrap;">
            <span style="font-size: 12px; font-weight: 700; color: var(--color-text-muted);">Filter Terpasang:</span>
            @if($filterProgram !== 'Semua')
                <span class="badge badge-sky" style="font-size: 11px;">Prodi: {{ $filterProgram }}</span>
            @endif
            @if($filterCohort !== 'Semua')
                <span class="badge badge-sky" style="font-size: 11px;">Angkatan: {{ $filterCohort }}</span>
            @endif
            @if($filterStatus !== 'Semua')
                <span class="badge badge-primary" style="font-size: 11px;">Status: {{ $filterStatus }}</span>
            @endif
        </div>
    @endif

    <!-- Projects Grid -->
    <div class="projects-grid">
        @forelse($discoveryProjects as $project)
            @include('livewire.student.partials.project-card', ['project' => $project])
        @empty
            <div class="tm-card" style="padding: 48px; text-align: center; color: var(--color-text-muted); grid-column: 1 / -1; background-color: #FFFFFF;">
                <div style="width: 48px; height: 48px; border-radius: 50%; background: var(--color-primary-pale); color: var(--color-primary); display: flex; align-items: center; justify-content: center; margin: 0 auto 12px;">
                    <i data-lucide="folder-search" style="width: 24px; height: 24px;"></i>
                </div>
                <h3 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 4px;">
                    Tidak Ada Proyek yang Cocok
                </h3>
                <p style="font-size: 13px; max-width: 380px; margin: 0 auto 14px;">
                    Coba sesuaikan kata kunci pencarian atau reset filter program studi & status Anda.
                </p>
                <button type="button" wire:click="resetDiscoveryFilters" class="btn btn-sm btn-outline">
                    Reset Filter
                </button>
            </div>
        @endforelse
    </div>
</div>
