<div style="padding-bottom: 60px;">
    <!-- 1. Header Greeting -->
    <div style="margin-bottom: 20px;">
        <h1 style="font-size: 26px; font-weight: 800; color: var(--color-text-primary); letter-spacing: -0.5px; line-height: 1.25;">
            Selamat Datang,<br />
            Temukan <span style="color: var(--color-primary);">Tim Terbaikmu</span>
        </h1>
    </div>

    <!-- 2. Pusat Informasi Lomba Banner -->
    <div
        class="tm-card tm-card-blue-stroke"
        style="padding: 20px 24px; background: linear-gradient(135deg, #EFF6FF 0%, #DBEAFE 50%, #EFF6FF 100%); border-radius: 24px; border: 1.5px solid #BFDBFE; box-shadow: 0 4px 20px -2px rgba(37, 99, 235, 0.08); margin-bottom: 22px;"
    >
        <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 16px;">
            <div style="display: flex; align-items: center; gap: 12px;">
                <div style="width: 42px; height: 42px; border-radius: 50%; background-color: var(--color-primary); color: #FFFFFF; display: flex; align-items: center; justify-content: center; box-shadow: 0 4px 12px rgba(37, 99, 235, 0.25); flex-shrink: 0;">
                    <i data-lucide="trophy" style="width: 20px; height: 20px;"></i>
                </div>
                <div>
                    <h3 style="font-size: 16.5px; font-weight: 800; color: var(--color-text-primary);">
                        Pusat Informasi Lomba
                    </h3>
                    <p style="font-size: 12px; color: var(--color-text-secondary); margin-top: 1px;">
                        Katalog lomba terpusat & pengingat deadline
                    </p>
                </div>
            </div>

            <span style="padding: 4px 12px; background-color: #2563EB; color: #FFFFFF; border-radius: 9999px; font-size: 12px; font-weight: 700;">
                {{ $urgentCompetitions->count() }} Mendesak
            </span>
        </div>

        @if($urgentCompetitions->isNotEmpty())
            @php $topComp = $urgentCompetitions->first(); @endphp
            <div
                wire:click="openCompetitionDetail('{{ $topComp->id }}')"
                style="background-color: #FFFFFF; border-radius: 16px; padding: 12px 16px; border: 1px solid #BFDBFE; display: flex; align-items: center; justify-content: space-between; cursor: pointer; margin-bottom: 16px; box-shadow: 0 2px 8px rgba(15, 23, 42, 0.04);"
            >
                <div style="display: flex; align-items: center; gap: 12px; min-width: 0;">
                    <div style="width: 36px; height: 36px; border-radius: 10px; background-color: #FEE2E2; color: #DC2626; display: flex; align-items: center; justify-content: center; flex-shrink: 0;">
                        <i data-lucide="clock" style="width: 18px; height: 18px;"></i>
                    </div>
                    <div style="min-width: 0;">
                        <div style="font-size: 13.5px; font-weight: 700; color: var(--color-text-primary); white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">
                            {{ $topComp->title }}
                        </div>
                        <div style="font-size: 11.5px; color: var(--color-text-secondary); margin-top: 2px;">
                            Sisa {{ ceil((strtotime($topComp->deadline) - time()) / 86400) }} hari lagi • {{ $topComp->category }}
                        </div>
                    </div>
                </div>
                <i data-lucide="chevron-right" style="width: 18px; height: 18px; color: var(--color-text-muted); flex-shrink: 0; margin-left: 8px;"></i>
            </div>
        @endif

        <div style="display: flex; align-items: center; justify-content: space-between;">
            <div style="display: inline-flex; align-items: center; gap: 6px; padding: 4px 12px; background-color: #FFFFFF; border-radius: 9999px; border: 1px solid #BFDBFE; font-size: 12px; font-weight: 700; color: var(--color-primary);">
                <i data-lucide="sparkles" style="width: 13px; height: 13px;"></i>
                <span>{{ $competitions->count() }} Lomba Tersedia</span>
            </div>

            <div wire:click="setTab('competitions')" style="display: flex; align-items: center; gap: 4px; font-size: 13px; font-weight: 700; color: var(--color-primary); cursor: pointer;">
                <span>Buka Katalog</span>
                <i data-lucide="chevron-right" style="width: 16px; height: 16px;"></i>
            </div>
        </div>
    </div>

    <!-- 3. Quick Action Stadium Pills (1:1 Identik Versi Asli & Gambar) -->
    <div style="margin-bottom: 32px;">
        <div style="display: flex; align-items: center; justify-content: center; gap: 12px; flex-wrap: wrap; padding-bottom: 6px;">
            <!-- 1. Buat Proyek -->
            <div
                wire:click="openProjectForm"
                style="padding: 6px 18px 6px 10px; background-color: #FFFFFF; border: 1.5px solid #BFDBFE; border-radius: 9999px; display: inline-flex; align-items: center; gap: 10px; cursor: pointer; box-shadow: 0 2px 8px rgba(37, 99, 235, 0.05); transition: all 0.18s ease; flex-shrink: 0;"
                class="tm-card-interactive"
            >
                <div style="width: 28px; height: 28px; border-radius: 50%; background-color: #EFF6FF; display: flex; align-items: center; justify-content: center; color: var(--color-primary); flex-shrink: 0;">
                    <i data-lucide="plus-circle" style="width: 17px; height: 17px;"></i>
                </div>
                <span style="font-size: 13.5px; font-weight: 700; color: #1E3A8A;">Buat Proyek</span>
            </div>

            <!-- 2. Proyek Saya -->
            <div
                wire:click="setTab('my-projects')"
                style="padding: 6px 18px 6px 10px; background-color: #FFFFFF; border: 1.5px solid #BFDBFE; border-radius: 9999px; display: inline-flex; align-items: center; gap: 10px; cursor: pointer; box-shadow: 0 2px 8px rgba(37, 99, 235, 0.05); transition: all 0.18s ease; flex-shrink: 0;"
                class="tm-card-interactive"
            >
                <div style="width: 28px; height: 28px; border-radius: 50%; background-color: #EFF6FF; display: flex; align-items: center; justify-content: center; color: var(--color-primary); flex-shrink: 0;">
                    <i data-lucide="folder" style="width: 17px; height: 17px;"></i>
                </div>
                <span style="font-size: 13.5px; font-weight: 700; color: #1E3A8A;">Proyek Saya</span>
            </div>

            <!-- 3. Undangan Bergabung -->
            <div
                wire:click="setTab('invitations')"
                style="padding: 6px 18px 6px 10px; background-color: #FFFFFF; border: 1.5px solid #BFDBFE; border-radius: 9999px; display: inline-flex; align-items: center; gap: 10px; cursor: pointer; box-shadow: 0 2px 8px rgba(37, 99, 235, 0.05); transition: all 0.18s ease; flex-shrink: 0;"
                class="tm-card-interactive"
            >
                <div style="width: 28px; height: 28px; border-radius: 50%; background-color: #EFF6FF; display: flex; align-items: center; justify-content: center; color: var(--color-primary); flex-shrink: 0;">
                    <i data-lucide="mail" style="width: 17px; height: 17px;"></i>
                </div>
                <span style="font-size: 13.5px; font-weight: 700; color: #1E3A8A;">Undangan Bergabung</span>
                @if($pendingInvitationCount > 0)
                    <span style="background-color: #DC2626; color: #FFFFFF; border-radius: 50%; width: 20px; height: 20px; display: inline-flex; align-items: center; justify-content: center; font-size: 11px; font-weight: 800; margin-left: 2px;">
                        {{ $pendingInvitationCount }}
                    </span>
                @endif
            </div>

            <!-- 4. Permintaan Bergabung -->
            <div
                wire:click="setTab('join-requests')"
                style="padding: 6px 18px 6px 10px; background-color: #FFFFFF; border: 1.5px solid #BFDBFE; border-radius: 9999px; display: inline-flex; align-items: center; gap: 10px; cursor: pointer; box-shadow: 0 2px 8px rgba(37, 99, 235, 0.05); transition: all 0.18s ease; flex-shrink: 0;"
                class="tm-card-interactive"
            >
                <div style="width: 28px; height: 28px; border-radius: 50%; background-color: #EFF6FF; display: flex; align-items: center; justify-content: center; color: var(--color-primary); flex-shrink: 0;">
                    <i data-lucide="user-plus" style="width: 17px; height: 17px;"></i>
                </div>
                <span style="font-size: 13.5px; font-weight: 700; color: #1E3A8A;">Permintaan Bergabung</span>
                @if($incomingJoinRequestCount > 0)
                    <span style="background-color: #DC2626; color: #FFFFFF; border-radius: 50%; width: 20px; height: 20px; display: inline-flex; align-items: center; justify-content: center; font-size: 11px; font-weight: 800; margin-left: 2px;">
                        {{ $incomingJoinRequestCount }}
                    </span>
                @endif
            </div>
        </div>
    </div>

    <!-- 4. Rekomendasi Lowongan Proyek (Identik 1:1 ProjectCard) -->
    <div>
        <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 16px;">
            <div>
                <h2 style="font-size: 20px; font-weight: 800; color: var(--color-text-primary);">Rekomendasi Proyek</h2>
                <p style="font-size: 13px; color: var(--color-text-secondary); margin-top: 2px;">
                    Disesuaikan dengan keahlian & profilmu
                </p>
            </div>

            <span wire:click="setTab('discovery')" style="font-size: 13.5px; font-weight: 700; color: var(--color-primary); cursor: pointer;">
                Lihat Semua
            </span>
        </div>

        @if($projects->isNotEmpty())
            <div class="projects-grid">
                @foreach($projects->take(4) as $project)
                    @include('livewire.student.partials.project-card', ['project' => $project])
                @endforeach
            </div>
        @else
            <div
                class="tm-card"
                style="padding: 36px 20px; text-align: center; background-color: #FFFFFF; border-radius: 20px; border: 1.5px dashed #BFDBFE;"
            >
                <div style="width: 48px; height: 48px; border-radius: 50%; background-color: #EFF6FF; color: var(--color-primary); display: inline-flex; align-items: center; justify-content: center; margin-bottom: 12px;">
                    <i data-lucide="inbox" style="width: 24px; height: 24px;"></i>
                </div>
                <h3 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 4px;">
                    Belum Ada Rekomendasi Proyek yang Tersedia
                </h3>
                <p style="font-size: 13px; color: var(--color-text-secondary); max-width: 480px; margin: 0 auto 16px auto; line-height: 1.45;">
                    Saat ini seluruh lowongan proyek mungkin sedang penuh, sudah Anda ikuti, memiliki undangan aktif, atau belum ada lowongan proyek yang aktif.
                </p>
                <button
                    type="button"
                    wire:click="setTab('discovery')"
                    class="btn btn-primary btn-sm"
                    style="border-radius: 9999px; padding: 6px 18px;"
                >
                    Jelajah Seluruh Proyek
                </button>
            </div>
        @endif
    </div>
</div>
