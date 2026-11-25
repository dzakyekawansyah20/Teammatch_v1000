<div style="padding: 24px 0 60px;">
    <!-- Header -->
    <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 20px; flex-wrap: wrap; gap: 12px;">
        <div>
            <h1 style="font-size: 26px; font-weight: 800; letter-spacing: -0.5px;">
                Proyek & Tim Saya
            </h1>
            <p style="font-size: 13.5px; color: var(--color-text-secondary); margin-top: 2px;">
                Kelola proyek PJBL yang Anda ketuai dan pantau kelompok yang Anda ikuti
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

    <!-- Segmented TabBar -->
    <div
        style="display: flex; gap: 8px; padding: 4px; background-color: #FFFFFF; border-radius: 16px; border: 1px solid var(--color-border); margin-bottom: 22px; max-width: 480px; box-shadow: var(--shadow-subtle);"
    >
        <button
            type="button"
            wire:click="setMyProjectsSubTab('initiated')"
            style="flex: 1; display: flex; align-items: center; justify-content: center; gap: 8px; padding: 10px 16px; border-radius: 12px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.2s ease; background-color: {{ $myProjectsSubTab === 'initiated' ? 'var(--color-primary)' : 'transparent' }}; color: {{ $myProjectsSubTab === 'initiated' ? '#FFFFFF' : 'var(--color-text-secondary)' }};"
        >
            <i data-lucide="folder-git-2" style="width: 15px; height: 15px;"></i>
            <span>Inisiasi Saya</span>
            <span style="font-size: 11px; opacity: 0.85;">({{ $myInitiated->count() }})</span>
        </button>

        <button
            type="button"
            wire:click="setMyProjectsSubTab('joined')"
            style="flex: 1; display: flex; align-items: center; justify-content: center; gap: 8px; padding: 10px 16px; border-radius: 12px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.2s ease; background-color: {{ $myProjectsSubTab === 'joined' ? 'var(--color-primary)' : 'transparent' }}; color: {{ $myProjectsSubTab === 'joined' ? '#FFFFFF' : 'var(--color-text-secondary)' }};"
        >
            <i data-lucide="users" style="width: 15px; height: 15px;"></i>
            <span>Proyek yang Diikuti</span>
            <span style="font-size: 11px; opacity: 0.85;">({{ $myJoined->count() }})</span>
        </button>
    </div>

    <!-- Subtab 1: Proyek yang Saya Inisiasi -->
    @if($myProjectsSubTab === 'initiated')
        <div class="projects-grid">
            @forelse($myInitiated as $p)
                @php
                    $reqCount = \App\Models\JoinRequest::where('proyek_id', $p->id)
                        ->where('jenis_pengajuan', '!=', 'undangan')
                        ->whereIn('status', ['menunggu', 'pending'])
                        ->count();
                @endphp
                <div class="tm-card tm-card-blue-stroke" style="padding: 22px; background-color: #FFFFFF; display: flex; flex-direction: column; justify-content: space-between;">
                    <div>
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px;">
                            <span class="badge badge-sky" style="font-size: 11px;">{{ $p->category ?: 'PJBL' }}</span>
                            <div style="display: flex; align-items: center; gap: 6px;">
                                @if($reqCount > 0)
                                    <span class="badge badge-warning" style="font-size: 11px;">
                                        {{ $reqCount }} Lamaran Masuk
                                    </span>
                                @endif
                                <span class="badge {{ $p->status === 'open' ? 'badge-success' : ($p->status === 'completed' ? 'badge-primary' : 'badge-warning') }}" style="font-size: 11px;">
                                    {{ $p->status === 'open' ? 'Lowongan Buka' : ($p->status === 'completed' ? 'Selesai/Tutup' : ucfirst($p->status)) }}
                                </span>
                            </div>
                        </div>

                        <h3 wire:click="openProjectDetail('{{ $p->id }}')" style="font-size: 17px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 8px; cursor: pointer; line-height: 1.35;">
                            {{ $p->title }}
                        </h3>

                        <p style="font-size: 13px; color: var(--color-text-secondary); line-height: 1.5; margin-bottom: 14px; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;">
                            {{ $p->description }}
                        </p>

                        <!-- Member Slots Indicator -->
                        <div style="background-color: var(--color-surface-variant); padding: 12px; border-radius: 12px; margin-bottom: 16px;">
                            <div style="display: flex; justify-content: space-between; font-size: 12px; font-weight: 700; margin-bottom: 6px;">
                                <span style="color: var(--color-text-primary);">Keterisian Anggota Tim:</span>
                                <span style="color: var(--color-primary);">{{ $p->filled_slots }}/{{ $p->member_slots }} Terisi</span>
                            </div>
                            <div style="height: 6px; background-color: #E2E8F0; border-radius: 999px; overflow: hidden;">
                                <div style="height: 100%; width: {{ ($p->filled_slots / max(1, $p->member_slots)) * 100 }}%; background-color: var(--color-primary); border-radius: 999px;"></div>
                            </div>
                        </div>

                        <!-- Members Avatars -->
                        <div style="display: flex; align-items: center; gap: 8px; margin-bottom: 16px; flex-wrap: wrap;">
                            <span style="font-size: 11.5px; font-weight: 700; color: var(--color-text-muted);">Anggota:</span>
                            @foreach($p->members as $m)
                                <span style="font-size: 11px; background: #FFFFFF; border: 1px solid var(--color-border); padding: 3px 8px; border-radius: 6px; color: var(--color-text-primary);">
                                    <strong>{{ $m->name }}</strong> ({{ $m->role }})
                                </span>
                            @endforeach
                        </div>
                    </div>

                    <!-- Card Bottom Action Row -->
                    <div style="border-top: 1px solid var(--color-border-subtle); padding-top: 14px; display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 8px;">
                        <div style="display: flex; align-items: center; gap: 6px;">
                            <button
                                type="button"
                                wire:click="openProjectForm('{{ $p->id }}')"
                                class="btn btn-sm btn-outline"
                                style="font-size: 11.5px; padding: 5px 10px;"
                                title="Edit Detail Proyek"
                            >
                                <i data-lucide="edit" style="width: 13px; height: 13px;"></i>
                                <span>Edit</span>
                            </button>
                            <button
                                type="button"
                                wire:click="toggleCloseProject('{{ $p->id }}')"
                                class="btn btn-sm btn-outline"
                                style="font-size: 11.5px; padding: 5px 10px;"
                                title="{{ $p->status === 'open' ? 'Tutup Lowongan' : 'Buka Lowongan' }}"
                            >
                                <i data-lucide="{{ $p->status === 'open' ? 'lock' : 'unlock' }}" style="width: 13px; height: 13px;"></i>
                                <span>{{ $p->status === 'open' ? 'Tutup' : 'Buka' }}</span>
                            </button>
                            <button
                                type="button"
                                wire:click="deleteProject('{{ $p->id }}')"
                                onclick="confirm('Hapus proyek ini secara permanen?') || event.stopImmediatePropagation()"
                                class="btn btn-sm btn-outline"
                                style="font-size: 11.5px; padding: 5px 10px; color: var(--color-error); border-color: #FECACA;"
                                title="Hapus Proyek"
                            >
                                <i data-lucide="trash-2" style="width: 13px; height: 13px;"></i>
                            </button>
                        </div>

                        <div style="display: flex; align-items: center; gap: 6px;">
                            <button
                                type="button"
                                wire:click="openProjectRecommendations('{{ $p->id }}')"
                                class="btn btn-sm btn-outline"
                                style="font-size: 11.5px; padding: 5px 12px; color: var(--color-primary); border-color: #BFDBFE; font-weight: 700;"
                                title="Lihat Rekomendasi Rekan Tim (SAW)"
                            >
                                <i data-lucide="sparkles" style="width: 13px; height: 13px;"></i>
                                <span>Rekomendasi SAW</span>
                            </button>
                            <button
                                type="button"
                                wire:click="openProjectDetail('{{ $p->id }}')"
                                class="btn btn-sm btn-primary"
                                style="font-size: 12px; padding: 6px 14px;"
                            >
                                <span>Kelola Anggota</span>
                            </button>
                        </div>
                    </div>
                </div>
            @empty
                <div class="tm-card" style="padding: 48px; text-align: center; color: var(--color-text-muted); grid-column: 1 / -1; background-color: #FFFFFF;">
                    <div style="width: 48px; height: 48px; border-radius: 50%; background: var(--color-primary-pale); color: var(--color-primary); display: flex; align-items: center; justify-content: center; margin: 0 auto 12px;">
                        <i data-lucide="folder-plus" style="width: 24px; height: 24px;"></i>
                    </div>
                    <h3 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 4px;">
                        Belum Menginisiasi Proyek
                    </h3>
                    <p style="font-size: 13px; max-width: 360px; margin: 0 auto 16px;">
                        Punya ide proyek PJBL menarik? Inisiasi proyek sekarang dan rekrut rekan tim dengan bantuan rekomendasi SPK SAW!
                    </p>
                    <button type="button" wire:click="openProjectForm" class="btn btn-primary btn-sm">
                        <i data-lucide="plus-circle" style="width: 15px; height: 15px;"></i>
                        <span>Buat Proyek Baru Sekarang</span>
                    </button>
                </div>
            @endforelse
        </div>
    @else
        <!-- Subtab 2: Proyek yang Saya Ikuti -->
        <div class="projects-grid">
            @forelse($myJoined as $p)
                <div class="tm-card tm-card-blue-stroke" style="padding: 22px; background-color: #FFFFFF; display: flex; flex-direction: column; justify-content: space-between;">
                    <div>
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px;">
                            <span class="badge badge-sky" style="font-size: 11px;">{{ $p->category ?: 'PJBL' }}</span>
                            <span class="badge badge-success" style="font-size: 11px;">
                                Anggota Aktif
                            </span>
                        </div>

                        <h3 wire:click="openProjectDetail('{{ $p->id }}')" style="font-size: 17px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 8px; cursor: pointer; line-height: 1.35;">
                            {{ $p->title }}
                        </h3>

                        <p style="font-size: 13px; color: var(--color-text-secondary); line-height: 1.5; margin-bottom: 14px; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;">
                            {{ $p->description }}
                        </p>

                        <div style="font-size: 12.5px; color: var(--color-text-muted); margin-bottom: 16px;">
                            Ketua Proyek: <strong>{{ $p->owner_name }}</strong> ({{ $p->prodi }})
                        </div>
                    </div>

                    <div style="border-top: 1px solid var(--color-border-subtle); padding-top: 14px; display: flex; align-items: center; justify-content: space-between;">
                        <button
                            type="button"
                            wire:click="openChatWith('{{ $p->owner_id }}')"
                            class="btn btn-sm btn-outline"
                            style="font-size: 12px;"
                        >
                            <i data-lucide="message-square" style="width: 14px; height: 14px;"></i>
                            <span>Chat Ketua</span>
                        </button>

                        <button
                            type="button"
                            wire:click="openProjectDetail('{{ $p->id }}')"
                            class="btn btn-sm btn-primary"
                            style="font-size: 12px;"
                        >
                            <span>Detail Tim</span>
                        </button>
                    </div>
                </div>
            @empty
                <div class="tm-card" style="padding: 48px; text-align: center; color: var(--color-text-muted); grid-column: 1 / -1; background-color: #FFFFFF;">
                    <div style="width: 48px; height: 48px; border-radius: 50%; background: var(--color-primary-pale); color: var(--color-primary); display: flex; align-items: center; justify-content: center; margin: 0 auto 12px;">
                        <i data-lucide="users" style="width: 24px; height: 24px;"></i>
                    </div>
                    <h3 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 4px;">
                        Belum Bergabung di Tim Lain
                    </h3>
                    <p style="font-size: 13px; max-width: 360px; margin: 0 auto 16px;">
                        Anda belum terdaftar sebagai anggota di proyek mahasiswa lain. Jelajahi lowongan proyek dan kirimkan lamaran!
                    </p>
                    <button type="button" wire:click="setTab('discovery')" class="btn btn-primary btn-sm">
                        <i data-lucide="compass" style="width: 15px; height: 15px;"></i>
                        <span>Jelajah Lowongan Proyek</span>
                    </button>
                </div>
            @endforelse
        </div>
    @endif
</div>
