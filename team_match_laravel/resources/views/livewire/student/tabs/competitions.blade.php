<div style="padding: 24px 0 60px;">
    <!-- Header -->
    <div style="margin-bottom: 22px;">
        <div style="display: flex; align-items: center; gap: 8px; color: var(--color-primary); font-weight: 700; font-size: 13px; margin-bottom: 4px;">
            <i data-lucide="trophy" style="width: 16px; height: 16px;"></i>
            <span>Pusat Informasi & Delegasi Kampus</span>
        </div>
        <h1 style="font-size: 26px; font-weight: 800; letter-spacing: -0.5px;">
            Katalog Kompetisi & Perlombaan Mahasiswa
        </h1>
        <p style="font-size: 13.5px; color: var(--color-text-secondary); margin-top: 2px;">
            Jajaki kompetisi akademik, hackathon, dan inovasi teknologi tingkat nasional & internasional untuk portofolio prestasi
        </p>
    </div>

    <!-- Search & Category Filters -->
    <div style="margin-bottom: 20px;">
        <div style="position: relative; margin-bottom: 14px; max-width: 520px;">
            <i data-lucide="search" style="position: absolute; left: 14px; top: 50%; transform: translateY(-50%); width: 16px; height: 16px; color: var(--color-text-muted);"></i>
            <input
                type="text"
                wire:model.live.debounce.250ms="compSearchQuery"
                placeholder="Cari nama kompetisi, penyelenggara, atau kategori lomba..."
                class="input-field"
                style="height: 42px; padding-left: 40px; border-radius: 12px; font-size: 13px;"
            />
        </div>

        <div style="display: flex; gap: 8px; overflow-x: auto; padding-bottom: 6px;">
            @php
                $compCategories = ['Semua', 'UI/UX Design', 'Software Dev', 'KTI', 'Data Science', 'IoT & Smart City'];
            @endphp
            @foreach($compCategories as $cat)
                <button
                    type="button"
                    wire:click="$set('compCategoryFilter', '{{ $cat }}')"
                    style="padding: 6px 16px; border-radius: 9999px; font-size: 12px; font-weight: 700; white-space: nowrap; border: 1.5px solid {{ $compCategoryFilter === $cat ? 'var(--color-primary)' : '#BFDBFE' }}; background-color: {{ $compCategoryFilter === $cat ? 'var(--color-primary)' : '#FFFFFF' }}; color: {{ $compCategoryFilter === $cat ? '#FFFFFF' : '#1E3A8A' }}; cursor: pointer; transition: all 0.15s ease;"
                >
                    {{ $cat }}
                </button>
            @endforeach
        </div>
    </div>

    <!-- Competitions Grid -->
    <div class="projects-grid">
        @forelse($competitions as $c)
            @php
                $diff = ceil((strtotime($c->deadline) - time()) / 86400);
                $isUrgent = $diff > 0 && $diff <= 14;
                $isBookmarked = in_array($c->id, $bookmarkedCompIds);
                $hasReminder = in_array($c->id, $reminderCompIds);
            @endphp
            <div
                class="tm-card tm-card-interactive tm-card-blue-stroke"
                style="border-radius: 20px; overflow: hidden; background-color: #FFFFFF; display: flex; flex-direction: column; justify-content: space-between;"
            >
                <div>
                    <!-- Poster Thumbnail -->
                    <div
                        wire:click="openCompetitionDetail('{{ $c->id }}')"
                        style="height: 165px; position: relative; cursor: pointer; overflow: hidden;"
                    >
                        <img src="{{ $c->poster_url }}" alt="{{ $c->title }}" style="width: 100%; height: 100%; object-fit: cover;" />
                        <div style="position: absolute; top: 12px; left: 12px; display: flex; gap: 6px;">
                            <span class="badge badge-sky" style="font-size: 10.5px; background: rgba(255,255,255,0.92); backdrop-filter: blur(4px);">
                                {{ $c->category }}
                            </span>
                        </div>
                        <div style="position: absolute; top: 12px; right: 12px;">
                            @if($isUrgent)
                                <span class="badge badge-danger" style="font-size: 10.5px;">
                                    <i data-lucide="clock" style="width: 11px; height: 11px;"></i>
                                    <span>H-{{ $diff }} Mendesak</span>
                                </span>
                            @else
                                <span class="badge badge-success" style="font-size: 10.5px;">
                                    {{ $c->status }}
                                </span>
                            @endif
                        </div>
                    </div>

                    <!-- Details -->
                    <div style="padding: 20px 20px 14px;">
                        <h3
                            wire:click="openCompetitionDetail('{{ $c->id }}')"
                            style="font-size: 16.5px; font-weight: 800; color: var(--color-text-primary); line-height: 1.35; margin-bottom: 6px; cursor: pointer;"
                        >
                            {{ $c->title }}
                        </h3>

                        <p style="font-size: 12.5px; color: var(--color-text-secondary); margin-bottom: 12px;">
                            Penyelenggara: <strong>{{ $c->organizer }}</strong>
                        </p>

                        <p style="font-size: 12.5px; color: var(--color-text-muted); line-height: 1.45; margin-bottom: 14px; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;">
                            {{ $c->description }}
                        </p>

                        <!-- Stats Bar -->
                        <div style="display: flex; align-items: center; justify-content: space-between; font-size: 11.5px; color: var(--color-text-secondary); background: var(--color-surface-variant); padding: 8px 12px; border-radius: 8px;">
                            <span>Deadline: <strong>{{ date('d M Y', strtotime($c->deadline)) }}</strong></span>
                            <span>Target: <strong>{{ $c->registered_teams }}/{{ $c->target_teams }} Tim</strong></span>
                        </div>
                    </div>
                </div>

                <!-- Bottom Actions -->
                <div style="padding: 14px 20px; border-top: 1px solid var(--color-border-subtle); display: flex; align-items: center; justify-content: space-between;">
                    <div style="display: flex; align-items: center; gap: 6px;">
                        <button
                            type="button"
                            wire:click="toggleCompetitionBookmark('{{ $c->id }}')"
                            class="btn-icon"
                            title="{{ $isBookmarked ? 'Hapus Simpanan' : 'Simpan Lomba' }}"
                            style="width: 32px; height: 32px; color: {{ $isBookmarked ? 'var(--color-primary)' : 'inherit' }};"
                        >
                            <i data-lucide="bookmark" style="width: 15px; height: 15px; {{ $isBookmarked ? 'fill: currentColor;' : '' }}"></i>
                        </button>

                        <button
                            type="button"
                            wire:click="toggleCompetitionReminder('{{ $c->id }}')"
                            class="btn-icon"
                            title="{{ $hasReminder ? 'Pengingat Aktif' : 'Aktifkan Pengingat Deadline' }}"
                            style="width: 32px; height: 32px; color: {{ $hasReminder ? 'var(--color-warning)' : 'inherit' }};"
                        >
                            <i data-lucide="bell" style="width: 15px; height: 15px; {{ $hasReminder ? 'fill: currentColor;' : '' }}"></i>
                        </button>
                    </div>

                    <div style="display: flex; align-items: center; gap: 8px;">
                        @if($c->guidebook_url && $c->guidebook_url !== '#')
                            <a
                                href="{{ $c->guidebook_url }}"
                                target="_blank"
                                rel="noopener noreferrer"
                                class="btn btn-sm btn-outline"
                                style="font-size: 11.5px; padding: 6px 10px;"
                            >
                                <i data-lucide="file-text" style="width: 13px; height: 13px;"></i>
                                <span>Juknis</span>
                            </a>
                        @endif

                        <button
                            type="button"
                            wire:click="openCompetitionDetail('{{ $c->id }}')"
                            class="btn btn-sm btn-primary"
                            style="font-size: 12px; padding: 6px 14px;"
                        >
                            <span>Lihat Rincian</span>
                        </button>
                    </div>
                </div>
            </div>
        @empty
            <div class="tm-card" style="padding: 48px; text-align: center; color: var(--color-text-muted); grid-column: 1 / -1; background-color: #FFFFFF;">
                <p>Tidak ada kompetisi yang cocok dengan pencarian Anda.</p>
            </div>
        @endforelse
    </div>
</div>
