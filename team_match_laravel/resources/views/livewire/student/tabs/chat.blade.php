<style>
    .chat-container-layout {
        display: grid;
        grid-template-columns: 320px 1fr;
        min-height: 580px;
        height: calc(100vh - 210px);
        max-height: calc(100vh - 210px);
    }
    @media (max-width: 768px) {
        .chat-container-layout {
            display: flex;
            flex-direction: column;
            height: calc(100vh - 160px);
            max-height: calc(100vh - 160px);
        }
        .chat-sidebar-col {
            display: {{ $activeChatPartner ? 'none' : 'flex' }} !important;
            width: 100% !important;
            border-right: none !important;
        }
        .chat-main-col {
            display: {{ $activeChatPartner ? 'flex' : 'none' }} !important;
            width: 100% !important;
        }
    }
</style>

<div style="padding: 24px 0 60px;">
    <!-- Header -->
    <div style="margin-bottom: 20px;">
        <div style="display: flex; align-items: center; gap: 8px; color: var(--color-primary); font-weight: 700; font-size: 13px; margin-bottom: 4px;">
            <i data-lucide="message-square" style="width: 16px; height: 16px;"></i>
            <span>Pesan Instan Kolaboratif</span>
        </div>
        <h1 style="font-size: 26px; font-weight: 800; letter-spacing: -0.5px;">
            Pesan Chat Mahasiswa
        </h1>
        <p style="font-size: 13.5px; color: var(--color-text-secondary); margin-top: 2px;">
            Diskusikan pembagian role, kesiapan jadwal, dan teknis proyek PJBL langsung dengan calon rekan tim.
        </p>
    </div>

    <!-- Chat Container (2 Columns) -->
    <div class="tm-card tm-card-blue-stroke chat-container-layout" wire:poll.3s style="background-color: #FFFFFF; overflow: hidden;">
        <!-- Column 1: Conversations List -->
        <div class="chat-sidebar-col" style="border-right: 1px solid var(--color-border); display: flex; flex-direction: column; background-color: #FAFAFA; height: 100%; min-height: 0; max-height: 100%; overflow: hidden;">
            <!-- Search & Filters -->
            <div style="padding: 14px 16px; border-bottom: 1px solid var(--color-border); background-color: #FFFFFF; flex-shrink: 0;">
                <div style="position: relative; margin-bottom: 10px;">
                    <i data-lucide="search" style="position: absolute; left: 10px; top: 50%; transform: translateY(-50%); width: 14px; height: 14px; color: var(--color-text-muted);"></i>
                    <input
                        type="text"
                        wire:model.live.debounce.250ms="chatSearchQuery"
                        placeholder="Cari mahasiswa / prodi..."
                        class="input-field"
                        style="height: 36px; padding-left: 32px; font-size: 12px; border-radius: 10px;"
                    />
                </div>

                <div style="display: flex; gap: 6px;">
                    <button
                        type="button"
                        wire:click="$set('chatFilter', 'all')"
                        style="flex: 1; padding: 5px 8px; border-radius: 8px; border: 1px solid {{ $chatFilter === 'all' ? 'var(--color-primary)' : 'var(--color-border)' }}; font-size: 11px; font-weight: 700; cursor: pointer; background: {{ $chatFilter === 'all' ? 'var(--color-primary-pale)' : '#FFF' }}; color: {{ $chatFilter === 'all' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                    >
                        Semua
                    </button>
                    <button
                        type="button"
                        wire:click="$set('chatFilter', 'unread')"
                        style="flex: 1; padding: 5px 8px; border-radius: 8px; border: 1px solid {{ $chatFilter === 'unread' ? 'var(--color-primary)' : 'var(--color-border)' }}; font-size: 11px; font-weight: 700; cursor: pointer; background: {{ $chatFilter === 'unread' ? 'var(--color-primary-pale)' : '#FFF' }}; color: {{ $chatFilter === 'unread' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                    >
                        Belum Baca
                    </button>
                    <button
                        type="button"
                        wire:click="$set('chatFilter', 'pinned')"
                        style="flex: 1; padding: 5px 8px; border-radius: 8px; border: 1px solid {{ $chatFilter === 'pinned' ? 'var(--color-primary)' : 'var(--color-border)' }}; font-size: 11px; font-weight: 700; cursor: pointer; background: {{ $chatFilter === 'pinned' ? 'var(--color-primary-pale)' : '#FFF' }}; color: {{ $chatFilter === 'pinned' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                    >
                        Disematkan
                    </button>
                </div>
            </div>

            <!-- Partners List Stream -->
            <div style="flex: 1 1 0%; min-height: 0; overflow-y: auto; overflow-x: hidden;">
                @forelse($chatPartners as $item)
                    @php
                        $p = $item['student'];
                        $isActive = $activeChatPartnerId === (string) $p->id;
                    @endphp
                    <div
                        wire:click="selectChatPartner('{{ $p->id }}')"
                        style="display: flex; align-items: center; justify-content: space-between; padding: 12px 14px; border-bottom: 1px solid var(--color-border-subtle); cursor: pointer; transition: background 0.15s ease; background-color: {{ $isActive ? '#EFF6FF' : '#FFFFFF' }}; border-left: {{ $isActive ? '3px solid var(--color-primary)' : '3px solid transparent' }};"
                    >
                        <div style="display: flex; align-items: center; gap: 10px; overflow: hidden; flex: 1; min-width: 0;">
                            <div style="position: relative; flex-shrink: 0;">
                                <img
                                    src="{{ $p->avatar ?? 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150' }}"
                                    alt="{{ $p->name }}"
                                    style="width: 40px; height: 40px; border-radius: 50%; object-fit: cover;"
                                />
                                @if($p->availability === 'Tersedia')
                                    <span style="position: absolute; bottom: 0; right: 0; width: 10px; height: 10px; border-radius: 50%; background-color: var(--color-success); border: 2px solid #FFF;"></span>
                                @endif
                            </div>

                            <div style="min-width: 0; flex: 1;">
                                <div style="display: flex; align-items: center; justify-content: space-between; gap: 6px;">
                                    <div style="font-size: 13px; font-weight: 700; color: var(--color-text-primary); white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">
                                        {{ $p->name }}
                                    </div>
                                    @if($item['isPinned'])
                                        <i data-lucide="pin" style="width: 12px; height: 12px; color: var(--color-primary); flex-shrink: 0;"></i>
                                    @endif
                                </div>
                                <div style="display: flex; align-items: center; justify-content: space-between; gap: 4px; margin-top: 2px;">
                                    <div style="font-size: 11px; color: var(--color-text-muted); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; flex: 1;">
                                        @if($item['lastMessage'])
                                            @php
                                                $lastSenderId = (int) ($item['lastMessage']->pengirim_id ?? $item['lastMessage']->sender_id);
                                                $isLastMe = ($lastSenderId === (int) (auth()->id() ?? $currentStudentId));
                                            @endphp
                                            {{ $isLastMe ? 'Anda: ' : '' }}{{ $item['lastMessage']->pesan ?? $item['lastMessage']->body }}
                                        @else
                                            {{ $p->prodi }}
                                        @endif
                                    </div>
                                    @if($item['lastMessage'] && $item['lastMessage']->waktu)
                                        <span style="font-size: 10px; color: var(--color-text-muted); flex-shrink: 0;">
                                            {{ \Carbon\Carbon::parse($item['lastMessage']->waktu, 'Asia/Jakarta')->isToday()
                                                ? \Carbon\Carbon::parse($item['lastMessage']->waktu, 'Asia/Jakarta')->format('H:i')
                                                : \Carbon\Carbon::parse($item['lastMessage']->waktu, 'Asia/Jakarta')->format('d/m') }}
                                        </span>
                                    @endif
                                </div>
                            </div>
                        </div>

                        <div style="display: flex; flex-direction: column; align-items: flex-end; gap: 4px; margin-left: 8px; flex-shrink: 0;">
                            @if($item['unreadCount'] > 0)
                                <span style="background-color: var(--color-primary); color: #FFF; font-size: 10px; font-weight: 800; border-radius: 999px; padding: 1px 6px;">
                                    {{ $item['unreadCount'] }}
                                </span>
                            @endif

                            <div style="display: flex; align-items: center; gap: 2px;" onclick="event.stopPropagation();">
                                <button
                                    type="button"
                                    wire:click="togglePinChat('{{ $p->id }}')"
                                    title="{{ $item['isPinned'] ? 'Lepas Sematan' : 'Sematkan Obrolan' }}"
                                    class="btn-icon"
                                    style="width: 22px; height: 22px; border: none; color: {{ $item['isPinned'] ? 'var(--color-primary)' : 'var(--color-text-muted)' }}; cursor: pointer;"
                                >
                                    <i data-lucide="pin" style="width: 12px; height: 12px;"></i>
                                </button>
                                <button
                                    type="button"
                                    wire:click="deleteChatHistory('{{ $p->id }}')"
                                    onclick="confirm('Hapus seluruh riwayat percakapan dengan mahasiswa ini?') || event.stopImmediatePropagation()"
                                    title="Hapus Percakapan"
                                    class="btn-icon"
                                    style="width: 22px; height: 22px; border: none; color: var(--color-text-muted); cursor: pointer;"
                                >
                                    <i data-lucide="trash-2" style="width: 12px; height: 12px;"></i>
                                </button>
                            </div>
                        </div>
                    </div>
                @empty
                    <div style="padding: 40px 20px; text-align: center; color: var(--color-text-muted);">
                        <div style="width: 48px; height: 48px; border-radius: 50%; background: #EFF6FF; color: var(--color-primary); display: flex; align-items: center; justify-content: center; margin: 0 auto 12px;">
                            <i data-lucide="message-square" style="width: 24px; height: 24px;"></i>
                        </div>
                        @if($chatSearchQuery !== '')
                            <h4 style="font-size: 13.5px; font-weight: 700; color: var(--color-text-primary); margin-bottom: 4px;">
                                Percakapan Tidak Ditemukan
                            </h4>
                            <p style="font-size: 12px; margin: 0 auto; max-width: 240px; line-height: 1.45;">
                                Tidak ada percakapan yang cocok dengan kata kunci "{{ $chatSearchQuery }}".
                            </p>
                        @elseif($chatFilter === 'unread')
                            <h4 style="font-size: 13.5px; font-weight: 700; color: var(--color-text-primary); margin-bottom: 4px;">
                                Tidak Ada Pesan Belum Dibaca
                            </h4>
                            <p style="font-size: 12px; margin: 0 auto; max-width: 240px; line-height: 1.45;">
                                Semua pesan dari rekan mahasiswa sudah Anda baca.
                            </p>
                        @elseif($chatFilter === 'pinned')
                            <h4 style="font-size: 13.5px; font-weight: 700; color: var(--color-text-primary); margin-bottom: 4px;">
                                Belum Ada Obrolan Disematkan
                            </h4>
                            <p style="font-size: 12px; margin: 0 auto; max-width: 240px; line-height: 1.45;">
                                Sematkan obrolan penting agar selalu berada di posisi paling atas.
                            </p>
                        @else
                            <h4 style="font-size: 13.5px; font-weight: 700; color: var(--color-text-primary); margin-bottom: 4px;">
                                Belum Ada Percakapan
                            </h4>
                            <p style="font-size: 12px; margin: 0 auto; max-width: 240px; line-height: 1.45;">
                                Belum ada riwayat obrolan dengan mahasiswa lain. Mulai obrolan melalui menu Rekomendasi atau Jelajah Proyek.
                            </p>
                        @endif
                    </div>
                @endforelse
            </div>
        </div>

        <!-- Column 2: Active Chat Room -->
        <div class="chat-main-col" style="display: flex; flex-direction: column; height: 100%; min-height: 0; max-height: 100%; overflow: hidden; background-color: #FFFFFF;">
            @if($activeChatPartner)
                <!-- Chat Room Top Header -->
                <div style="padding: 12px 20px; border-bottom: 1px solid var(--color-border); display: flex; align-items: center; justify-content: space-between; background: linear-gradient(135deg, #EFF6FF 0%, #DBEAFE 100%); flex-shrink: 0;">
                    <div style="display: flex; align-items: center; gap: 12px;">
                        <button
                            type="button"
                            wire:click="closeChat"
                            class="btn btn-sm btn-outline"
                            style="font-size: 12px; background: #FFFFFF; display: flex; align-items: center; gap: 5px; padding: 6px 12px; border-radius: 8px; border: 1px solid var(--color-border); cursor: pointer;"
                            title="Kembali ke Daftar Percakapan"
                        >
                            <i data-lucide="arrow-left" style="width: 14px; height: 14px;"></i>
                            <span>Kembali</span>
                        </button>
                        <img
                            src="{{ $activeChatPartner->avatar ?? 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150' }}"
                            alt="{{ $activeChatPartner->name }}"
                            style="width: 42px; height: 42px; border-radius: 50%; object-fit: cover; border: 2px solid #FFFFFF;"
                        />
                        <div>
                            <div style="display: flex; align-items: center; gap: 8px;">
                                <h3 style="font-size: 15px; font-weight: 800; color: var(--color-text-primary);">
                                    {{ $activeChatPartner->name }}
                                </h3>
                                <span class="badge badge-success" style="font-size: 10px;">
                                    {{ $activeChatPartner->availability }}
                                </span>
                            </div>
                            <div style="font-size: 11.5px; color: var(--color-text-secondary); margin-top: 1px;">
                                {{ $activeChatPartner->prodi }} • NIM: {{ $activeChatPartner->nim }} • IPK: {{ number_format($activeChatPartner->gpa, 2) }}
                            </div>
                        </div>
                    </div>

                    <div style="display: flex; align-items: center; gap: 8px;">
                        <button
                            type="button"
                            wire:click="openCandidateDetail('{{ $activeChatPartner->id }}')"
                            class="btn btn-sm btn-outline"
                            style="font-size: 12px; background: #FFFFFF;"
                        >
                            <i data-lucide="user" style="width: 14px; height: 14px;"></i>
                            <span>Lihat Profil Lengkap</span>
                        </button>
                    </div>
                </div>

                <!-- Messages Stream -->
                <div
                    id="chatMessagesContainer"
                    x-data="{
                        scrollToBottom() {
                            $nextTick(() => {
                                this.$el.scrollTop = this.$el.scrollHeight;
                            });
                        }
                    }"
                    x-init="scrollToBottom()"
                    @message-sent.window="scrollToBottom()"
                    x-effect="scrollToBottom()"
                    style="flex: 1 1 0%; min-height: 0; padding: 20px; overflow-y: auto; overflow-x: hidden; display: flex; flex-direction: column; gap: 12px; background-color: #F8FAFC;"
                >
                    @if(empty($currentChatMessages) || count($currentChatMessages) === 0)
                        <div style="text-align: center; margin: auto; padding: 30px; color: var(--color-text-muted);">
                            <div style="width: 44px; height: 44px; border-radius: 50%; background: #EFF6FF; color: var(--color-primary); display: flex; align-items: center; justify-content: center; margin: 0 auto 10px;">
                                <i data-lucide="message-square" style="width: 20px; height: 20px;"></i>
                            </div>
                            <h4 style="font-size: 14px; font-weight: 700; color: var(--color-text-primary); margin-bottom: 4px;">
                                Belum Ada Pesan
                            </h4>
                            <p style="font-size: 12px; max-width: 320px; margin: 0 auto; line-height: 1.45;">
                                Mulai percakapan dengan menyapa {{ $activeChatPartner->name }} atau gunakan salah satu template pesan instan di bawah.
                            </p>
                        </div>
                    @else
                        @php
                            $loggedInUserId = (int) (auth()->id() ?? $currentStudentId);
                        @endphp
                        @foreach($currentChatMessages as $msg)
                            @php
                                $senderId = (int) ($msg->pengirim_id ?? $msg->sender_id);
                                $isMe = ($senderId === $loggedInUserId);
                            @endphp
                            <div
                                x-data="{ openMenu: false }"
                                style="display: flex; align-items: center; gap: 6px; justify-content: {{ $isMe ? 'flex-end' : 'flex-start' }}; position: relative;"
                            >
                                @if($isMe)
                                    <!-- Menu Tiga Titik Opsi Hapus Pesan untuk Bubble Pengirim -->
                                    <div style="position: relative;" @click.away="openMenu = false">
                                        <button
                                            type="button"
                                            @click="openMenu = !openMenu"
                                            title="Opsi Pesan"
                                            style="background: transparent; border: none; cursor: pointer; color: var(--color-text-muted); padding: 4px; border-radius: 6px; display: flex; align-items: center; justify-content: center; opacity: 0.6; transition: opacity 0.15s, background-color 0.15s;"
                                            onmouseover="this.style.opacity='1'; this.style.backgroundColor='#F1F5F9';"
                                            onmouseout="this.style.opacity='0.6'; this.style.backgroundColor='transparent';"
                                        >
                                            <i data-lucide="more-vertical" style="width: 14px; height: 14px;"></i>
                                        </button>
                                        <div
                                            x-show="openMenu"
                                            x-cloak
                                            style="position: absolute; right: 0; bottom: 100%; margin-bottom: 4px; background: #FFFFFF; border: 1px solid var(--color-border); border-radius: 8px; box-shadow: 0 4px 12px rgba(0,0,0,0.1); z-index: 10; min-width: 120px; padding: 4px 0;"
                                        >
                                            <button
                                                type="button"
                                                @click="openMenu = false; if (confirm('Apakah Anda yakin ingin menghapus pesan ini?')) { $wire.deleteMessage({{ $msg->id }}) }"
                                                style="width: 100%; display: flex; align-items: center; gap: 8px; padding: 6px 12px; font-size: 12px; font-weight: 600; color: #DC2626; background: transparent; border: none; cursor: pointer; text-align: left;"
                                                onmouseover="this.style.backgroundColor='#FEE2E2';"
                                                onmouseout="this.style.backgroundColor='transparent';"
                                            >
                                                <i data-lucide="trash-2" style="width: 13px; height: 13px;"></i>
                                                <span>Hapus</span>
                                            </button>
                                        </div>
                                    </div>
                                @endif

                                <div
                                    style="max-width: 70%; padding: 10px 14px; border-radius: 16px; font-size: 13px; line-height: 1.45; box-shadow: 0 1px 2px rgba(0,0,0,0.05); {{ $isMe ? 'background: linear-gradient(135deg, #2563EB 0%, #1D4ED8 100%); color: #FFFFFF; border-bottom-right-radius: 4px;' : 'background-color: #FFFFFF; color: var(--color-text-primary); border: 1px solid var(--color-border); border-bottom-left-radius: 4px;' }}"
                                >
                                    <div>{{ $msg->pesan ?? $msg->body }}</div>
                                    <div style="display: flex; align-items: center; justify-content: flex-end; gap: 4px; font-size: 10px; margin-top: 4px; opacity: 0.75;">
                                        <span>{{ \Carbon\Carbon::parse($msg->waktu ?? $msg->created_at, 'Asia/Jakarta')->format('H:i') }}</span>
                                        @if($isMe)
                                            <i data-lucide="{{ !empty($msg->dibaca) ? 'check-check' : 'check' }}" style="width: 12px; height: 12px;"></i>
                                        @endif
                                    </div>
                                </div>
                            </div>
                        @endforeach
                    @endif
                </div>

                <!-- Quick Reply Chips -->
                <div style="padding: 8px 16px; background-color: #FFFFFF; border-top: 1px solid var(--color-border); display: flex; align-items: center; gap: 8px; overflow-x: auto; flex-shrink: 0;">
                    <span style="font-size: 11px; font-weight: 700; color: var(--color-text-muted); flex-shrink: 0;">Template:</span>
                    <button
                        type="button"
                        wire:click="sendQuickReply('Halo! Tertarik kolaborasi di proyek ini?')"
                        class="btn btn-sm btn-outline"
                        style="font-size: 11px; border-radius: 999px; padding: 4px 10px; flex-shrink: 0;"
                    >
                        "Halo! Tertarik kolaborasi di proyek ini?"
                    </button>
                    <button
                        type="button"
                        wire:click="sendQuickReply('Bisa diskusi singkat mengenai role & jadwal?')"
                        class="btn btn-sm btn-outline"
                        style="font-size: 11px; border-radius: 999px; padding: 4px 10px; flex-shrink: 0;"
                    >
                        "Bisa diskusi singkat mengenai role & jadwal?"
                    </button>
                    <button
                        type="button"
                        wire:click="sendQuickReply('Portofolio kamu sangat pas dengan kriteria tim kami.')"
                        class="btn btn-sm btn-outline"
                        style="font-size: 11px; border-radius: 999px; padding: 4px 10px; flex-shrink: 0;"
                    >
                        "Portofolio kamu sangat pas dengan kriteria kami"
                    </button>
                </div>

                <!-- Message Input Form -->
                <div style="padding: 14px 18px; border-top: 1px solid var(--color-border); background-color: #FFFFFF; flex-shrink: 0;">
                    <form wire:submit.prevent="sendMessage" style="display: flex; align-items: center; gap: 10px;">
                        <input
                            type="text"
                            wire:model="messageText"
                            placeholder="Tulis pesan untuk {{ $activeChatPartner->name }}..."
                            class="input-field"
                            style="height: 42px; border-radius: 12px; font-size: 13px;"
                            autocomplete="off"
                        />
                        <button
                            type="submit"
                            class="btn btn-primary"
                            style="height: 42px; padding: 0 18px; border-radius: 12px; font-size: 13px; font-weight: 700; display: flex; align-items: center; gap: 6px; flex-shrink: 0; cursor: pointer;"
                        >
                            <i data-lucide="send" style="width: 15px; height: 15px;"></i>
                            <span>Kirim</span>
                        </button>
                    </form>
                </div>
            @else
                <div style="margin: auto; text-align: center; color: var(--color-text-muted); padding: 40px 20px;">
                    <div style="width: 56px; height: 56px; border-radius: 50%; background: #EFF6FF; color: var(--color-primary); display: flex; align-items: center; justify-content: center; margin: 0 auto 16px;">
                        <i data-lucide="message-square" style="width: 28px; height: 28px;"></i>
                    </div>
                    <h3 style="font-size: 16px; font-weight: 700; color: var(--color-text-primary); margin-bottom: 6px;">
                        Pilih Percakapan
                    </h3>
                    <p style="font-size: 13px; max-width: 340px; margin: 0 auto; line-height: 1.5;">
                        Pilih salah satu obrolan dari daftar di sebelah kiri untuk melihat riwayat pesan dan mengirim pesan baru.
                    </p>
                </div>
            @endif
        </div>
    </div>
</div>
