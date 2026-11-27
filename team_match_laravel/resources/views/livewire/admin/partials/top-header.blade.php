<header class="app-topheader">
    <div style="display: flex; align-items: center; gap: 14px; flex: 1; max-width: 480px;">
        <div style="position: relative; width: 100%;">
            <i data-lucide="search" style="position: absolute; left: 14px; top: 50%; transform: translateY(-50%); width: 16px; height: 16px; color: var(--color-text-muted);"></i>
            <input
                type="text"
                wire:model.live.debounce.250ms="globalSearch"
                placeholder="Cari proposal proyek, NIM mahasiswa, atau lomba..."
                class="input-field"
                style="padding-left: 38px; padding-right: 60px; height: 40px; font-size: 13px;"
            />
            <span style="position: absolute; right: 12px; top: 50%; transform: translateY(-50%); font-size: 10.5px; font-weight: 700; color: var(--color-text-muted); background: var(--color-surface-variant); padding: 2px 6px; border-radius: 4px; border: 1px solid var(--color-border);">
                ⌘K
            </span>
        </div>
    </div>

    <div style="display: flex; align-items: center; gap: 14px;">
        <!-- Semester Pill -->
        <div style="padding: 6px 14px; background-color: #FFFFFF; border: 1px solid #BFDBFE; border-radius: 9999px; display: flex; align-items: center; gap: 8px; font-size: 12px; font-weight: 700; color: var(--color-primary); box-shadow: 0 1px 4px rgba(37, 99, 235, 0.06);">
            <i data-lucide="calendar" style="width: 13px; height: 13px;"></i>
            <span>Ganjil 2026/2027</span>
        </div>

        <!-- Admin Notification Bell -->
        <div style="position: relative;">
            <button
                type="button"
                wire:click="toggleAdminNotif"
                class="btn-icon"
                title="Notifikasi Admin"
                style="position: relative; width: 38px; height: 38px; border-radius: 12px; border: 1px solid var(--color-border); background: #FFFFFF; cursor: pointer; display: flex; align-items: center; justify-content: center;"
            >
                <i data-lucide="bell" style="width: 18px; height: 18px; color: var(--color-text-secondary);"></i>
                @if(isset($adminUnreadNotifCount) && $adminUnreadNotifCount > 0)
                    <span style="position: absolute; top: -4px; right: -4px; min-width: 18px; height: 18px; padding: 0 4px; border-radius: 999px; background-color: #EF4444; color: #FFFFFF; font-size: 10px; font-weight: 800; display: flex; align-items: center; justify-content: center; border: 2px solid #FFFFFF;">
                        {{ $adminUnreadNotifCount > 99 ? '99+' : $adminUnreadNotifCount }}
                    </span>
                @endif
            </button>

            @if(!empty($isAdminNotifOpen))
                <div style="position: absolute; right: 0; top: 48px; width: 360px; background: #FFFFFF; border-radius: 16px; box-shadow: 0 10px 25px rgba(0,0,0,0.12); border: 1px solid var(--color-border); z-index: 1050; overflow: hidden;">
                    <div style="padding: 14px 16px; border-bottom: 1px solid var(--color-border); display: flex; align-items: center; justify-content: space-between; background: #F8FAFC;">
                        <h4 style="font-size: 14px; font-weight: 800; color: var(--color-text-primary); margin: 0;">Notifikasi Admin</h4>
                        <span style="font-size: 11px; font-weight: 700; color: var(--color-primary); background: #EFF6FF; padding: 2px 8px; border-radius: 999px;">
                            {{ $adminUnreadNotifCount ?? 0 }} belum dibaca
                        </span>
                    </div>

                    <div style="max-height: 380px; overflow-y: auto; padding: 8px;">
                        @forelse($adminNotifications ?? [] as $an)
                            @php $isUnread = !$an->is_read; @endphp
                            <div
                                wire:click="markAdminNotificationAsRead({{ $an->id }})"
                                style="padding: 10px 12px; border-radius: 10px; margin-bottom: 6px; cursor: pointer; transition: background 0.15s; background: {{ $isUnread ? '#EFF6FF' : 'transparent' }}; border: 1px solid {{ $isUnread ? '#BFDBFE' : 'transparent' }};"
                                onmouseover="this.style.background='#F1F5F9'"
                                onmouseout="this.style.background='{{ $isUnread ? '#EFF6FF' : 'transparent' }}'"
                            >
                                <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 3px;">
                                    <span style="font-size: 12.5px; font-weight: {{ $isUnread ? '800' : '600' }}; color: var(--color-text-primary);">
                                        {{ $an->action }}
                                    </span>
                                    <span style="font-size: 10px; color: var(--color-text-muted);">
                                        {{ $an->time }}
                                    </span>
                                </div>
                                <p style="font-size: 11.5px; color: var(--color-text-secondary); margin: 0; line-height: 1.4;">
                                    {{ $an->detail }}
                                </p>
                            </div>
                        @empty
                            <div style="padding: 30px 16px; text-align: center; color: var(--color-text-muted); font-size: 12.5px;">
                                Tidak ada notifikasi admin.
                            </div>
                        @endforelse
                    </div>
                </div>
            @endif
        </div>

        <!-- Sync SIAKAD Button -->
        <button
            wire:click="simulateSiakadSync"
            class="btn btn-outline btn-sm"
            style="height: 38px; gap: 6px;"
            title="Sinkronisasi SIAKAD"
        >
            <i data-lucide="refresh-cw" style="width: 14px; height: 14px; color: var(--color-primary);"></i>
            <span>Sinkron SIAKAD</span>
        </button>

        <!-- Tambah Lomba Button -->
        <button
            wire:click="openAddCompetitionModal"
            class="btn btn-primary btn-sm"
            style="height: 38px;"
        >
            <i data-lucide="plus" style="width: 15px; height: 15px;"></i>
            <span>Tambah Lomba</span>
        </button>
    </div>
</header>
