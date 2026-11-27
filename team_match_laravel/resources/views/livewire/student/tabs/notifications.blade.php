<div style="padding: 24px 0 60px; max-width: 780px; margin: 0 auto;">
    <!-- Header -->
    <div style="margin-bottom: 22px;">
        <div style="display: flex; align-items: center; gap: 8px; color: var(--color-primary); font-weight: 700; font-size: 13px; margin-bottom: 4px;">
            <i data-lucide="bell" style="width: 16px; height: 16px;"></i>
            <span>Pemberitahuan Sistem</span>
        </div>
        <h1 style="font-size: 26px; font-weight: 800; letter-spacing: -0.5px;">
            Aktivitas & Notifikasi
        </h1>
        <p style="font-size: 13.5px; color: var(--color-text-secondary); margin-top: 2px;">
            Pantau pembaruan status proposal, lamaran masuk, dan batas waktu lomba penting.
        </p>
    </div>

    <!-- Notification Feed -->
    <div class="tm-card tm-card-blue-stroke" style="background-color: #FFFFFF; padding: 20px;">
        <div style="display: flex; flex-direction: column; gap: 14px;">
            @forelse($notifications as $notif)
                @php
                    $isUnread = !$notif->is_read;
                @endphp
                <div
                    wire:click="markNotificationAsRead({{ $notif->id }})"
                    style="display: flex; align-items: flex-start; gap: 14px; padding: 14px; border-radius: 12px; background-color: {{ $isUnread ? '#F0F9FF' : 'var(--color-surface-variant)' }}; border: 1.5px solid {{ $isUnread ? '#BAE6FD' : 'var(--color-border-subtle)' }}; cursor: pointer; transition: all 0.2s ease; position: relative;"
                    onmouseover="this.style.transform='translateY(-1px)'; this.style.boxShadow='0 4px 12px rgba(0,0,0,0.05)'"
                    onmouseout="this.style.transform='none'; this.style.boxShadow='none'"
                >
                    @if($isUnread)
                        <span style="position: absolute; top: 14px; right: 14px; width: 8px; height: 8px; border-radius: 50%; background-color: #0284C7;" title="Belum dibaca"></span>
                    @endif

                    <div
                        style="width: 38px; height: 38px; border-radius: 10px; display: flex; align-items: center; justify-content: center; flex-shrink: 0; background-color: {{ $notif->type === 'success' ? '#DCFCE7' : ($notif->type === 'warning' ? '#FEF3C7' : '#EFF6FF') }}; color: {{ $notif->type === 'success' ? '#166534' : ($notif->type === 'warning' ? '#92400E' : 'var(--color-primary)') }};"
                    >
                        @if($notif->type === 'success')
                            <i data-lucide="check-circle" style="width: 20px; height: 20px;"></i>
                        @elseif($notif->type === 'warning')
                            <i data-lucide="alert-triangle" style="width: 20px; height: 20px;"></i>
                        @else
                            <i data-lucide="bell" style="width: 20px; height: 20px;"></i>
                        @endif
                    </div>

                    <div style="flex: 1; padding-right: 14px;">
                        <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 2px;">
                            <h4 style="font-size: 14px; font-weight: {{ $isUnread ? '800' : '700' }}; color: var(--color-text-primary);">
                                {{ $notif->action }}
                            </h4>
                            <span style="font-size: 11px; color: var(--color-text-muted);">
                                {{ $notif->time }}
                            </span>
                        </div>
                        <p style="font-size: 12.5px; color: var(--color-text-secondary); line-height: 1.45;">
                            {{ $notif->detail }}
                        </p>
                    </div>
                </div>
            @empty
                <div style="text-align: center; padding: 30px; color: var(--color-text-muted);">
                    Tidak ada notifikasi baru saat ini.
                </div>
            @endforelse
        </div>
    </div>
</div>
