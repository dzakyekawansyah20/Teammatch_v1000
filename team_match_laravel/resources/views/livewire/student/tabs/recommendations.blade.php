<div style="padding: 24px 0 60px;">
    <!-- Top Section -->
    <div style="margin-bottom: 20px;">
        <div style="display: flex; align-items: center; gap: 8px; color: var(--color-primary); font-weight: 700; font-size: 13px; margin-bottom: 4px;">
            <i data-lucide="sparkles" style="width: 16px; height: 16px;"></i>
            <span>Sistem Pendukung Keputusan (SPK) SAW</span>
        </div>
        <h1 style="font-size: 26px; font-weight: 800; letter-spacing: -0.5px;">
            Rekomendasi Rekan Tim Terbimbing Algoritma
        </h1>
        <p style="font-size: 13.5px; color: var(--color-text-secondary); margin-top: 2px;">
            Peringkat kandidat dihitung otomatis berdasarkan normalisasi matriks keputusan dan bobot kriteria proyek Anda
        </p>
    </div>

    @if($myInitiated->isEmpty())
        <!-- Empty State: Pengguna Belum Memiliki Proyek -->
        <div class="tm-card" style="padding: 56px 24px; text-align: center; background-color: #FFFFFF; border-radius: 20px; border: 1.5px dashed #93C5FD; box-shadow: var(--shadow-card);">
            <div style="width: 56px; height: 56px; border-radius: 50%; background: var(--color-primary-pale); color: var(--color-primary); display: flex; align-items: center; justify-content: center; margin: 0 auto 16px;">
                <i data-lucide="folder-plus" style="width: 28px; height: 28px;"></i>
            </div>
            <h3 style="font-size: 19px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 6px;">
                Belum Memiliki Proyek Inisiasi
            </h3>
            <p style="font-size: 13.5px; color: var(--color-text-secondary); max-width: 480px; margin: 0 auto 20px; line-height: 1.55;">
                Sistem Pendukung Keputusan (SPK) SAW merekomendasikan rekan tim terbaik berdasarkan kriteria dan kebutuhan proyek yang Anda buat. Silakan buat proyek baru terlebih dahulu untuk melihat rekomendasi anggota berbasis algoritma SAW.
            </p>
            <button
                type="button"
                wire:click="openProjectForm"
                class="btn btn-primary"
                style="font-size: 13px; font-weight: 700; padding: 10px 22px; border-radius: 12px; display: inline-flex; align-items: center; gap: 8px;"
            >
                <i data-lucide="plus-circle" style="width: 17px; height: 17px;"></i>
                <span>Buat Proyek Baru Sekarang</span>
            </button>
        </div>
    @else
        <!-- Project Selector Bar (Hanya Proyek Milik Sendiri) -->
        <div class="tm-card" style="padding: 16px 20px; background-color: #FFFFFF; margin-bottom: 16px; display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 12px; border: 1.5px solid #BFDBFE;">
            <div style="display: flex; align-items: center; gap: 12px; flex: 1; min-width: 280px;">
                <div style="width: 38px; height: 38px; border-radius: 10px; background-color: var(--color-primary-pale); color: var(--color-primary); display: flex; align-items: center; justify-content: center; flex-shrink: 0;">
                    <i data-lucide="layers" style="width: 20px; height: 20px;"></i>
                </div>
                <div style="flex: 1;">
                    <div style="font-size: 11px; color: var(--color-text-muted); font-weight: 700; text-transform: uppercase;">
                        PILIH PROYEK INISIASI ANDA UNTUK DIHITUNG:
                    </div>
                    <select wire:model.live="sawProjectId" style="width: 100%; border: none; background: transparent; font-weight: 800; font-size: 15px; color: var(--color-text-primary); cursor: pointer; outline: none; padding: 2px 0;">
                        @foreach($myInitiated as $p)
                            <option value="{{ $p->id }}">{{ $p->title }} (Sisa {{ $p->remaining_slots }} Slot • Preset: {{ $p->preset_rekomendasi ?? 'Standar Berimbang' }})</option>
                        @endforeach
                    </select>
                </div>
            </div>

            <div style="display: flex; align-items: center; gap: 8px;">
                <button wire:click="openProjectForm" class="btn btn-secondary btn-sm" style="font-size: 12px;">
                    <i data-lucide="plus-circle" style="width: 14px; height: 14px;"></i>
                    <span>Buat Proyek Lain</span>
                </button>
            </div>
        </div>

        <!-- Presets Bar -->
        <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 10px; background: #FFFFFF; padding: 12px 18px; border-radius: 16px; border: 1.5px solid #BFDBFE; margin-bottom: 20px;">
            <div style="display: flex; align-items: center; gap: 8px;">
                <i data-lucide="sparkles" style="width: 16px; height: 16px; color: var(--color-primary);"></i>
                <span style="font-size: 12.5px; font-weight: 800; color: var(--color-text-primary);">Preset Bobot Kriteria SAW:</span>
            </div>
            <div style="display: flex; align-items: center; gap: 6px; flex-wrap: wrap;">
                <button
                    type="button"
                    wire:click="setSawPreset('Standar Berimbang')"
                    class="btn btn-sm {{ in_array($sawWeightPreset, ['standar', 'Standar Berimbang']) ? 'btn-primary' : 'btn-outline' }}"
                    style="font-size: 11px; font-weight: 700; border-radius: 999px; padding: 5px 12px;"
                >
                    Standar Berimbang
                </button>
                <button
                    type="button"
                    wire:click="setSawPreset('Fokus Akademik')"
                    class="btn btn-sm {{ in_array($sawWeightPreset, ['akademik', 'Fokus Akademik']) ? 'btn-primary' : 'btn-outline' }}"
                    style="font-size: 11px; font-weight: 700; border-radius: 999px; padding: 5px 12px;"
                >
                    Fokus Akademik
                </button>
                <button
                    type="button"
                    wire:click="setSawPreset('Fokus Portofolio')"
                    class="btn btn-sm {{ in_array($sawWeightPreset, ['portofolio', 'pengalaman', 'Fokus Portofolio']) ? 'btn-primary' : 'btn-outline' }}"
                    style="font-size: 11px; font-weight: 700; border-radius: 999px; padding: 5px 12px;"
                >
                    Fokus Portofolio
                </button>
                <button
                    type="button"
                    wire:click="setSawPreset('Fokus Keahlian')"
                    class="btn btn-sm {{ in_array($sawWeightPreset, ['keahlian', 'teknis', 'Fokus Keahlian']) ? 'btn-primary' : 'btn-outline' }}"
                    style="font-size: 11px; font-weight: 700; border-radius: 999px; padding: 5px 12px;"
                >
                    Fokus Keahlian
                </button>
                <button
                    type="button"
                    wire:click="setSawPreset('Kustom')"
                    class="btn btn-sm {{ in_array($sawWeightPreset, ['Kustom', 'kustom', 'Custom', 'custom']) ? 'btn-primary' : 'btn-outline' }}"
                    style="font-size: 11px; font-weight: 700; border-radius: 999px; padding: 5px 12px; display: inline-flex; align-items: center; gap: 5px;"
                >
                    <i data-lucide="sliders-horizontal" style="width: 12px; height: 12px;"></i>
                    <span>Custom</span>
                </button>
            </div>
        </div>

        @if(in_array($sawWeightPreset, ['Kustom', 'kustom', 'Custom', 'custom']))
            @php
                $sliderMeta = [
                    'skill_match' => 'Skill (Kesesuaian Keahlian)',
                    'study_program_match' => 'Program Studi',
                    'availability' => 'Ketersediaan Waktu',
                    'experience' => 'Portofolio',
                    'gpa' => 'IPK',
                ];
                $totalCustomPct = (int) round(array_sum($customSawWeights ?: []) * 100);
            @endphp
            <div style="background: #FFFFFF; padding: 16px 18px; border-radius: 16px; border: 1.5px solid #BFDBFE; margin-bottom: 20px;">
                <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 8px; margin-bottom: 12px;">
                    <div style="display: flex; align-items: center; gap: 8px;">
                        <i data-lucide="sliders-horizontal" style="width: 16px; height: 16px; color: var(--color-primary);"></i>
                        <span style="font-size: 13px; font-weight: 800; color: var(--color-text-primary);">Atur Bobot Kriteria SAW (Custom Manual)</span>
                    </div>
                    <span style="padding: 4px 10px; font-size: 11px; font-weight: 800; border-radius: 999px; background: #ECFDF5; color: #047857; border: 1px solid #A7F3D0;">
                        Total Bobot: {{ $totalCustomPct }}%
                    </span>
                </div>
                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 12px 18px;">
                    @foreach($sliderMeta as $sKey => $sLabel)
                        @php
                            $sPct = (int) round(((float) ($customSawWeights[$sKey] ?? 0.0)) * 100);
                            $isLocked = in_array($sKey, $lockedSawWeights ?? [], true);
                        @endphp
                        <div style="background: {{ $isLocked ? '#FFFBEB' : '#F8FAFC' }}; padding: 10px 12px; border-radius: 10px; border: 1px solid {{ $isLocked ? '#FCD34D' : '#E2E8F0' }};">
                            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 6px; gap: 6px;">
                                <span style="font-size: 12px; font-weight: 700; color: #334155;">{{ $sLabel }}</span>
                                <div style="display: flex; align-items: center; gap: 6px;">
                                    <button
                                        type="button"
                                        wire:click="toggleSawWeightLock('{{ $sKey }}')"
                                        title="{{ $isLocked ? 'Buka kunci bobot' : 'Kunci bobot agar tidak ikut berubah' }}"
                                        style="display: inline-flex; align-items: center; gap: 4px; padding: 2px 7px; border-radius: 6px; font-size: 10.5px; font-weight: 700; cursor: pointer; border: 1px solid {{ $isLocked ? '#F59E0B' : '#CBD5E1' }}; background: {{ $isLocked ? '#FEF3C7' : '#FFFFFF' }}; color: {{ $isLocked ? '#B45309' : '#64748B' }};"
                                    >
                                        <i data-lucide="{{ $isLocked ? 'lock' : 'unlock' }}" style="width: 11px; height: 11px;"></i>
                                        <span>{{ $isLocked ? 'Terkunci' : 'Kunci' }}</span>
                                    </button>
                                    <span class="saw-pct-val" style="font-size: 12px; font-weight: 800; color: {{ $isLocked ? '#B45309' : 'var(--color-primary)' }}; background: {{ $isLocked ? '#FEF3C7' : '#EFF6FF' }}; padding: 2px 8px; border-radius: 6px;">{{ $sPct }}%</span>
                                </div>
                            </div>
                            <input
                                type="range"
                                min="0"
                                max="100"
                                step="5"
                                value="{{ $sPct }}"
                                @if($isLocked) disabled @endif
                                oninput="this.previousElementSibling.querySelector('.saw-pct-val').textContent = this.value + '%'"
                                wire:change="updateCustomSawWeight('{{ $sKey }}', $event.target.value)"
                                style="width: 100%; accent-color: {{ $isLocked ? '#D97706' : '#2563EB' }}; cursor: {{ $isLocked ? 'not-allowed' : 'pointer' }}; opacity: {{ $isLocked ? '0.65' : '1' }};"
                            />
                        </div>
                    @endforeach
                </div>
            </div>
        @endif

        <!-- Recommendations Feed -->
        @if(empty($recommendations))
            <div class="tm-card" style="padding: 40px; text-align: center; background-color: #FFFFFF; border-radius: 16px;">
                <div style="width: 44px; height: 44px; border-radius: 50%; background: #F1F5F9; color: var(--color-text-muted); display: flex; align-items: center; justify-content: center; margin: 0 auto 12px;">
                    <i data-lucide="users" style="width: 22px; height: 22px;"></i>
                </div>
                <h4 style="font-size: 15px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 4px;">
                    Tidak Ada Kandidat Tambahan untuk Direkomendasikan
                </h4>
                <p style="font-size: 12.5px; color: var(--color-text-secondary); max-width: 420px; margin: 0 auto;">
                    Semua kandidat mahasiswa telah bergabung ke dalam tim atau sudah memiliki undangan aktif pada proyek ini.
                </p>
            </div>
        @else
            <div style="display: flex; flex-direction: column; gap: 14px;">
                @foreach($recommendations as $index => $rec)
                    @php
                        $rank = $index + 1;
                        $isTop = $rank === 1;
                        $stu = $rec['student'];
                        $availLower = strtolower($stu->availability ?? 'tersedia');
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
                    <div
                        wire:key="rec-card-{{ $stu->id }}"
                        class="tm-card tm-card-interactive tm-card-blue-stroke"
                        style="padding: 20px; background-color: #FFFFFF; border: {{ $isTop ? '2px solid var(--color-primary)' : '1.5px solid #BFDBFE' }}; box-shadow: {{ $isTop ? '0 8px 24px rgba(37, 99, 235, 0.12)' : 'var(--shadow-card)' }}; border-radius: 20px;"
                    >
                        <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 14px; margin-bottom: 14px;">
                            <div style="display: flex; align-items: center; gap: 14px;">
                                <div style="width: 44px; height: 44px; border-radius: 14px; background-color: {{ $isTop ? 'var(--color-primary)' : 'var(--color-surface-variant)' }}; color: {{ $isTop ? '#FFFFFF' : 'var(--color-text-primary)' }}; display: flex; align-items: center; justify-content: center; font-size: 18px; font-weight: 900; flex-shrink: 0;">
                                    #{{ $rank }}
                                </div>
                                <img
                                    src="{{ $stu->avatar ?? 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150' }}"
                                    alt="{{ $stu->name }}"
                                    loading="lazy"
                                    decoding="async"
                                    style="width: 44px; height: 44px; border-radius: 50%; object-fit: cover; border: 2px solid var(--color-border);"
                                />
                                <div>
                                    <div style="display: flex; align-items: center; gap: 8px; flex-wrap: wrap;">
                                        <h4 style="font-size: 16.5px; font-weight: 800; color: var(--color-text-primary);">
                                            {{ $stu->name }}
                                        </h4>
                                        <span class="badge {{ $availBadgeClass }}" style="{{ $availBadgeStyle }} font-size: 11px; display: inline-flex; align-items: center; gap: 4px;">
                                            <i data-lucide="clock" style="width: 12px; height: 12px;"></i>
                                            <span>{{ $availText }}</span>
                                        </span>
                                        @if($isTop)
                                            <span class="badge badge-success" style="font-size: 10.5px;">Rekomendasi Utama</span>
                                        @endif
                                    </div>
                                    <div style="font-size: 12px; color: var(--color-text-secondary); margin-top: 2px;">
                                        {{ $stu->prodi }} • Angkatan {{ $stu->cohort }} • IPK {{ number_format($stu->gpa, 2) }}
                                    </div>
                                </div>
                            </div>

                            <!-- Match Score Badge -->
                            <div style="padding: 8px 16px; border-radius: 9999px; background-color: {{ $isTop ? 'var(--color-primary-pale)' : 'var(--color-surface-variant)' }}; border: 1.5px solid {{ $isTop ? 'var(--color-primary-light)' : 'var(--color-border)' }}; text-align: right;">
                                <div style="font-size: 20px; font-weight: 900; color: var(--color-primary); line-height: 1;">
                                    {{ $rec['matchPercentage'] }}%
                                </div>
                                <div style="font-size: 10.5px; font-weight: 600; color: var(--color-text-muted);">
                                    Skor V: {{ number_format($rec['score'], 4) }}
                                </div>
                            </div>
                        </div>

                        <!-- Contributions Bars -->
                        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(130px, 1fr)); gap: 8px; background-color: var(--color-surface-variant); border-radius: 12px; padding: 12px; margin-bottom: 14px;">
                            @php
                                $critLabels = [
                                    'skill_match' => 'Skill',
                                    'study_program_match' => 'Prodi',
                                    'availability' => 'Waktu',
                                    'experience' => 'Portofolio',
                                    'gpa' => 'IPK',
                                ];
                            @endphp
                            @foreach($critLabels as $key => $lbl)
                                @php
                                    $rVal = (float) ($rec['normalizedValues'][$key] ?? 0.0);
                                    $pct = (int) round($rVal * 100);
                                @endphp
                                <div>
                                    <div style="display: flex; justify-content: space-between; font-size: 11px; margin-bottom: 3px;">
                                        <span style="color: var(--color-text-secondary); font-weight: 600;">{{ $lbl }}</span>
                                        <span style="font-weight: 700; color: var(--color-primary);">{{ $pct }}%</span>
                                    </div>
                                    <div style="height: 4px; background-color: #E2E8F0; border-radius: 999px; overflow: hidden;">
                                        <div style="height: 100%; width: {{ $pct }}%; background-color: var(--color-primary); border-radius: 999px;"></div>
                                    </div>
                                </div>
                            @endforeach
                        </div>

                        <!-- Actions -->
                        <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 8px; border-top: 1px solid var(--color-border-subtle); padding-top: 12px;">
                            <div style="display: flex; align-items: center; gap: 8px;">
                                <button
                                    type="button"
                                    wire:click="openSawBreakdown('{{ $stu->id }}', '{{ $sawProject->id }}')"
                                    class="btn btn-sm btn-outline"
                                    style="font-size: 12px; color: var(--color-primary); border-color: #BFDBFE;"
                                >
                                    <i data-lucide="calculator" style="width: 14px; height: 14px;"></i>
                                    <span>Rincian Hitung (Matriks)</span>
                                </button>
                                <button
                                    type="button"
                                    wire:click="openCandidateDetail('{{ $stu->id }}')"
                                    class="btn btn-sm btn-outline"
                                    style="font-size: 12px;"
                                >
                                    <i data-lucide="user" style="width: 14px; height: 14px;"></i>
                                    <span>Profil Lengkap</span>
                                </button>
                                <button
                                    type="button"
                                    wire:click="openChatWith('{{ $stu->id }}')"
                                    class="btn btn-sm btn-outline"
                                    style="font-size: 12px;"
                                >
                                    <i data-lucide="message-square" style="width: 14px; height: 14px;"></i>
                                    <span>Kirim Chat</span>
                                </button>
                            </div>

                            @if($availLower === 'sibuk')
                                <button
                                    type="button"
                                    data-invite-btn="{{ $stu->id }}"
                                    disabled
                                    class="btn btn-sm"
                                    style="font-size: 12.5px; background-color: #F1F5F9; color: #94A3B8; border: 1px solid #CBD5E1; cursor: not-allowed; opacity: 0.75;"
                                >
                                    <i data-lucide="slash" style="width: 14px; height: 14px;"></i>
                                    <span>Tidak Menerima Ajakan</span>
                                </button>
                            @else
                                <button
                                    type="button"
                                    data-invite-btn="{{ $stu->id }}"
                                    onclick="window.openGlobalInviteModal('{{ $stu->id }}', '{{ addslashes($stu->name) }}', '{{ $availLower }}')"
                                    class="btn btn-sm btn-primary"
                                    style="font-size: 12.5px;"
                                >
                                    <i data-lucide="send" style="width: 14px; height: 14px;"></i>
                                    <span>Undang ke Tim</span>
                                </button>
                            @endif
                        </div>
                    </div>
                @endforeach
            </div>
        @endif
    @endif
</div>
