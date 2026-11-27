<div style="display: flex; flex-direction: column; gap: 20px;">
    <!-- Header -->
    <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 12px;">
        <div>
            <h2 style="font-size: 20px; font-weight: 900; color: var(--color-text-primary); letter-spacing: -0.3px;">
                Basis Data Mahasiswa
            </h2>
            <p style="font-size: 12.5px; color: var(--color-text-secondary); margin-top: 2px;">
                Daftar mahasiswa terdaftar, indeks prestasi, status tim, dan sinkronisasi SIAKAD.
            </p>
        </div>

        <div style="display: flex; align-items: center; gap: 10px;">
            <select
                wire:model.live="prodiFilter"
                class="input-field"
                style="width: auto; min-width: 190px; height: 38px; font-size: 12.5px;"
            >
                <option value="all">Semua Program Studi</option>
                <option value="Teknik Informatika">Teknik Informatika</option>
                <option value="Sistem Informasi">Sistem Informasi</option>
                <option value="Teknik Komputer">Teknik Komputer</option>
                <option value="Desain Komunikasi Visual">Desain Komunikasi Visual</option>
                <option value="Teknik Elektronika">Teknik Elektronika</option>
            </select>

            <button
                wire:click="simulateSiakadSync"
                class="btn btn-primary btn-sm"
                style="height: 38px;"
            >
                <i data-lucide="refresh-cw" style="width: 14px; height: 14px;"></i>
                <span>Sinkronkan SIAKAD</span>
            </button>
        </div>
    </div>

    <!-- Table -->
    <div class="admin-table-container">
        <table class="admin-table">
            <thead>
                <tr>
                    <th>Nama & NIM Mahasiswa</th>
                    <th>Program Studi</th>
                    <th>IPK</th>
                    <th>Keahlian Utama</th>
                    <th>Status Tim</th>
                    <th style="text-align: right;">Aksi</th>
                </tr>
            </thead>
            <tbody>
                @forelse($students as $s)
                    @php
                        $statusClass = match($s->status_team) {
                            'Ketua Tim' => 'badge-primary',
                            'Anggota Tim' => 'badge-success',
                            default => 'badge-warning',
                        };
                    @endphp
                    <tr>
                        <!-- Avatar, Name & NIM -->
                        <td>
                            <div style="display: flex; align-items: center; gap: 12px;">
                                @if($s->avatar)
                                    <img
                                        src="{{ $s->avatar }}"
                                        alt="{{ $s->name }}"
                                        style="width: 38px; height: 38px; border-radius: 50%; object-fit: cover; border: 1px solid var(--color-border);"
                                    />
                                @else
                                    <div style="width: 38px; height: 38px; border-radius: 50%; background: linear-gradient(135deg, #3B82F6 0%, #1D4ED8 100%); color: #FFFFFF; display: flex; align-items: center; justify-content: center; font-weight: 800; font-size: 13px;">
                                        {{ collect(explode(' ', $s->name))->map(fn($w) => $w[0] ?? '')->take(2)->join('') }}
                                    </div>
                                @endif
                                <div>
                                    <p wire:click="openStudentDetailModal('{{ $s->id }}')" style="font-size: 13.5px; font-weight: 700; color: var(--color-text-primary); cursor: pointer;">
                                        {{ $s->name }}
                                    </p>
                                    <p style="font-size: 11px; color: var(--color-text-muted);">
                                        NIM: {{ $s->nim }} • {{ $s->email }}
                                    </p>
                                </div>
                            </div>
                        </td>

                        <!-- Prodi & Angkatan -->
                        <td>
                            <span style="font-weight: 700; font-size: 13px; color: var(--color-text-primary);">
                                {{ $s->prodi }}
                            </span>
                            <div style="font-size: 11px; color: var(--color-text-muted);">
                                Angkatan {{ $s->cohort }}
                            </div>
                        </td>

                        <!-- IPK -->
                        <td>
                            <span class="badge {{ $s->gpa >= 3.5 ? 'badge-success' : 'badge-primary' }}" style="font-size: 11.5px; font-weight: 800;">
                                {{ number_format($s->gpa, 2) }}
                            </span>
                        </td>

                        <!-- Skills -->
                        <td style="max-width: 260px;">
                            <div style="display: flex; flex-wrap: wrap; gap: 4px;">
                                @foreach(array_slice($s->skills ?? [], 0, 3) as $sk)
                                    <span style="font-size: 11px; background-color: var(--color-surface-variant); padding: 2px 7px; border-radius: 6px; border: 1px solid var(--color-border); color: var(--color-text-secondary);">
                                        {{ $sk }}
                                    </span>
                                @endforeach
                            </div>
                        </td>

                        <!-- Status Tim -->
                        <td>
                            <span class="badge {{ $statusClass }}" style="font-size: 11px;">
                                {{ $s->status_team }}
                            </span>
                            @if($s->active_project_id)
                                <div style="font-size: 10.5px; color: var(--color-text-muted); margin-top: 2px;">
                                    Proyek: {{ $s->active_project_id }}
                                </div>
                            @endif
                        </td>

                        <!-- Aksi -->
                        <td style="text-align: right;">
                            <button
                                wire:click="openStudentDetailModal('{{ $s->id }}')"
                                class="btn btn-sm btn-outline"
                                style="padding: 6px 12px;"
                            >
                                <span>Lihat Profil</span>
                            </button>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="6" style="text-align: center; padding: 36px; color: var(--color-text-muted);">
                            Tidak ada mahasiswa yang sesuai dengan filter.
                        </td>
                    </tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>
