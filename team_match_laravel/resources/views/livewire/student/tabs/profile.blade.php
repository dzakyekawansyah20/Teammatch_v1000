<div style="padding: 24px 0 60px;">
    <!-- 1. Header Profile Hero Card -->
    <div
        class="tm-card tm-card-blue-stroke"
        style="padding: 28px; background: linear-gradient(135deg, #FFFFFF 0%, #F8FAFC 100%); margin-bottom: 20px;"
    >
        <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 18px;">
            <!-- Avatar & Identity -->
            <div style="display: flex; align-items: center; gap: 18px;">
                @php
                    $rawAvatar = $currentStudent->avatar;
                    $avatarSrc = 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150';
                    if (!empty($rawAvatar)) {
                        $avatarSrc = str_starts_with($rawAvatar, 'http') ? $rawAvatar : asset($rawAvatar);
                    }
                    $availLower = strtolower($currentStudent->availability ?? 'tersedia');
                    $availBadgeClass = match($availLower) {
                        'terbatas' => 'badge-warning',
                        'sibuk' => 'badge-danger',
                        default => 'badge-success',
                    };
                    $availBadgeStyle = match($availLower) {
                        'terbatas' => 'background-color: #FEF3C7; color: #D97706; border: 1px solid #FCD34D;',
                        'sibuk' => 'background-color: #FEE2E2; color: #DC2626; border: 1px solid #FCA5A5;',
                        default => 'background-color: #DCFCE7; color: #16A34A; border: 1px solid #86EFAC;',
                    };
                    $availText = match($availLower) {
                        'terbatas' => 'Terbatas',
                        'sibuk' => 'Sibuk',
                        default => 'Tersedia',
                    };
                @endphp
                <img
                    src="{{ $avatarSrc }}"
                    alt="{{ $currentStudent->name }}"
                    style="width: 76px; height: 76px; border-radius: 50%; object-fit: cover; border: 3px solid #FFFFFF; box-shadow: 0 4px 16px rgba(37, 99, 235, 0.3); flex-shrink: 0;"
                />

                <div>
                    <div style="display: flex; align-items: center; gap: 8px; flex-wrap: wrap;">
                        <h2 style="font-size: 22px; font-weight: 900; color: var(--color-text-primary);">
                            {{ $currentStudent->name }}
                        </h2>
                        <span class="badge {{ $availBadgeClass }}" style="{{ $availBadgeStyle }}">
                            <i data-lucide="clock" style="width: 12px; height: 12px;"></i>
                            <span>{{ $availText }}</span>
                        </span>
                        <span class="badge {{ $currentStudent->status_team === 'Ketua Tim' ? 'badge-primary' : ($currentStudent->status_team === 'Anggota Tim' ? 'badge-success' : 'badge-warning') }}">
                            {{ $currentStudent->status_team }}
                        </span>
                    </div>

                    <div style="font-size: 13px; color: var(--color-text-secondary); margin-top: 4px;">
                        NIM: <strong>{{ $currentStudent->nim }}</strong> • Program Studi <strong>{{ $currentStudent->prodi }}</strong> (Angkatan {{ $currentStudent->cohort }})
                    </div>

                    <div style="display: flex; align-items: center; gap: 14px; margin-top: 6px; font-size: 12px; color: var(--color-text-muted); flex-wrap: wrap;">
                        <span>IPK: <strong style="color: var(--color-primary); font-size: 13px;">{{ number_format($currentStudent->gpa, 2) }}</strong></span>
                        <span>•</span>
                        <span>Email: <strong>{{ $currentStudent->email ?? 'student@ac.id' }}</strong></span>
                    </div>
                </div>
            </div>

            <!-- Action Button -->
            <button
                type="button"
                wire:click="openEditProfileModal"
                class="btn btn-outline"
                style="display: flex; align-items: center; gap: 8px; font-size: 13px; font-weight: 700; border-radius: 12px;"
            >
                <i data-lucide="edit" style="width: 15px; height: 15px;"></i>
                <span>Edit Profil Mahasiswa</span>
            </button>
        </div>
    </div>

    <!-- 2. Segmented SubTabBar -->
    <div
        style="display: flex; gap: 8px; padding: 4px; background-color: #FFFFFF; border-radius: 16px; border: 1px solid var(--color-border); margin-bottom: 22px; max-width: 480px; box-shadow: var(--shadow-subtle);"
    >
        <button
            type="button"
            wire:click="setProfileSubTab('about')"
            style="flex: 1; display: flex; align-items: center; justify-content: center; gap: 8px; padding: 10px 16px; border-radius: 12px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.2s ease; background-color: {{ $profileSubTab === 'about' ? 'var(--color-primary)' : 'transparent' }}; color: {{ $profileSubTab === 'about' ? '#FFFFFF' : 'var(--color-text-secondary)' }};"
        >
            <i data-lucide="user" style="width: 15px; height: 15px;"></i>
            <span>Tentang & Keahlian</span>
        </button>

        <button
            type="button"
            wire:click="setProfileSubTab('portfolio')"
            style="flex: 1; display: flex; align-items: center; justify-content: center; gap: 8px; padding: 10px 16px; border-radius: 12px; border: none; font-size: 13px; font-weight: 700; cursor: pointer; transition: all 0.2s ease; background-color: {{ $profileSubTab === 'portfolio' ? 'var(--color-primary)' : 'transparent' }}; color: {{ $profileSubTab === 'portfolio' ? '#FFFFFF' : 'var(--color-text-secondary)' }};"
        >
            <i data-lucide="award" style="width: 15px; height: 15px;"></i>
            <span>Portofolio & Sertifikat</span>
            <span style="font-size: 11px; opacity: 0.8;">({{ count($currentStudent->portfolio_items ?? []) }})</span>
        </button>
    </div>

    <!-- 3. Sub-tab Content -->
    @if($profileSubTab === 'about')
        <div style="display: flex; flex-direction: column; gap: 20px;">
            <!-- Bio Card -->
            <div class="tm-card" style="padding: 22px; background-color: #FFFFFF;">
                <h3 style="font-size: 15px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 8px;">
                    Bio & Deskripsi Diri
                </h3>
                <p style="font-size: 13.5px; color: var(--color-text-secondary); line-height: 1.6;">
                    {{ $currentStudent->bio ?? 'Belum ada bio perkenalan diri. Klik Edit Profil untuk melengkapi.' }}
                </p>
            </div>

            <!-- Skills & Interests Grid -->
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 16px;">
                <div class="tm-card" style="padding: 20px; background-color: #FFFFFF;">
                    <h3 style="font-size: 14.5px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 10px;">
                        Keahlian Utama (Technical Skills)
                    </h3>
                    <div style="display: flex; flex-wrap: wrap; gap: 6px;">
                        @forelse($currentStudent->skills ?? [] as $sk)
                            <span class="badge badge-primary" style="font-size: 11.5px; padding: 5px 12px;">
                                {{ $sk }}
                            </span>
                        @empty
                            <span style="font-size: 12px; color: var(--color-text-muted);">Belum ada keahlian ditambahkan.</span>
                        @endforelse
                    </div>
                </div>

                <div class="tm-card" style="padding: 20px; background-color: #FFFFFF;">
                    <h3 style="font-size: 14.5px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 10px;">
                        Minat Topik & Riset (Interests)
                    </h3>
                    <div style="display: flex; flex-wrap: wrap; gap: 6px;">
                        @forelse($currentStudent->interests ?? [] as $int)
                            <span class="badge badge-sky" style="font-size: 11.5px; padding: 5px 12px;">
                                {{ $int }}
                            </span>
                        @empty
                            <span style="font-size: 12px; color: var(--color-text-muted);">Belum ada minat topik ditambahkan.</span>
                        @endforelse
                    </div>
                </div>
            </div>

            <!-- External Links Card -->
            @if(!empty($currentStudent->portfolio_links))
                <div class="tm-card" style="padding: 20px; background-color: #FFFFFF;">
                    <h3 style="font-size: 14.5px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 10px;">
                        Tautan Eksternal & Jejaring Profesional
                    </h3>
                    <div style="display: flex; flex-wrap: wrap; gap: 10px;">
                        @foreach($currentStudent->portfolio_links as $link)
                            <a
                                href="{{ str_starts_with($link, 'http') ? $link : 'https://' . $link }}"
                                target="_blank"
                                rel="noopener noreferrer"
                                class="btn btn-sm btn-outline"
                                style="font-size: 12px; display: inline-flex; align-items: center; gap: 6px; padding: 6px 12px; border-radius: 8px;"
                            >
                                <i data-lucide="globe" style="width: 13px; height: 13px;"></i>
                                <span>{{ $link }}</span>
                                <i data-lucide="external-link" style="width: 11px; height: 11px;"></i>
                            </a>
                        @endforeach
                    </div>
                </div>
            @endif

            <!-- Bookmarked Projects Section -->
            <div class="tm-card" style="padding: 22px; background-color: #FFFFFF;">
                <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 14px;">
                    <h3 style="font-size: 15px; font-weight: 800; color: var(--color-text-primary);">
                        Lowongan Proyek yang Disimpan ({{ $bookmarkedProjects->count() }})
                    </h3>
                </div>

                @if($bookmarkedProjects->isEmpty())
                    <p style="font-size: 13px; color: var(--color-text-muted);">
                        Anda belum menyimpan lowongan proyek apapun. Buka menu Jelajah Proyek dan klik ikon bookmark untuk menyimpan lowongan favorit.
                    </p>
                @else
                    <div class="projects-grid">
                        @foreach($bookmarkedProjects as $proj)
                            <div style="padding: 16px; border-radius: 12px; border: 1px solid var(--color-border); background-color: var(--color-surface-variant); display: flex; flex-direction: column; justify-content: space-between;">
                                <div>
                                    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 6px;">
                                        <span class="badge badge-sky" style="font-size: 10px;">{{ $proj->category ?: 'PJBL' }}</span>
                                        <button
                                            type="button"
                                            wire:click="toggleProjectBookmark('{{ $proj->id }}')"
                                            class="btn-icon"
                                            title="Hapus dari Tersimpan"
                                            style="width: 28px; height: 28px; color: var(--color-primary);"
                                        >
                                            <i data-lucide="bookmark" style="width: 14px; height: 14px; fill: currentColor;"></i>
                                        </button>
                                    </div>
                                    <h4 style="font-size: 14px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 6px;">
                                        {{ $proj->title }}
                                    </h4>
                                    <div style="font-size: 11.5px; color: var(--color-text-secondary); margin-bottom: 12px;">
                                        Inisiator: {{ $proj->owner_name }}
                                    </div>
                                </div>
                                <button
                                    type="button"
                                    wire:click="openProjectDetail('{{ $proj->id }}')"
                                    class="btn btn-sm btn-outline"
                                    style="width: 100%; font-size: 11.5px;"
                                >
                                    Lihat Detail Lowongan
                                </button>
                            </div>
                        @endforeach
                    </div>
                @endif
            </div>
        </div>
    @else
        <!-- Portfolio Tab -->
        <div>
            @php
                $portfolioItems = $currentStudent->portfolio_items ?? [];
            @endphp
            @if(empty($portfolioItems) || count($portfolioItems) === 0)
                <div class="tm-card" style="padding: 48px; text-align: center; background-color: #FFFFFF;">
                    <div style="width: 48px; height: 48px; border-radius: 50%; background: var(--color-primary-pale); color: var(--color-primary); display: flex; align-items: center; justify-content: center; margin: 0 auto 14px;">
                        <i data-lucide="award" style="width: 24px; height: 24px;"></i>
                    </div>
                    <h3 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 4px;">
                        Belum Ada Portofolio Tersimpan
                    </h3>
                    <p style="font-size: 13px; color: var(--color-text-secondary); margin-bottom: 14px;">
                        Unggah bukti sertifikat atau tautan repositori proyek melalui menu Edit Profil untuk memperkuat profil dan rekomendasi SPK SAW.
                    </p>
                    <button type="button" wire:click="openEditProfileModal" class="btn btn-sm btn-primary">
                        + Unggah Portofolio Sekarang
                    </button>
                </div>
            @else
                <div class="projects-grid">
                    @foreach($portfolioItems as $item)
                        <div class="tm-card tm-card-blue-stroke" style="background-color: #FFFFFF; overflow: hidden; display: flex; flex-direction: column; justify-content: space-between;">
                            <div>
                                @if(!empty($item['imageUrl']))
                                    <div
                                        wire:click="openCertificateModal('{{ $item['id'] }}')"
                                        style="height: 160px; overflow: hidden; position: relative; cursor: pointer; background: #000;"
                                    >
                                        <img src="{{ $item['imageUrl'] }}" alt="{{ $item['title'] }}" style="width: 100%; height: 100%; object-fit: cover;" />
                                        <div style="position: absolute; bottom: 8px; right: 8px; background: rgba(0,0,0,0.6); color: #FFF; padding: 2px 8px; border-radius: 6px; font-size: 10.5px; font-weight: 700;">
                                            Klik Perbesar
                                        </div>
                                    </div>
                                @endif

                                <div style="padding: 16px;">
                                    <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 8px;">
                                        @php
                                            $vStatus = strtolower($item['verification_status'] ?? $item['status'] ?? 'menunggu');
                                        @endphp
                                        @if($vStatus === 'terverifikasi' || $vStatus === 'verified')
                                            <span class="badge" style="font-size: 10.5px; font-weight: 700; background-color: #ECFDF5; color: #059669; border: 1px solid #A7F3D0;">
                                                ✓ Terverifikasi
                                            </span>
                                        @elseif($vStatus === 'revisi' || $vStatus === 'revision')
                                            <span class="badge" style="font-size: 10.5px; font-weight: 700; background-color: #FFF1F2; color: #E11D48; border: 1px solid #FECDD3;">
                                                ⚠️ Perlu Revisi
                                            </span>
                                        @else
                                            <span class="badge" style="font-size: 10.5px; font-weight: 700; background-color: #FFFBEB; color: #D97706; border: 1px solid #FDE68A;">
                                                ⏳ Menunggu Verifikasi
                                            </span>
                                        @endif
                                        <button
                                            type="button"
                                            wire:click="deletePortfolioItem('{{ $item['id'] }}')"
                                            class="btn-icon"
                                            title="Hapus Portofolio"
                                            style="width: 24px; height: 24px; color: var(--color-danger, #EF4444);"
                                        >
                                            <i data-lucide="trash-2" style="width: 13px; height: 13px;"></i>
                                        </button>
                                    </div>
                                    <h4 style="font-size: 15px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 8px; line-height: 1.35;">
                                        {{ $item['title'] }}
                                    </h4>
                                    <p style="font-size: 12.5px; color: var(--color-text-secondary); line-height: 1.45;">
                                        {{ $item['description'] ?? '' }}
                                    </p>

                                    @if(($vStatus === 'revisi' || $vStatus === 'revision') && !empty($item['reviewer_notes']))
                                        <div style="margin-top: 10px; padding: 10px 12px; border-radius: 8px; background-color: #FFF1F2; border: 1px solid #FECDD3;">
                                            <div style="display: flex; align-items: center; gap: 6px; color: #E11D48; font-weight: 700; font-size: 11.5px; margin-bottom: 2px;">
                                                <i data-lucide="alert-circle" style="width: 14px; height: 14px;"></i>
                                                <span>Catatan Revisi Admin:</span>
                                            </div>
                                            <p style="font-size: 12px; color: #9F1239; margin: 0; line-height: 1.4;">
                                                {{ $item['reviewer_notes'] }}
                                            </p>
                                        </div>
                                    @endif
                                </div>
                            </div>

                            <div style="padding: 12px 16px; border-top: 1px solid var(--color-border-subtle); display: flex; align-items: center; justify-content: space-between;">
                                @if(!empty($item['link']))
                                    <a
                                        href="{{ str_starts_with($item['link'], 'http') ? $item['link'] : 'https://' . $item['link'] }}"
                                        target="_blank"
                                        rel="noopener noreferrer"
                                        class="btn btn-sm btn-outline"
                                        style="font-size: 11.5px; display: flex; align-items: center; gap: 6px;"
                                    >
                                        <i data-lucide="external-link" style="width: 13px; height: 13px;"></i>
                                        <span>Buka Portofolio</span>
                                    </a>
                                @endif
                                <button
                                    type="button"
                                    wire:click="openCertificateModal('{{ $item['id'] }}')"
                                    class="btn btn-sm btn-primary"
                                    style="font-size: 11.5px;"
                                >
                                    Lihat Detail
                                </button>
                            </div>
                        </div>
                    @endforeach
                </div>
            @endif
        </div>
    @endif
</div>
