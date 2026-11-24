<aside class="app-sidebar">
    <!-- Top Fixed: Brand & Quick Action -->
    <div style="flex-shrink: 0;">
        <!-- Brand Header -->
        <div style="padding: 18px 20px 14px; display: flex; align-items: center; justify-content: space-between; border-bottom: 1px solid var(--color-border-subtle);">
            <div wire:click="setTab('home')" style="display: flex; align-items: center; gap: 12px; cursor: pointer; user-select: none;">
                <div style="width: 40px; height: 40px; border-radius: 12px; background: #FFFFFF; border: 1.5px solid #BFDBFE; display: flex; align-items: center; justify-content: center; box-shadow: 0 4px 12px rgba(37, 99, 235, 0.15); flex-shrink: 0; overflow: hidden; padding: 3px;">
                    <img src="{{ asset('logon.png') }}" alt="TeamMatch" style="width: 100%; height: 100%; object-fit: contain;">
                </div>
                <div>
                    <div style="display: flex; align-items: center; gap: 6px;">
                        <span style="font-size: 17px; font-weight: 800; color: var(--color-text-primary); letter-spacing: -0.4px; line-height: 1.2;">
                            TeamMatch
                        </span>
                        <span class="badge badge-primary" style="font-size: 9.5px; padding: 2px 6px; font-weight: 700;">
                            PJBL
                        </span>
                    </div>
                    <div style="font-size: 11px; font-weight: 600; color: var(--color-text-secondary); margin-top: 1px;">
                        Portal Mahasiswa
                    </div>
                </div>
            </div>
        </div>

        <!-- Quick CTA: Buat Proyek Baru -->
        <div style="padding: 14px 16px 6px;">
            <button
                type="button"
                wire:click="openProjectForm"
                class="btn btn-primary"
                style="width: 100%; display: flex; align-items: center; justify-content: center; gap: 8px; box-shadow: 0 4px 14px rgba(37, 99, 235, 0.28); font-size: 13px; font-weight: 700; padding: 10px 14px; border-radius: 12px;"
            >
                <i data-lucide="plus-circle" style="width: 17px; height: 17px;"></i>
                <span>Buat Proyek Baru</span>
            </button>
        </div>
    </div>

    <!-- Middle Scrollable: Grouped Navigation -->
    <div class="sidebar-nav-scroll">
        <nav style="padding: 10px 12px 20px; display: flex; flex-direction: column; gap: 16px;">
            <!-- Grup 1: Menu Utama -->
            <div>
                <div style="font-size: 10.5px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.06em; color: var(--color-text-muted); padding: 2px 10px 6px;">
                    Menu Utama
                </div>
                <div style="display: flex; flex-direction: column; gap: 3px;">
                    <button
                        wire:click="setTab('home')"
                        style="width: 100%; display: flex; align-items: center; justify-content: space-between; padding: 9px 12px; border-radius: 10px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.15s ease; background-color: {{ $activeTab === 'home' ? 'var(--color-primary-pale)' : 'transparent' }}; color: {{ $activeTab === 'home' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                    >
                        <div style="display: flex; align-items: center; gap: 10px;">
                            <i data-lucide="home" style="width: 17px; height: 17px; color: {{ $activeTab === 'home' ? 'var(--color-primary)' : 'inherit' }};"></i>
                            <span>Beranda</span>
                        </div>
                    </button>

                    <button
                        wire:click="setTab('discovery')"
                        style="width: 100%; display: flex; align-items: center; justify-content: space-between; padding: 9px 12px; border-radius: 10px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.15s ease; background-color: {{ $activeTab === 'discovery' ? 'var(--color-primary-pale)' : 'transparent' }}; color: {{ $activeTab === 'discovery' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                    >
                        <div style="display: flex; align-items: center; gap: 10px;">
                            <i data-lucide="compass" style="width: 17px; height: 17px; color: {{ $activeTab === 'discovery' ? 'var(--color-primary)' : 'inherit' }};"></i>
                            <span>Jelajah Proyek</span>
                        </div>
                    </button>

                    <button
                        wire:click="setTab('competitions')"
                        style="width: 100%; display: flex; align-items: center; justify-content: space-between; padding: 9px 12px; border-radius: 10px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.15s ease; background-color: {{ $activeTab === 'competitions' ? 'var(--color-primary-pale)' : 'transparent' }}; color: {{ $activeTab === 'competitions' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                    >
                        <div style="display: flex; align-items: center; gap: 10px;">
                            <i data-lucide="trophy" style="width: 17px; height: 17px; color: {{ $activeTab === 'competitions' ? 'var(--color-primary)' : 'inherit' }};"></i>
                            <span>Pusat Info Lomba</span>
                        </div>
                        @if($urgentCompCount > 0)
                            <span style="background-color: var(--color-error); color: #FFFFFF; font-size: 10.5px; font-weight: 800; border-radius: 999px; padding: 1px 7px;">
                                {{ $urgentCompCount }}
                            </span>
                        @endif
                    </button>
                </div>
            </div>

            <!-- Grup 2: Kolaborasi Tim -->
            <div>
                <div style="font-size: 10.5px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.06em; color: var(--color-text-muted); padding: 2px 10px 6px;">
                    Kolaborasi Tim
                </div>
                <div style="display: flex; flex-direction: column; gap: 3px;">
                    <button
                        wire:click="setTab('my-projects')"
                        style="width: 100%; display: flex; align-items: center; justify-content: space-between; padding: 9px 12px; border-radius: 10px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.15s ease; background-color: {{ $activeTab === 'my-projects' ? 'var(--color-primary-pale)' : 'transparent' }}; color: {{ $activeTab === 'my-projects' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                    >
                        <div style="display: flex; align-items: center; gap: 10px;">
                            <i data-lucide="folder-kanban" style="width: 17px; height: 17px; color: {{ $activeTab === 'my-projects' ? 'var(--color-primary)' : 'inherit' }};"></i>
                            <span>Proyek Saya</span>
                        </div>
                    </button>

                    <button
                        wire:click="setTab('join-requests')"
                        style="width: 100%; display: flex; align-items: center; justify-content: space-between; padding: 9px 12px; border-radius: 10px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.15s ease; background-color: {{ $activeTab === 'join-requests' ? 'var(--color-primary-pale)' : 'transparent' }}; color: {{ $activeTab === 'join-requests' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                    >
                        <div style="display: flex; align-items: center; gap: 10px;">
                            <i data-lucide="users" style="width: 17px; height: 17px; color: {{ $activeTab === 'join-requests' ? 'var(--color-primary)' : 'inherit' }};"></i>
                            <span>Permintaan Bergabung</span>
                        </div>
                        @if($incomingJoinRequestCount > 0)
                            <span style="background-color: var(--color-warning); color: #78350F; font-size: 10.5px; font-weight: 800; border-radius: 999px; padding: 1px 7px;">
                                {{ $incomingJoinRequestCount }}
                            </span>
                        @endif
                    </button>

                    <button
                        wire:click="setTab('invitations')"
                        style="width: 100%; display: flex; align-items: center; justify-content: space-between; padding: 9px 12px; border-radius: 10px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.15s ease; background-color: {{ $activeTab === 'invitations' ? 'var(--color-primary-pale)' : 'transparent' }}; color: {{ $activeTab === 'invitations' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                    >
                        <div style="display: flex; align-items: center; gap: 10px;">
                            <i data-lucide="mail" style="width: 17px; height: 17px; color: {{ $activeTab === 'invitations' ? 'var(--color-primary)' : 'inherit' }};"></i>
                            <span>Undangan Bergabung</span>
                        </div>
                        @if($pendingInvitationCount > 0)
                            <span style="background-color: var(--color-primary); color: #FFFFFF; font-size: 10.5px; font-weight: 800; border-radius: 999px; padding: 1px 7px;">
                                {{ $pendingInvitationCount }}
                            </span>
                        @endif
                    </button>

                    <button
                        wire:click="setTab('recommendations')"
                        style="width: 100%; display: flex; align-items: center; justify-content: space-between; padding: 9px 12px; border-radius: 10px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.15s ease; background-color: {{ $activeTab === 'recommendations' ? 'var(--color-primary-pale)' : 'transparent' }}; color: {{ $activeTab === 'recommendations' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                    >
                        <div style="display: flex; align-items: center; gap: 10px;">
                            <i data-lucide="sparkles" style="width: 17px; height: 17px; color: {{ $activeTab === 'recommendations' ? 'var(--color-primary)' : 'inherit' }};"></i>
                            <span>Rekomendasi Tim (SAW)</span>
                        </div>
                    </button>
                </div>
            </div>

            <!-- Grup 3: Komunikasi & Akun -->
            <div>
                <div style="font-size: 10.5px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.06em; color: var(--color-text-muted); padding: 2px 10px 6px;">
                    Komunikasi & Akun
                </div>
                <div style="display: flex; flex-direction: column; gap: 3px;">
                    <button
                        wire:click="setTab('chat')"
                        style="width: 100%; display: flex; align-items: center; justify-content: space-between; padding: 9px 12px; border-radius: 10px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.15s ease; background-color: {{ $activeTab === 'chat' ? 'var(--color-primary-pale)' : 'transparent' }}; color: {{ $activeTab === 'chat' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                    >
                        <div style="display: flex; align-items: center; gap: 10px;">
                            <i data-lucide="message-square" style="width: 17px; height: 17px; color: {{ $activeTab === 'chat' ? 'var(--color-primary)' : 'inherit' }};"></i>
                            <span>Pesan Chat</span>
                        </div>
                        @if($unreadMessageCount > 0)
                            <span style="background-color: var(--color-primary); color: #FFFFFF; font-size: 10.5px; font-weight: 800; border-radius: 999px; padding: 1px 7px;">
                                {{ $unreadMessageCount }}
                            </span>
                        @endif
                    </button>

                    <button
                        wire:click="setTab('profile')"
                        style="width: 100%; display: flex; align-items: center; justify-content: space-between; padding: 9px 12px; border-radius: 10px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.15s ease; background-color: {{ $activeTab === 'profile' ? 'var(--color-primary-pale)' : 'transparent' }}; color: {{ $activeTab === 'profile' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                    >
                        <div style="display: flex; align-items: center; gap: 10px;">
                            <i data-lucide="user" style="width: 17px; height: 17px; color: {{ $activeTab === 'profile' ? 'var(--color-primary)' : 'inherit' }};"></i>
                            <span>Profil Mahasiswa</span>
                        </div>
                    </button>

                    <button
                        wire:click="setTab('settings')"
                        style="width: 100%; display: flex; align-items: center; justify-content: space-between; padding: 9px 12px; border-radius: 10px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.15s ease; background-color: {{ $activeTab === 'settings' ? 'var(--color-primary-pale)' : 'transparent' }}; color: {{ $activeTab === 'settings' ? 'var(--color-primary)' : 'var(--color-text-secondary)' }};"
                    >
                        <div style="display: flex; align-items: center; gap: 10px;">
                            <i data-lucide="settings" style="width: 17px; height: 17px; color: {{ $activeTab === 'settings' ? 'var(--color-primary)' : 'inherit' }};"></i>
                            <span>Pengaturan & Demo</span>
                        </div>
                    </button>
                </div>
            </div>
        </nav>
    </div>

    <!-- Bottom User Profile Card -->
    <div style="flex-shrink: 0; border-top: 1px solid var(--color-border); padding: 12px 14px; background-color: #FFFFFF;">
        <div
            wire:click="setTab('settings')"
            style="display: flex; align-items: center; gap: 10px; padding: 8px 10px; border-radius: 12px; background-color: var(--color-surface-variant); border: 1px solid var(--color-border); cursor: pointer;"
            title="Pengaturan akun"
        >
            <img src="{{ $currentStudent->avatar }}" alt="{{ $currentStudent->name }}" style="width: 36px; height: 36px; border-radius: 50%; object-fit: cover; border: 1.5px solid var(--color-primary); flex-shrink: 0;" />
            <div style="min-width: 0; flex: 1;">
                <div style="font-size: 12.5px; font-weight: 800; color: var(--color-text-primary); white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">
                    {{ $currentStudent->name }}
                </div>
                <div style="font-size: 11px; color: var(--color-text-muted); white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">
                    {{ $currentStudent->prodi }} (IPK {{ number_format($currentStudent->gpa, 2) }})
                </div>
            </div>
        </div>
        <form method="POST" action="{{ route('logout') }}" style="margin-top: 8px;">
            @csrf
            <button type="submit" class="btn btn-sm btn-outline" style="width: 100%; display: flex; align-items: center; justify-content: center; gap: 7px;">
                <i data-lucide="log-out" style="width: 14px; height: 14px;"></i>
                <span>Keluar</span>
            </button>
        </form>
    </div>
</aside>
