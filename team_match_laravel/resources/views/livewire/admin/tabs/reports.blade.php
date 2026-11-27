@php
    $projects = \App\Models\Project::with('members')->get();
    $totalTeams = $projects->count();
    $completedTeams = $projects->where('status', 'completed')->count();
    $activeTeams = $projects->whereIn('status', ['approved', 'open'])->count();
    $totalStudents = \App\Models\Student::count();
    $assignedStudents = 0;
    $studentParticipationRate = $totalStudents > 0 ? round(($assignedStudents / $totalStudents) * 100) : 0;
@endphp

<div style="display: flex; flex-direction: column; gap: 20px;">
    <!-- Header -->
    <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 12px;">
        <div>
            <h2 style="font-size: 20px; font-weight: 900; color: var(--color-text-primary); letter-spacing: -0.3px;">
                Laporan Evaluasi & Capaian IKU
            </h2>
            <p style="font-size: 12.5px; color: var(--color-text-secondary); margin-top: 2px;">
                Rekapitulasi ketercapaian Indikator Kinerja Utama (IKU 2 & 7) mata kuliah berbasis proyek.
            </p>
        </div>

        <div style="display: flex; align-items: center; gap: 10px;">
            <button
                wire:click="exportCsvReport"
                class="btn btn-outline btn-sm"
                style="height: 38px;"
            >
                <i data-lucide="download" style="width: 14px; height: 14px;"></i>
                <span>Unduh Berkas CSV</span>
            </button>

            <button
                onclick="window.print()"
                class="btn btn-primary btn-sm"
                style="height: 38px;"
            >
                <i data-lucide="printer" style="width: 14px; height: 14px;"></i>
                <span>Cetak Lembar Laporan</span>
            </button>
        </div>
    </div>

    <!-- IKU Metrics Row -->
    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(260px, 1fr)); gap: 16px;">
        <div class="tm-card" style="padding: 20px;">
            <span style="font-size: 11px; font-weight: 800; text-transform: uppercase; color: var(--color-text-muted);">
                IKU 2: Mahasiswa Berkegiatan di Luar / Kolaboratif
            </span>
            <div style="font-size: 26px; font-weight: 900; color: var(--color-primary); margin-top: 6px;">
                {{ $studentParticipationRate }}%
            </div>
            <p style="font-size: 11.5px; color: var(--color-text-secondary); margin-top: 4px;">
                {{ $assignedStudents }} dari {{ $totalStudents }} Mahasiswa memiliki tim
            </p>
        </div>

        <div class="tm-card" style="padding: 20px;">
            <span style="font-size: 11px; font-weight: 800; text-transform: uppercase; color: var(--color-text-muted);">
                IKU 7: Kelas Kolaboratif & Partisipatif
            </span>
            <div style="font-size: 26px; font-weight: 900; color: var(--color-success); margin-top: 6px;">
                {{ $totalTeams }} Kelompok
            </div>
            <p style="font-size: 11.5px; color: var(--color-text-secondary); margin-top: 4px;">
                {{ $activeTeams }} Aktif Berjalan, {{ $completedTeams }} Selesai
            </p>
        </div>
    </div>

    <!-- Table Evaluasi -->
    <div class="admin-table-container">
        <table class="admin-table">
            <thead>
                <tr>
                    <th>Kode Proyek</th>
                    <th>Judul Proyek</th>
                    <th>Inisiator / Ketua</th>
                    <th>Prodi</th>
                    <th>Keterisian Anggota</th>
                    <th>Status Kelompok</th>
                </tr>
            </thead>
            <tbody>
                @foreach($projects as $p)
                    <tr>
                        <td style="font-family: monospace; font-weight: 700; color: var(--color-primary);">
                            {{ $p->id }}
                        </td>
                        <td style="font-weight: 700; color: var(--color-text-primary);">
                            {{ $p->title }}
                            <div style="font-size: 11px; color: var(--color-text-muted); font-weight: normal;">
                                Kategori: {{ $p->category }}
                            </div>
                        </td>
                        <td>
                            {{ $p->owner_name }}
                        </td>
                        <td>
                            {{ $p->prodi }}
                        </td>
                        <td>
                            <span style="font-weight: 800;">{{ $p->filled_slots }}/{{ $p->member_slots }}</span>
                            <span style="font-size: 11px; color: var(--color-text-muted); margin-left: 4px;">
                                ({{ round(($p->filled_slots / $p->member_slots) * 100) }}%)
                            </span>
                        </td>
                        <td>
                            <span class="badge {{ $p->status === 'completed' ? 'badge-sky' : ($p->status === 'approved' ? 'badge-success' : 'badge-warning') }}">
                                {{ ucfirst($p->status) }}
                            </span>
                        </td>
                    </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</div>
