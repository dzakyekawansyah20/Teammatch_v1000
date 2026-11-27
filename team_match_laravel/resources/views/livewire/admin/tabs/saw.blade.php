@php
    $totalWeight = array_sum($sawWeights);
    $totalSumPct = (int) round($totalWeight * 100);
    $isExact100 = $totalSumPct === 100;
@endphp

<div style="display: flex; flex-direction: column; gap: 22px;">
    <!-- Top Header -->
    <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 12px;">
        <div>
            <h2 style="font-size: 20px; font-weight: 900; color: var(--color-text-primary); letter-spacing: -0.3px;">
                Konfigurasi Algoritma SPK SAW (Simple Additive Weighting)
            </h2>
            <p style="font-size: 12.5px; color: var(--color-text-secondary); margin-top: 2px;">
                Atur pembobotan 6 kriteria matching rekomendasi tim dan uji kalkulasi matriks secara real-time.
            </p>
        </div>

        <div style="display: flex; align-items: center; gap: 10px;">
            <span style="font-size: 12.5px; color: var(--color-text-secondary); font-weight: 600;">
                Total Bobot:
            </span>
            <span
                style="font-size: 13px; font-weight: 800; padding: 4px 14px; border-radius: 999px; background-color: {{ $isExact100 ? 'var(--color-secondary-pale)' : 'var(--color-error-light)' }}; color: {{ $isExact100 ? 'var(--color-success-dark)' : 'var(--color-error)' }}; border: 1px solid {{ $isExact100 ? 'var(--color-secondary-light)' : '#FECACA' }};"
            >
                {{ $totalSumPct }}%
            </span>
            <button
                wire:click="saveSawWeights"
                class="btn btn-primary btn-sm"
                style="height: 36px;"
            >
                Simpan Bobot Baru
            </button>
        </div>
    </div>

    <!-- Formulas Banner -->
    <div
        style="padding: 16px 20px; background-color: #EFF6FF; border: 1px solid #BFDBFE; border-radius: 16px; font-size: 12px; color: #1E3A8A; display: flex; flex-direction: column; gap: 4px;"
    >
        <div style="display: flex; align-items: center; gap: 6px; font-weight: 700;">
            <i data-lucide="info" style="width: 15px; height: 15px;"></i>
            <span>Formula Normalisasi Matriks Keputusan SAW:</span>
        </div>
        <div style="font-family: monospace; background: rgba(255, 255, 255, 0.7); padding: 6px 12px; border-radius: 8px; margin-top: 4px; display: inline-block;">
            r_ij = (x_ij / Max(x_ij)) [Benefit Criteria] &nbsp;|&nbsp; Nilai Akhir V_i = ∑ (w_j * r_ij)
        </div>
    </div>

    <!-- Presets Bar -->
    <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 10px; background: #FFFFFF; padding: 14px 18px; border-radius: 16px; border: 1.5px solid #BFDBFE;">
        <div style="display: flex; align-items: center; gap: 8px;">
            <i data-lucide="sparkles" style="width: 16px; height: 16px; color: var(--color-primary);"></i>
            <span style="font-size: 13px; font-weight: 800; color: var(--color-text-primary);">Preset Bobot Siap Pakai:</span>
        </div>
        <div style="display: flex; align-items: center; gap: 8px; flex-wrap: wrap;">
            <button
                type="button"
                wire:click="setSawPreset('standar')"
                class="btn btn-sm btn-outline"
                style="font-size: 11.5px; font-weight: 700; border-radius: 999px;"
            >
                Standar Berimbang (30-20-15-15-10-10)
            </button>
            <button
                type="button"
                wire:click="setSawPreset('akademik')"
                class="btn btn-sm btn-outline"
                style="font-size: 11.5px; font-weight: 700; border-radius: 999px;"
            >
                Fokus Akademik & IPK
            </button>
            <button
                type="button"
                wire:click="setSawPreset('pengalaman')"
                class="btn btn-sm btn-outline"
                style="font-size: 11.5px; font-weight: 700; border-radius: 999px;"
            >
                Fokus Portofolio & Pengalaman
            </button>
            <button
                type="button"
                wire:click="setSawPreset('teknis')"
                class="btn btn-sm btn-outline"
                style="font-size: 11.5px; font-weight: 700; border-radius: 999px;"
            >
                Fokus Keahlian Teknis (Skill 40%)
            </button>
        </div>
    </div>

    <!-- 6 Criteria Sliders Grid -->
    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 16px;">
        @php
            $criteriaList = [
                ['key' => 'skill_match', 'code' => 'C1', 'name' => 'Kesesuaian Keahlian (Skill Match)', 'desc' => 'Irisan keahlian mahasiswa dengan keahlian wajib proyek.'],
                ['key' => 'interest_match', 'code' => 'C2', 'name' => 'Kecocokan Minat & Topik', 'desc' => 'Kecocokan topik proyek dengan minat mahasiswa.'],
                ['key' => 'study_program_match', 'code' => 'C3', 'name' => 'Kesesuaian Program Studi', 'desc' => 'Relevansi prodi mahasiswa terhadap target disiplin ilmu.'],
                ['key' => 'availability', 'code' => 'C4', 'name' => 'Ketersediaan Waktu (Komitmen)', 'desc' => 'Tersedia (1.0), Terbatas (0.6), Sibuk (0.2).'],
                ['key' => 'experience', 'code' => 'C5', 'name' => 'Pengalaman & Portofolio', 'desc' => 'Jumlah proyek yang pernah diselesaikan sebelumnya.'],
                ['key' => 'gpa', 'code' => 'C6', 'name' => 'Indeks Prestasi Kumulatif (IPK)', 'desc' => 'Skor IPK dinormalisasi terhadap skala 4.00.'],
            ];
        @endphp

        @foreach($criteriaList as $crit)
            @php
                $val = (float) ($sawWeights[$crit['key']] ?? 0.0);
                $pct = (int) round($val * 100);
            @endphp
            <div class="tm-card" style="padding: 18px 20px;">
                <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 8px;">
                    <div style="display: flex; align-items: center; gap: 8px;">
                        <span style="font-weight: 800; font-size: 11px; background: var(--color-primary-pale); color: var(--color-primary); padding: 2px 7px; border-radius: 6px;">
                            {{ $crit['code'] }}
                        </span>
                        <h4 style="font-size: 13.5px; font-weight: 700; color: var(--color-text-primary);">
                            {{ $crit['name'] }}
                        </h4>
                    </div>
                    <span style="font-size: 14px; font-weight: 900; color: var(--color-primary);">
                        {{ $pct }}%
                    </span>
                </div>

                <p style="font-size: 11.5px; color: var(--color-text-muted); margin-bottom: 12px; line-height: 1.4;">
                    {{ $crit['desc'] }}
                </p>

                <input
                    type="range"
                    min="0"
                    max="100"
                    step="5"
                    wire:model.live="sawWeights.{{ $crit['key'] }}"
                    class="saw-slider"
                />
            </div>
        @endforeach
    </div>

    <!-- Live Testing Sandbox -->
    <div class="tm-card" style="padding: 22px;">
        <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 16px; flex-wrap: wrap; gap: 12px;">
            <div>
                <h3 style="font-size: 15px; font-weight: 800; color: var(--color-text-primary);">
                    Simulasi & Verifikasi Hasil Perangkingan SAW
                </h3>
                <p style="font-size: 12px; color: var(--color-text-muted); margin-top: 2px;">
                    Evaluasi urutan rekomendasi mahasiswa secara dinamis berdasarkan bobot slider di atas.
                </p>
            </div>

            <!-- Project Selector Dropdown -->
            <div style="display: flex; align-items: center; gap: 8px;">
                <span style="font-size: 12px; font-weight: 600; color: var(--color-text-secondary);">Proyek Target:</span>
                <select
                    wire:model.live="selectedSawProjectId"
                    class="input-field"
                    style="width: auto; min-width: 260px; height: 36px; font-size: 12.5px;"
                >
                    @foreach($allProjects as $p)
                        <option value="{{ $p->id }}">{{ $p->title }} ({{ $p->category }})</option>
                    @endforeach
                </select>
            </div>
        </div>

        <div class="admin-table-container">
            <table class="admin-table">
                <thead>
                    <tr>
                        <th style="width: 50px;">Rank</th>
                        <th>Mahasiswa</th>
                        <th>Prodi & IPK</th>
                        <th>Keahlian Cocok</th>
                        <th>Rincian Kontribusi Kriteria (C1 - C6)</th>
                        <th style="text-align: right;">Skor Akhir (V_i)</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($sawRankResults as $idx => $r)
                        @php $rank = $idx + 1; @endphp
                        <tr>
                            <td>
                                <span
                                    style="width: 28px; height: 28px; border-radius: 8px; display: flex; align-items: center; justify-content: center; font-weight: 900; font-size: 12px; background-color: {{ $rank === 1 ? 'var(--color-primary)' : 'var(--color-surface-variant)' }}; color: {{ $rank === 1 ? '#FFFFFF' : 'var(--color-text-primary)' }};"
                                >
                                    #{{ $rank }}
                                </span>
                            </td>
                            <td>
                                <div style="font-weight: 800; font-size: 13px; color: var(--color-text-primary);">
                                    {{ $r['student']->name }}
                                </div>
                                <div style="font-size: 11px; color: var(--color-text-muted);">
                                    {{ $r['student']->nim }}
                                </div>
                            </td>
                            <td>
                                <div style="font-size: 12.5px; font-weight: 600; color: var(--color-text-primary);">
                                    {{ $r['student']->prodi }}
                                </div>
                                <div style="font-size: 11px; color: var(--color-text-muted);">
                                    IPK: {{ number_format($r['student']->gpa, 2) }}
                                </div>
                            </td>
                            <td>
                                <div style="display: flex; flex-wrap: wrap; gap: 4px;">
                                    @foreach(array_slice($r['matchedSkills'], 0, 2) as $ms)
                                        <span class="badge badge-success" style="font-size: 10px; padding: 2px 6px;">
                                            {{ $ms }}
                                        </span>
                                    @endforeach
                                    @if(count($r['matchedSkills']) > 2)
                                        <span style="font-size: 10px; color: var(--color-text-muted);">
                                            +{{ count($r['matchedSkills']) - 2 }}
                                        </span>
                                    @endif
                                </div>
                            </td>
                            <td>
                                <div style="display: flex; gap: 6px; font-size: 10.5px; font-family: monospace;">
                                    <span title="C1: Skill">C1: {{ number_format($r['normalizedValues']['skill_match'] ?? 0, 2) }}</span>
                                    <span title="C2: Minat">C2: {{ number_format($r['normalizedValues']['interest_match'] ?? 0, 2) }}</span>
                                    <span title="C3: Prodi">C3: {{ number_format($r['normalizedValues']['study_program_match'] ?? 0, 2) }}</span>
                                    <span title="C4: Waktu">C4: {{ number_format($r['normalizedValues']['availability'] ?? 0, 2) }}</span>
                                    <span title="C5: Portofolio">C5: {{ number_format($r['normalizedValues']['experience'] ?? 0, 2) }}</span>
                                    <span title="C6: IPK">C6: {{ number_format($r['normalizedValues']['gpa'] ?? 0, 2) }}</span>
                                </div>
                            </td>
                            <td style="text-align: right;">
                                <div style="font-size: 14px; font-weight: 900; color: var(--color-primary);">
                                    {{ number_format($r['score'], 4) }}
                                </div>
                                <div style="font-size: 10.5px; font-weight: 700; color: var(--color-success);">
                                    {{ $r['matchPercentage'] }}% Match
                                </div>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="6" style="text-align: center; padding: 24px; color: var(--color-text-muted);">
                                Tidak ada data perankingan.
                            </td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
</div>
