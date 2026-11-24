@php
    $remainingSlots = max(0, $project->member_slots - $project->filled_slots);
    $categoryBadgeClass = match($project->category) {
        'IoT & Lingkungan' => 'badge-success',
        'EdTech' => 'badge-sky',
        'Healthcare' => 'badge-warning',
        'Artificial Intelligence' => 'badge-purple',
        default => 'badge-primary',
    };
    $isBookmarked = in_array($project->id, $bookmarkedProjectIds ?? []);
@endphp

<div
    wire:click="openProjectDetail('{{ $project->id }}')"
    class="tm-card tm-card-interactive tm-card-blue-stroke"
    style="padding: 20px; cursor: pointer; display: flex; flex-direction: column; justify-content: space-between; height: 100%; position: relative; background-color: #FFFFFF; overflow: hidden;"
>
    <div>
        {{-- Poster / Pamflet Proyek (Opsional) --}}
        @if($project->poster_url)
            <div
                style="position: relative; height: 140px; margin: -20px -20px 16px -20px; overflow: hidden; background-color: #F1F5F9;"
            >
                <img
                    src="{{ $project->poster_url }}"
                    alt="{{ $project->title }}"
                    style="width: 100%; height: 100%; object-fit: cover; display: block;"
                />
                <div
                    style="position: absolute; inset: 0; background: linear-gradient(to top, rgba(15, 23, 42, 0.45) 0%, transparent 60%);"
                ></div>
                <div
                    style="position: absolute; top: 10px; right: 10px; background-color: rgba(15, 23, 42, 0.7); backdrop-filter: blur(4px); color: #FFFFFF; font-size: 11px; font-weight: 700; padding: 3px 8px; border-radius: 9999px; display: flex; align-items: center; gap: 4px;"
                >
                    <i data-lucide="image" style="width: 11px; height: 11px;"></i>
                    <span>Pamflet Proyek</span>
                </div>
            </div>
        @endif

        {{-- Top Badges: Category & Slot Status --}}
        <div
            style="display: flex; align-items: center; justify-content: space-between; gap: 8px; margin-bottom: 12px; flex-wrap: wrap;"
        >
            <div style="display: flex; align-items: center; gap: 6px;">
                <span class="badge {{ $categoryBadgeClass }}">
                    {{ $project->category ?: 'PJBL' }}
                </span>
                @if(isset($project->match_percentage))
                    <span class="badge badge-sky" style="font-weight: 700; font-size: 11px;">
                        <i data-lucide="sparkles" style="width: 12px; height: 12px;"></i>
                        <span>{{ $project->match_percentage }}% Cocok</span>
                    </span>
                @endif
            </div>

            <span
                class="badge"
                style="background-color: {{ $remainingSlots > 0 ? 'var(--color-primary-pale)' : '#F1F5F9' }}; color: {{ $remainingSlots > 0 ? 'var(--color-primary)' : 'var(--color-text-muted)' }}; border: 1px solid {{ $remainingSlots > 0 ? 'var(--color-primary-light)' : '#E2E8F0' }};"
            >
                <i data-lucide="users" style="width: 12px; height: 12px;"></i>
                <span>
                    {{ $remainingSlots > 0 ? "Sisa {$remainingSlots} dari {$project->member_slots} Slot" : 'Kuota Penuh' }}
                </span>
            </span>
        </div>

        {{-- Title --}}
        <h3
            style="font-size: 17px; font-weight: 800; color: var(--color-text-primary); line-height: 1.35; margin-bottom: 8px;"
        >
            {{ $project->title }}
        </h3>

        {{-- Description Snippet --}}
        <p
            style="font-size: 13.5px; color: var(--color-text-secondary); line-height: 1.45; margin-bottom: 16px; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;"
        >
            {{ $project->description }}
        </p>

        {{-- Required Skills / Skill Slots Chips --}}
        <div style="display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 16px;">
            @foreach($project->required_skills ?? [] as $skill)
                @php
                    $slotCount = $project->skill_slots[$skill] ?? null;
                @endphp
                <span
                    style="font-size: 11.5px; font-weight: 600; color: var(--color-text-primary); background-color: var(--color-surface-variant); padding: 3px 9px; border-radius: 8px; border: 1px solid #E2E8F0;"
                >
                    {{ $skill }}{{ $slotCount ? " ({$slotCount} Org)" : '' }}
                </span>
            @endforeach
        </div>
    </div>

    {{-- Bottom Footer: Inisiator & Actions --}}
    <div
        style="border-top: 1px solid var(--color-border-subtle); padding-top: 12px; display: flex; align-items: center; justify-content: space-between;"
    >
        {{-- Creator Info --}}
        <div style="display: flex; align-items: center; gap: 8px;">
            <div
                style="width: 28px; height: 28px; border-radius: 50%; background-color: var(--color-primary-light); color: var(--color-primary-dark); display: flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 800; flex-shrink: 0;"
            >
                {{ substr($project->owner_name ?? 'M', 0, 1) }}
            </div>
            <div>
                <div
                    style="font-size: 12px; font-weight: 700; color: var(--color-text-primary); line-height: 1.1;"
                >
                    {{ $project->owner_name ?? 'Mahasiswa' }}
                </div>
                <div
                    style="font-size: 10.5px; color: var(--color-text-muted); display: flex; align-items: center; gap: 4px; margin-top: 2px;"
                >
                    <i data-lucide="calendar" style="width: 11px; height: 11px;"></i>
                    <span>Batas {{ $project->deadline ?? '2026-12-15' }}</span>
                </div>
            </div>
        </div>

        {{-- Action Buttons: Share & Bookmark & Chevron Right --}}
        <div style="display: flex; align-items: center; gap: 6px;">
            <button
                type="button"
                wire:click.stop="shareProject('{{ $project->id }}')"
                class="btn-icon"
                style="width: 34px; height: 34px;"
                title="Bagikan Lowongan Proyek"
            >
                <i data-lucide="share-2" style="width: 15px; height: 15px;"></i>
            </button>

            <button
                type="button"
                wire:click.stop="toggleProjectBookmark('{{ $project->id }}')"
                class="btn-icon"
                style="width: 34px; height: 34px; color: {{ $isBookmarked ? 'var(--color-primary)' : 'var(--color-text-secondary)' }}; background-color: {{ $isBookmarked ? 'var(--color-primary-pale)' : 'var(--color-surface)' }}; border-color: {{ $isBookmarked ? 'var(--color-primary-light)' : 'var(--color-border)' }};"
                title="{{ $isBookmarked ? 'Hapus dari Tersimpan' : 'Simpan Proyek' }}"
            >
                <i data-lucide="bookmark" style="width: 15px; height: 15px; fill: {{ $isBookmarked ? 'currentColor' : 'none' }};"></i>
            </button>

            <div
                style="width: 28px; height: 28px; border-radius: 50%; background-color: var(--color-primary-pale); color: var(--color-primary); display: flex; align-items: center; justify-content: center; flex-shrink: 0;"
            >
                <i data-lucide="chevron-right" style="width: 16px; height: 16px;"></i>
            </div>
        </div>
    </div>
</div>
