<div style="padding: 24px 0 60px;">
    <!-- Header -->
    <div style="margin-bottom: 22px;">
        <div style="display: flex; align-items: center; gap: 8px; color: var(--color-primary); font-weight: 700; font-size: 13px; margin-bottom: 4px;">
            <i data-lucide="users" style="width: 16px; height: 16px;"></i>
            <span>Kolaborasi Tim PJBL</span>
        </div>
        <h1 style="font-size: 26px; font-weight: 800; letter-spacing: -0.5px;">
            Permintaan Bergabung
        </h1>
        <p style="font-size: 13.5px; color: var(--color-text-secondary); margin-top: 2px;">
            Kelola lamaran masuk dari mahasiswa lain untuk proyek Anda dan pantau permohonan yang Anda ajukan.
        </p>
    </div>

    <!-- Segmented TabBar -->
    <div
        style="display: flex; gap: 8px; padding: 4px; background-color: #FFFFFF; border-radius: 16px; border: 1px solid var(--color-border); margin-bottom: 22px; max-width: 480px; box-shadow: var(--shadow-subtle);"
    >
        <button
            type="button"
            wire:click="setJoinReqSubTab('incoming')"
            style="flex: 1; display: flex; align-items: center; justify-content: center; gap: 8px; padding: 10px 16px; border-radius: 12px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.2s ease; background-color: {{ $joinReqSubTab === 'incoming' ? 'var(--color-primary)' : 'transparent' }}; color: {{ $joinReqSubTab === 'incoming' ? '#FFFFFF' : 'var(--color-text-secondary)' }};"
        >
            <i data-lucide="user-plus" style="width: 15px; height: 15px;"></i>
            <span>Permintaan Masuk</span>
            @if($incomingJoinRequestCount > 0)
                <span style="background-color: {{ $joinReqSubTab === 'incoming' ? 'rgba(255,255,255,0.25)' : 'var(--color-warning)' }}; color: {{ $joinReqSubTab === 'incoming' ? '#FFFFFF' : '#78350F' }}; font-size: 11px; font-weight: 800; border-radius: 999px; padding: 1px 7px;">
                    {{ $incomingJoinRequestCount }}
                </span>
            @endif
        </button>

        <button
            type="button"
            wire:click="setJoinReqSubTab('outgoing')"
            style="flex: 1; display: flex; align-items: center; justify-content: center; gap: 8px; padding: 10px 16px; border-radius: 12px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.2s ease; background-color: {{ $joinReqSubTab === 'outgoing' ? 'var(--color-primary)' : 'transparent' }}; color: {{ $joinReqSubTab === 'outgoing' ? '#FFFFFF' : 'var(--color-text-secondary)' }};"
        >
            <i data-lucide="send" style="width: 15px; height: 15px;"></i>
            <span>Permintaan Keluar</span>
            <span style="font-size: 11px; opacity: 0.8;">({{ $outgoingJoinRequests->count() }})</span>
        </button>
    </div>

    <!-- Content: 1. Incoming Requests -->
    @if($joinReqSubTab === 'incoming')
        <div>
            @if($incomingJoinRequests->isEmpty())
                <div class="tm-card" style="padding: 48px; text-align: center; background-color: #FFFFFF;">
                    <div style="width: 48px; height: 48px; border-radius: 50%; background: var(--color-primary-pale); color: var(--color-primary); display: flex; align-items: center; justify-content: center; margin: 0 auto 14px;">
                        <i data-lucide="users" style="width: 24px; height: 24px;"></i>
                    </div>
                    <h3 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 6px;">
                        Belum Ada Permintaan Masuk
                    </h3>
                    <p style="font-size: 13px; color: var(--color-text-secondary); max-width: 400px; margin: 0 auto;">
                        Saat ini belum ada mahasiswa yang melamar pada lowongan proyek yang Anda inisiasi.
                    </p>
                </div>
            @else
                <div style="display: flex; flex-direction: column; gap: 14px;">
                    @foreach($incomingJoinRequests as $req)
                        <div class="tm-card tm-card-blue-stroke" style="padding: 20px; background-color: #FFFFFF;">
                            <div style="display: flex; align-items: flex-start; justify-content: space-between; flex-wrap: wrap; gap: 12px; margin-bottom: 14px;">
                                <div style="display: flex; align-items: center; gap: 12px;">
                                    <img
                                        src="{{ $req->student?->avatar ?? 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150' }}"
                                        alt="{{ $req->student?->name ?? 'Mahasiswa' }}"
                                        style="width: 44px; height: 44px; border-radius: 50%; object-fit: cover; border: 2px solid var(--color-primary);"
                                    />
                                    <div>
                                        <div style="display: flex; align-items: center; gap: 8px;">
                                            <h4 style="font-size: 15px; font-weight: 800; color: var(--color-text-primary);">
                                                {{ $req->student?->name ?? 'Mahasiswa' }}
                                            </h4>
                                            @if($req->student && $req->student->gpa !== null)
                                                <span class="badge badge-sky" style="font-size: 10.5px;">
                                                    IPK {{ number_format((float) $req->student->gpa, 2) }}
                                                </span>
                                            @endif
                                        </div>
                                        <div style="font-size: 12px; color: var(--color-text-secondary); margin-top: 1px;">
                                            {{ $req->student?->prodi ?? 'Mahasiswa' }} @if($req->student?->cohort)(Angkatan {{ $req->student->cohort }})@endif
                                        </div>
                                    </div>
                                </div>

                                <div>
                                    @if($req->status === 'pending')
                                        <span class="badge badge-warning" style="font-size: 11px;">
                                            <i data-lucide="clock" style="width: 12px; height: 12px;"></i>
                                            <span>Menunggu Respon Anda</span>
                                        </span>
                                    @elseif($req->status === 'accepted')
                                        <span class="badge badge-success" style="font-size: 11px;">
                                            <i data-lucide="check" style="width: 12px; height: 12px;"></i>
                                            <span>Diterima ke Tim</span>
                                        </span>
                                    @else
                                        <span class="badge badge-danger" style="font-size: 11px;">
                                            Ditolak
                                        </span>
                                    @endif
                                </div>
                            </div>

                            <!-- Application Details -->
                            <div style="background-color: var(--color-surface-variant); padding: 14px; border-radius: 12px; border: 1px solid var(--color-border); margin-bottom: 16px;">
                                <div style="font-size: 12px; margin-bottom: 6px;">
                                    <span style="color: var(--color-text-muted); font-weight: 600;">Melamar untuk Proyek:</span>
                                    <strong style="color: var(--color-primary-dark); margin-left: 4px;">{{ $req->project->title ?? 'Proyek' }}</strong>
                                </div>
                                <div style="font-size: 12px; margin-bottom: 8px;">
                                    <span style="color: var(--color-text-muted); font-weight: 600;">Posisi yang Dilamar:</span>
                                    <span class="badge badge-primary" style="font-size: 11px; margin-left: 6px;">{{ ($req->role_applied && $req->role_applied !== 'lamaran') ? $req->role_applied : 'Anggota Tim' }}</span>
                                </div>
                                @if($req->message)
                                    <p style="font-size: 12.5px; color: var(--color-text-primary); font-style: italic; background: #FFFFFF; padding: 10px 12px; border-radius: 8px; border: 1px solid var(--color-border-subtle);">
                                        "{{ $req->message }}"
                                    </p>
                                @endif
                            </div>

                            <!-- Actions -->
                            <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 10px;">
                                <div style="display: flex; align-items: center; gap: 8px;">
                                    <button
                                        type="button"
                                        wire:click="openCandidateDetail('{{ $req->student_id }}')"
                                        class="btn btn-sm btn-outline"
                                        style="font-size: 12px;"
                                    >
                                        <i data-lucide="user" style="width: 14px; height: 14px;"></i>
                                        <span>Lihat Profil & Portofolio</span>
                                    </button>
                                    <button
                                        type="button"
                                        wire:click="openChatWith('{{ $req->student_id }}')"
                                        class="btn btn-sm btn-outline"
                                        style="font-size: 12px;"
                                    >
                                        <i data-lucide="message-square" style="width: 14px; height: 14px;"></i>
                                        <span>Kirim Chat</span>
                                    </button>
                                </div>

                                @if($req->status === 'pending')
                                    <div style="display: flex; align-items: center; gap: 8px;">
                                        <button
                                            type="button"
                                            wire:click="openRejectJoinReqModal('{{ $req->id }}')"
                                            class="btn btn-sm btn-danger"
                                            style="font-size: 12px;"
                                        >
                                            <i data-lucide="x" style="width: 14px; height: 14px;"></i>
                                            <span>Tolak</span>
                                        </button>
                                        <button
                                            type="button"
                                            wire:click="acceptJoinRequest('{{ $req->id }}')"
                                            class="btn btn-sm btn-success"
                                            style="font-size: 12px;"
                                        >
                                            <i data-lucide="check" style="width: 14px; height: 14px;"></i>
                                            <span>Terima ke Tim</span>
                                        </button>
                                    </div>
                                @endif
                            </div>
                        </div>
                    @endforeach
                </div>
            @endif
        </div>
    @else
        <!-- Content: 2. Outgoing Requests -->
        <div>
            @if($outgoingJoinRequests->isEmpty())
                <div class="tm-card" style="padding: 48px; text-align: center; background-color: #FFFFFF;">
                    <div style="width: 48px; height: 48px; border-radius: 50%; background: var(--color-primary-pale); color: var(--color-primary); display: flex; align-items: center; justify-content: center; margin: 0 auto 14px;">
                        <i data-lucide="send" style="width: 24px; height: 24px;"></i>
                    </div>
                    <h3 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 6px;">
                        Belum Ada Lamaran Terkirim
                    </h3>
                    <p style="font-size: 13px; color: var(--color-text-secondary); max-width: 400px; margin: 0 auto 16px;">
                        Jelajahi lowongan proyek PJBL menarik dan ajukan lamaran untuk posisi yang cocok dengan keahlian Anda.
                    </p>
                    <button wire:click="setTab('discovery')" class="btn btn-primary btn-sm">
                        <i data-lucide="compass" style="width: 15px; height: 15px;"></i>
                        <span>Jelajah Proyek Sekarang</span>
                    </button>
                </div>
            @else
                <div style="display: flex; flex-direction: column; gap: 14px;">
                    @foreach($outgoingJoinRequests as $req)
                        <div class="tm-card tm-card-blue-stroke" style="padding: 20px; background-color: #FFFFFF;">
                            <div style="display: flex; align-items: flex-start; justify-content: space-between; flex-wrap: wrap; gap: 12px; margin-bottom: 12px;">
                                <div>
                                    <span class="badge badge-sky" style="font-size: 10.5px; margin-bottom: 4px;">{{ $req->project->category ?? 'PJBL' }}</span>
                                    <h4 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary);">
                                        {{ $req->project->title ?? 'Proyek' }}
                                    </h4>
                                    <div style="font-size: 12px; color: var(--color-text-secondary); margin-top: 2px;">
                                        Inisiator: <strong>{{ $req->project->owner_name ?? 'Mahasiswa' }}</strong> ({{ $req->project->prodi ?? 'Prodi' }})
                                    </div>
                                </div>

                                <div>
                                    @if($req->status === 'pending')
                                        <span class="badge badge-warning" style="font-size: 11px;">
                                            <i data-lucide="clock" style="width: 12px; height: 12px;"></i>
                                            <span>Menunggu Keputusan</span>
                                        </span>
                                    @elseif($req->status === 'accepted')
                                        <span class="badge badge-success" style="font-size: 11px;">
                                            <i data-lucide="check" style="width: 12px; height: 12px;"></i>
                                            <span>Diterima Menjadi Anggota</span>
                                        </span>
                                    @else
                                        <span class="badge badge-danger" style="font-size: 11px;">
                                            Tidak Diterima
                                        </span>
                                    @endif
                                </div>
                            </div>

                            <div style="padding: 12px; background: var(--color-surface-variant); border-radius: 10px; font-size: 12.5px; margin-bottom: 14px;">
                                <div><strong>Posisi Dilamar:</strong> <span class="badge badge-primary" style="font-size: 10.5px;">{{ ($req->role_applied && $req->role_applied !== 'lamaran') ? $req->role_applied : 'Anggota Tim' }}</span></div>
                                @if($req->message)
                                    <div style="margin-top: 6px; color: var(--color-text-secondary);">
                                        "{{ $req->message }}"
                                    </div>
                                @endif
                                @if($req->response_note)
                                    <div style="margin-top: 8px; padding-top: 8px; border-top: 1px dashed var(--color-border); color: #991B1B; font-weight: 600;">
                                        Catatan Inisiator: {{ $req->response_note }}
                                    </div>
                                @endif
                            </div>

                            <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 8px;">
                                <div style="display: flex; align-items: center; gap: 8px;">
                                    <button
                                        type="button"
                                        wire:click="openProjectDetail('{{ $req->project_id }}')"
                                        class="btn btn-sm btn-outline"
                                        style="font-size: 12px;"
                                    >
                                        <i data-lucide="folder-search" style="width: 14px; height: 14px;"></i>
                                        <span>Buka Detail Proyek</span>
                                    </button>
                                    @if($req->project)
                                        <button
                                            type="button"
                                            wire:click="openChatWith('{{ $req->project->owner_id }}')"
                                            class="btn btn-sm btn-outline"
                                            style="font-size: 12px;"
                                        >
                                            <i data-lucide="message-square" style="width: 14px; height: 14px;"></i>
                                            <span>Chat Inisiator</span>
                                        </button>
                                    @endif
                                </div>

                                @if($req->status === 'pending')
                                    <button
                                        type="button"
                                        wire:click="cancelJoinRequest('{{ $req->id }}')"
                                        onclick="confirm('Batalkan pengajuan lamaran ini?') || event.stopImmediatePropagation()"
                                        class="btn btn-sm btn-outline"
                                        style="color: var(--color-error); border-color: #FECACA; font-size: 12px;"
                                    >
                                        <i data-lucide="x" style="width: 14px; height: 14px;"></i>
                                        <span>Batalkan Lamaran</span>
                                    </button>
                                @endif
                            </div>
                        </div>
                    @endforeach
                </div>
            @endif
        </div>
    @endif
</div>
