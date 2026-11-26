<div style="padding: 24px 0 60px;">
    <!-- Header -->
    <div style="margin-bottom: 22px;">
        <div style="display: flex; align-items: center; gap: 8px; color: var(--color-primary); font-weight: 700; font-size: 13px; margin-bottom: 4px;">
            <i data-lucide="mail" style="width: 16px; height: 16px;"></i>
            <span>Kolaborasi Tim PJBL</span>
        </div>
        <h1 style="font-size: 26px; font-weight: 800; letter-spacing: -0.5px;">
            Undangan Bergabung
        </h1>
        <p style="font-size: 13.5px; color: var(--color-text-secondary); margin-top: 2px;">
            Kelola tawaran kolaborasi proyek dari mahasiswa lain dan pantau undangan yang Anda kirimkan.
        </p>
    </div>

    <!-- Segmented TabBar -->
    <div
        style="display: flex; gap: 8px; padding: 4px; background-color: #FFFFFF; border-radius: 16px; border: 1px solid var(--color-border); margin-bottom: 22px; max-width: 480px; box-shadow: var(--shadow-subtle);"
    >
        <button
            type="button"
            wire:click="setInvitationSubTab('incoming')"
            style="flex: 1; display: flex; align-items: center; justify-content: center; gap: 8px; padding: 10px 16px; border-radius: 12px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.2s ease; background-color: {{ $invitationSubTab === 'incoming' ? 'var(--color-primary)' : 'transparent' }}; color: {{ $invitationSubTab === 'incoming' ? '#FFFFFF' : 'var(--color-text-secondary)' }};"
        >
            <i data-lucide="inbox" style="width: 15px; height: 15px;"></i>
            <span>Undangan Masuk</span>
            @if($pendingInvitationCount > 0)
                <span style="background-color: {{ $invitationSubTab === 'incoming' ? 'rgba(255,255,255,0.25)' : 'var(--color-primary)' }}; color: #FFFFFF; font-size: 11px; font-weight: 800; border-radius: 999px; padding: 1px 7px;">
                    {{ $pendingInvitationCount }}
                </span>
            @endif
        </button>

        <button
            type="button"
            wire:click="setInvitationSubTab('sent')"
            style="flex: 1; display: flex; align-items: center; justify-content: center; gap: 8px; padding: 10px 16px; border-radius: 12px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.2s ease; background-color: {{ $invitationSubTab === 'sent' ? 'var(--color-primary)' : 'transparent' }}; color: {{ $invitationSubTab === 'sent' ? '#FFFFFF' : 'var(--color-text-secondary)' }};"
        >
            <i data-lucide="send" style="width: 15px; height: 15px;"></i>
            <span>Undangan Terkirim</span>
            <span style="font-size: 11px; opacity: 0.8;">({{ $sentInvitations->count() }})</span>
        </button>
    </div>

    <!-- Content: 1. Incoming Invitations -->
    @if($invitationSubTab === 'incoming')
        <div>
            @if($incomingInvitations->isEmpty())
                <div class="tm-card" style="padding: 48px; text-align: center; background-color: #FFFFFF;">
                    <div style="width: 48px; height: 48px; border-radius: 50%; background: var(--color-primary-pale); color: var(--color-primary); display: flex; align-items: center; justify-content: center; margin: 0 auto 14px;">
                        <i data-lucide="mail" style="width: 24px; height: 24px;"></i>
                    </div>
                    <h3 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 6px;">
                        Belum Ada Undangan Masuk
                    </h3>
                    <p style="font-size: 13px; color: var(--color-text-secondary); max-width: 400px; margin: 0 auto;">
                        Saat ini belum ada ketua proyek yang mengundang Anda bergabung. Lengkapi profil dan sertifikat Anda untuk menarik inisiator tim!
                    </p>
                </div>
            @else
                <div style="display: flex; flex-direction: column; gap: 14px;">
                    @foreach($incomingInvitations as $inv)
                        <div class="tm-card tm-card-blue-stroke" style="padding: 20px; background-color: #FFFFFF;">
                            <div style="display: flex; align-items: flex-start; justify-content: space-between; flex-wrap: wrap; gap: 12px; margin-bottom: 12px;">
                                <div>
                                    <div style="display: flex; align-items: center; gap: 8px; margin-bottom: 4px;">
                                        <span class="badge badge-sky" style="font-size: 10.5px;">{{ $inv->project->category ?? 'PJBL' }}</span>
                                        <span class="badge badge-primary" style="font-size: 10.5px;">Tawaran Role: {{ $inv->role_offered }}</span>
                                    </div>
                                    <h4 style="font-size: 17px; font-weight: 800; color: var(--color-text-primary);">
                                        {{ $inv->project_title }}
                                    </h4>
                                    <div style="font-size: 12.5px; color: var(--color-text-secondary); margin-top: 2px;">
                                        Pengundang: <strong>{{ $inv->inviter_name }}</strong>
                                    </div>
                                </div>

                                <div>
                                    @if($inv->status === 'pending')
                                        <span class="badge badge-primary" style="font-size: 11px;">
                                            <i data-lucide="mail" style="width: 12px; height: 12px;"></i>
                                            <span>Menunggu Respon Anda</span>
                                        </span>
                                    @elseif($inv->status === 'accepted')
                                        <span class="badge badge-success" style="font-size: 11px;">
                                            <i data-lucide="check" style="width: 12px; height: 12px;"></i>
                                            <span>Undangan Diterima</span>
                                        </span>
                                    @else
                                        <span class="badge badge-danger" style="font-size: 11px;">
                                            Ditolak
                                        </span>
                                    @endif
                                </div>
                            </div>

                            @if($inv->message)
                                <div style="background-color: var(--color-surface-variant); padding: 14px; border-radius: 12px; border: 1px solid var(--color-border); margin-bottom: 16px;">
                                    <div style="font-size: 11.5px; color: var(--color-text-muted); font-weight: 700; margin-bottom: 4px;">
                                        PESAN PERSONAL DARI INISIATOR:
                                    </div>
                                    <p style="font-size: 13px; color: var(--color-text-primary); font-style: italic; line-height: 1.4;">
                                        "{{ $inv->message }}"
                                    </p>
                                </div>
                            @endif

                            <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 10px;">
                                <div style="display: flex; align-items: center; gap: 8px;">
                                    <button
                                        type="button"
                                        wire:click="openProjectDetail('{{ $inv->project_id }}')"
                                        class="btn btn-sm btn-outline"
                                        style="font-size: 12px;"
                                    >
                                        <i data-lucide="folder-search" style="width: 14px; height: 14px;"></i>
                                        <span>Buka Detail Proyek</span>
                                    </button>
                                    <button
                                        type="button"
                                        wire:click="openChatWith('{{ $inv->inviter_student_id }}')"
                                        class="btn btn-sm btn-outline"
                                        style="font-size: 12px;"
                                    >
                                        <i data-lucide="message-square" style="width: 14px; height: 14px;"></i>
                                        <span>Chat Pengundang</span>
                                    </button>
                                </div>

                                @if($inv->status === 'pending')
                                    <div style="display: flex; align-items: center; gap: 8px;">
                                        <button
                                            type="button"
                                            wire:click="openDeclineInvModal('{{ $inv->id }}')"
                                            class="btn btn-sm btn-danger"
                                            style="font-size: 12px;"
                                        >
                                            <i data-lucide="x" style="width: 14px; height: 14px;"></i>
                                            <span>Tolak</span>
                                        </button>
                                        <button
                                            type="button"
                                            wire:click="acceptInvitation('{{ $inv->id }}')"
                                            class="btn btn-sm btn-success"
                                            style="font-size: 12px;"
                                        >
                                            <i data-lucide="check" style="width: 14px; height: 14px;"></i>
                                            <span>Terima Undangan</span>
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
        <!-- Content: 2. Sent Invitations -->
        <div>
            @if($sentInvitations->isEmpty())
                <div class="tm-card" style="padding: 48px; text-align: center; background-color: #FFFFFF;">
                    <div style="width: 48px; height: 48px; border-radius: 50%; background: var(--color-primary-pale); color: var(--color-primary); display: flex; align-items: center; justify-content: center; margin: 0 auto 14px;">
                        <i data-lucide="send" style="width: 24px; height: 24px;"></i>
                    </div>
                    <h3 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 6px;">
                        Belum Ada Undangan Terkirim
                    </h3>
                    <p style="font-size: 13px; color: var(--color-text-secondary); max-width: 400px; margin: 0 auto 16px;">
                        Gunakan fitur Rekomendasi untuk menemukan kandidat terbaik dan kirimkan undangan kolaborasi langsung.
                    </p>
                    <button wire:click="setTab('recommendations')" class="btn btn-primary btn-sm">
                        <i data-lucide="sparkles" style="width: 15px; height: 15px;"></i>
                        <span>Cari Rekan Tim</span>
                    </button>
                </div>
            @else
                <div style="display: flex; flex-direction: column; gap: 14px;">
                    @foreach($sentInvitations as $inv)
                        <div class="tm-card tm-card-blue-stroke" style="padding: 20px; background-color: #FFFFFF;">
                            <div style="display: flex; align-items: flex-start; justify-content: space-between; flex-wrap: wrap; gap: 12px; margin-bottom: 12px;">
                                <div>
                                    <div style="font-size: 12px; color: var(--color-text-muted);">
                                        Mengundang Mahasiswa:
                                    </div>
                                    <h4 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary);">
                                        {{ $inv->invitedStudent->name ?? 'Mahasiswa' }}
                                    </h4>
                                    <div style="font-size: 12.5px; color: var(--color-text-secondary); margin-top: 2px;">
                                        Untuk Proyek: <strong>{{ $inv->project_title }}</strong> (Posisi: {{ $inv->role_offered }})
                                    </div>
                                </div>

                                <div>
                                    @if($inv->status === 'pending')
                                        <span class="badge badge-warning" style="font-size: 11px;">
                                            <i data-lucide="clock" style="width: 12px; height: 12px;"></i>
                                            <span>Menunggu Konfirmasi</span>
                                        </span>
                                    @elseif($inv->status === 'accepted')
                                        <span class="badge badge-success" style="font-size: 11px;">
                                            <i data-lucide="check" style="width: 12px; height: 12px;"></i>
                                            <span>Undangan Diterima</span>
                                        </span>
                                    @else
                                        <span class="badge badge-danger" style="font-size: 11px;">
                                            Ditolak Kandidat
                                        </span>
                                    @endif
                                </div>
                            </div>

                            @if($inv->decline_reason)
                                <div style="background-color: #FEF2F2; padding: 10px 14px; border-radius: 8px; border: 1px solid #FECACA; font-size: 12px; color: #991B1B; margin-bottom: 12px;">
                                    <strong>Alasan Penolakan:</strong> {{ $inv->decline_reason }}
                                </div>
                            @endif

                            <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 8px;">
                                <div style="display: flex; align-items: center; gap: 8px;">
                                    <button
                                        type="button"
                                        wire:click="openCandidateDetail('{{ $inv->invited_student_id }}')"
                                        class="btn btn-sm btn-outline"
                                        style="font-size: 12px;"
                                    >
                                        <i data-lucide="user" style="width: 14px; height: 14px;"></i>
                                        <span>Lihat Profil Kandidat</span>
                                    </button>
                                    <button
                                        type="button"
                                        wire:click="openChatWith('{{ $inv->invited_student_id }}')"
                                        class="btn btn-sm btn-outline"
                                        style="font-size: 12px;"
                                    >
                                        <i data-lucide="message-square" style="width: 14px; height: 14px;"></i>
                                        <span>Chat Kandidat</span>
                                    </button>
                                </div>

                                @if($inv->status === 'pending')
                                    <button
                                        type="button"
                                        wire:click="cancelInvitation('{{ $inv->id }}')"
                                        onclick="confirm('Tarik kembali tawaran undangan ini?') || event.stopImmediatePropagation()"
                                        class="btn btn-sm btn-outline"
                                        style="color: var(--color-error); border-color: #FECACA; font-size: 12px;"
                                    >
                                        <i data-lucide="x" style="width: 14px; height: 14px;"></i>
                                        <span>Batalkan Undangan</span>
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
