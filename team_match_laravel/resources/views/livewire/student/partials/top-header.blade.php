@php
    $pageTitles = [
        'home' => ['title' => 'Beranda Mahasiswa', 'breadcrumb' => 'TeamMatch / Beranda'],
        'discovery' => ['title' => 'Jelajah Proyek Kolaborasi', 'breadcrumb' => 'Proyek / Eksplorasi'],
        'recommendations' => ['title' => 'Rekomendasi Rekan Tim', 'breadcrumb' => 'Kecerdasan Tim / Rekomendasi'],
        'competitions' => ['title' => 'Pusat Informasi Kompetisi & Lomba', 'breadcrumb' => 'Prestasi / Katalog Lomba'],
        'my-projects' => ['title' => 'Proyek Saya & Kelola Pelamar', 'breadcrumb' => 'Aktivitas / Proyek Tim'],
        'join-requests' => ['title' => 'Permintaan Bergabung', 'breadcrumb' => 'Aktivitas / Permintaan Bergabung'],
        'invitations' => ['title' => 'Undangan Bergabung', 'breadcrumb' => 'Aktivitas / Undangan Bergabung'],
        'chat' => ['title' => 'Pesan & Diskusi Privat', 'breadcrumb' => 'Komunikasi / Chat'],
        'profile' => ['title' => 'Profil Mahasiswa', 'breadcrumb' => 'Akun / Profil Saya'],
        'settings' => ['title' => 'Pengaturan Akun', 'breadcrumb' => 'Sistem / Pengaturan'],
        'notifications' => ['title' => 'Pusat Notifikasi', 'breadcrumb' => 'Akun / Notifikasi'],
    ];
    $currentInfo = $pageTitles[$activeTab] ?? ['title' => 'Portal Mahasiswa', 'breadcrumb' => 'TeamMatch'];
    $unreadNotifs = $unreadNotificationCount ?? 0;
@endphp

<header
    class="app-topheader"
    style="position: sticky; top: 0; z-index: 900; background-color: rgba(255, 255, 255, 0.88); backdrop-filter: blur(16px); border-bottom: 1px solid var(--color-border); height: 66px; display: flex; align-items: center; justify-content: space-between; padding: 0 24px;"
>
    <!-- Left: Breadcrumb & Title -->
    <div>
        <div style="font-size: 11px; font-weight: 700; color: var(--color-primary); text-transform: uppercase; letter-spacing: 0.04em; line-height: 1;">
            {{ $currentInfo['breadcrumb'] }}
        </div>
        <h2 style="font-size: 17.5px; font-weight: 800; color: var(--color-text-primary); margin-top: 3px; letter-spacing: -0.3px; line-height: 1.2;">
            {{ $currentInfo['title'] }}
        </h2>
    </div>

    <!-- Right: Quick Action Shortcuts -->
    <div style="display: flex; align-items: center; gap: 10px;">
        <!-- SPK SAW Fast Shortcut Pill -->
        <button
            type="button"
            wire:click="setTab('recommendations')"
            class="btn btn-sm"
            style="display: flex; align-items: center; gap: 6px; font-size: 12px; font-weight: 700; border-radius: 999px; padding: 6px 14px; background: linear-gradient(135deg, #EFF6FF 0%, #DBEAFE 100%); color: var(--color-primary-dark); border: 1.5px solid #BFDBFE;"
        >
            <i data-lucide="sparkles" style="width: 14px; height: 14px; color: var(--color-primary);"></i>
            <span>Rekomendasi</span>
        </button>

        <!-- Chat Icon Button -->
        <button
            type="button"
            wire:click="setTab('chat')"
            class="btn-icon"
            title="Buka Chat"
            style="position: relative; width: 38px; height: 38px; border-radius: 12px; border: 1px solid var(--color-border); background: #FFFFFF;"
        >
            <i data-lucide="message-square" style="width: 17px; height: 17px; color: var(--color-text-secondary);"></i>
            @if($unreadMessageCount > 0)
                <span style="position: absolute; top: 6px; right: 6px; width: 8px; height: 8px; border-radius: 50%; background-color: var(--color-primary);"></span>
            @endif
        </button>

        <!-- Notifications Icon Button -->
        <button
            type="button"
            wire:click="setTab('notifications')"
            class="btn-icon"
            title="Notifikasi"
            style="position: relative; width: 38px; height: 38px; border-radius: 12px; border: 1px solid var(--color-border); background: #FFFFFF;"
        >
            <i data-lucide="bell" style="width: 17px; height: 17px; color: var(--color-text-secondary);"></i>
            @if($unreadNotifs > 0)
                <span style="position: absolute; top: -4px; right: -4px; min-width: 18px; height: 18px; padding: 0 4px; border-radius: 999px; background-color: #EF4444; color: #FFFFFF; font-size: 10px; font-weight: 800; display: flex; align-items: center; justify-content: center; border: 2px solid #FFFFFF;">
                    {{ $unreadNotifs > 99 ? '99+' : $unreadNotifs }}
                </span>
            @endif
        </button>

        <!-- Current Student Avatar Pill (Opens Profile) -->
        <div
            wire:click="setTab('profile')"
            style="display: flex; align-items: center; gap: 8px; padding: 4px 10px 4px 4px; border-radius: 999px; background: #FFFFFF; border: 1px solid var(--color-border); cursor: pointer;"
            title="Profil akun"
        >
            <img
                src="{{ $currentStudent->avatar ?? 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150' }}"
                alt="{{ $currentStudent->name }}"
                style="width: 30px; height: 30px; border-radius: 50%; object-fit: cover;"
            />
            <span style="font-size: 12.5px; font-weight: 700; color: var(--color-text-primary); max-width: 120px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">
                {{ $currentStudent->name }}
            </span>
            <i data-lucide="chevron-down" style="width: 14px; height: 14px; color: var(--color-text-muted);"></i>
        </div>
    </div>
</header>
