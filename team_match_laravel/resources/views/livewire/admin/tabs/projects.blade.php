<div style="display: flex; flex-direction: column; gap: 20px;">
    <!-- Page Header & Filter Tabs -->
    <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 12px;">
        <div>
            <h2 style="font-size: 20px; font-weight: 900; color: var(--color-text-primary); letter-spacing: -0.3px;">
                Manajemen & Moderasi Proyek
            </h2>
            <p style="font-size: 12.5px; color: var(--color-text-secondary); margin-top: 2px;">
                Kelola lowongan proyek mahasiswa, validasi pamflet/poster, dan intervensi anggota.
            </p>
        </div>

        <div style="display: flex; align-items: center; gap: 8px; flex-wrap: wrap;">
            <button
                wire:click="$set('statusFilter', 'all')"
                class="btn btn-sm {{ $statusFilter === 'all' ? 'btn-primary' : 'btn-outline' }}"
            >
                Semua
            </button>
            <button
                wire:click="$set('statusFilter', 'pending')"
                class="btn btn-sm"
                style="background-color: {{ $statusFilter === 'pending' ? '#D97706' : '#FEF3C7' }}; color: {{ $statusFilter === 'pending' ? '#FFFFFF' : '#92400E' }}; border: 1px solid #FDE68A;"
            >
                Menunggu Approval
                @php $pendingCount = \App\Models\Project::where('status', 'pending')->count(); @endphp
                @if($pendingCount > 0)
                    <span style="background-color: {{ $statusFilter === 'pending' ? '#FFFFFF' : '#D97706' }}; color: {{ $statusFilter === 'pending' ? '#D97706' : '#FFFFFF' }}; border-radius: 50%; width: 18px; height: 18px; display: inline-flex; align-items: center; justify-content: center; font-size: 10px; font-weight: 800; margin-left: 4px;">
                        {{ $pendingCount }}
                    </span>
                @endif
            </button>
            <button
                wire:click="$set('statusFilter', 'open')"
                class="btn btn-sm {{ $statusFilter === 'open' ? 'btn-primary' : 'btn-outline' }}"
            >
                Aktif
            </button>
            <button
                wire:click="$set('statusFilter', 'completed')"
                class="btn btn-sm"
                style="background-color: {{ $statusFilter === 'completed' ? 'var(--color-info)' : 'var(--color-info-light)' }}; color: {{ $statusFilter === 'completed' ? '#FFFFFF' : '#0369A1' }}; border-color: #BAE6FD;"
            >
                Selesai
            </button>
        </div>
    </div>

    <!-- Projects Table Container -->
    <div class="admin-table-container">
        <table class="admin-table">
            <thead>
                <tr>
                    <th style="width: 64px;">Pamflet</th>
                    <th>Judul Proyek & Kategori</th>
                    <th>Ketua Tim & Prodi</th>
                    <th>Kuota Anggota</th>
                    <th>Status</th>
                    <th style="text-align: right;">Aksi Tindak Lanjut</th>
                </tr>
            </thead>
            <tbody>
                @forelse($projects as $p)
                    @php
                        $missingMembers = max(0, $p->member_slots - $p->filled_slots);
                        $statusBadgeClass = match($p->status) {
                            'approved', 'open' => 'badge-success',
                            'pending' => 'badge-warning',
                            'completed' => 'badge-sky',
                            default => 'badge-danger',
                        };
                    @endphp
                    <tr>
                        <!-- Pamflet Thumbnail -->
                        <td>
                            @if($p->poster_url)
                                <div wire:click="openPosterModal('{{ $p->poster_url }}', '{{ $p->title }}')" style="width: 44px; height: 44px; border-radius: 10px; overflow: hidden; border: 1px solid #BFDBFE; cursor: pointer; flex-shrink: 0;" title="Klik untuk perbesar poster">
                                    <img src="{{ $p->poster_url }}" alt="{{ $p->title }}" style="width: 100%; height: 100%; object-fit: cover;" />
                                </div>
                            @else
                                <div style="width: 44px; height: 44px; border-radius: 10px; background-color: #F1F5F9; border: 1px solid var(--color-border); display: flex; align-items: center; justify-content: center; color: var(--color-text-muted);">
                                    <i data-lucide="image-off" style="width: 18px; height: 18px;"></i>
                                </div>
                            @endif
                        </td>

                        <!-- Judul & Kategori -->
                        <td style="max-width: 320px;">
                            <div wire:click="openProjectDetailModal('{{ $p->id }}')" style="font-weight: 800; font-size: 13.5px; color: var(--color-text-primary); cursor: pointer; line-height: 1.35; margin-bottom: 3px;">
                                {{ $p->title }}
                            </div>
                            <div style="display: flex; align-items: center; gap: 6px;">
                                <span class="badge badge-primary" style="font-size: 10.5px; padding: 2px 7px;">
                                    {{ $p->category }}
                                </span>
                                <span style="font-size: 11px; color: var(--color-text-muted);">
                                    ID: {{ $p->id }}
                                </span>
                            </div>
                        </td>

                        <!-- Ketua Tim -->
                        <td>
                            <div style="font-weight: 700; font-size: 13px; color: var(--color-text-primary);">
                                {{ $p->owner_name }}
                            </div>
                            <div style="font-size: 11.5px; color: var(--color-text-muted);">
                                {{ $p->prodi }}
                            </div>
                        </td>

                        <!-- Kuota -->
                        <td>
                            <div style="display: flex; align-items: center; gap: 8px;">
                                <span style="font-weight: 800; font-size: 13px; color: {{ $missingMembers > 0 ? '#D97706' : 'var(--color-success)' }};">
                                    {{ $p->filled_slots }}/{{ $p->member_slots }}
                                </span>
                                @if($missingMembers > 0)
                                    <span style="font-size: 10.5px; font-weight: 700; color: #D97706; background-color: #FEF3C7; padding: 1px 6px; border-radius: 4px;">
                                        Kurang {{ $missingMembers }}
                                    </span>
                                @endif
                            </div>
                            <div style="width: 80px; height: 4px; background: #F1F5F9; border-radius: 2px; overflow: hidden; margin-top: 4px;">
                                <div style="width: {{ ($p->filled_slots / $p->member_slots) * 100 }}%; height: 100%; background: {{ $missingMembers > 0 ? '#D97706' : 'var(--color-success)' }};"></div>
                            </div>
                        </td>

                        <!-- Status -->
                        <td>
                            <span class="badge {{ $statusBadgeClass }}" style="font-size: 11px;">
                                {{ $p->status === 'pending' ? 'Menunggu Approval' : ($p->status === 'approved' || $p->status === 'open' ? 'Aktif' : ucfirst($p->status)) }}
                            </span>
                        </td>

                        <!-- Aksi Tindak Lanjut -->
                        <td style="text-align: right;">
                            <div style="display: inline-flex; align-items: center; gap: 6px;">
                                <!-- Review Button -->
                                <button
                                    wire:click="openProjectDetailModal('{{ $p->id }}')"
                                    class="btn btn-sm btn-outline"
                                    title="Tinjau Detail Proyek"
                                    style="padding: 6px 10px;"
                                >
                                    <i data-lucide="eye" style="width: 14px; height: 14px;"></i>
                                </button>

                                @if($p->status === 'pending')
                                    <!-- ACC Button -->
                                    <button
                                        wire:click="approveProject('{{ $p->id }}')"
                                        class="btn btn-sm btn-success"
                                        title="Setujui Proposal (ACC)"
                                        style="padding: 6px 12px;"
                                    >
                                        <i data-lucide="check" style="width: 14px; height: 14px;"></i>
                                        <span>ACC</span>
                                    </button>

                                    <!-- Tolak Button -->
                                    <button
                                        wire:click="rejectProject('{{ $p->id }}')"
                                        class="btn btn-sm btn-danger"
                                        title="Tolak Proposal"
                                        style="padding: 6px 10px;"
                                    >
                                        <i data-lucide="x" style="width: 14px; height: 14px;"></i>
                                    </button>
                                @endif

                                @if($missingMembers > 0 && $p->status !== 'rejected')
                                    <!-- Intervensi Button -->
                                    <button
                                        wire:click="openInterventionModal('{{ $p->id }}')"
                                        class="btn btn-sm btn-primary"
                                        title="Intervensi: Masukkan Mahasiswa ke Tim Ini"
                                        style="padding: 6px 12px;"
                                    >
                                        <i data-lucide="user-plus" style="width: 14px; height: 14px;"></i>
                                        <span>Intervensi</span>
                                    </button>
                                @endif

                                <!-- Take Down Button -->
                                <button
                                    wire:click="openTakeDownModal('{{ $p->id }}')"
                                    class="btn btn-sm btn-outline"
                                    title="Take Down Proyek (Pelanggaran / Judol)"
                                    style="color: var(--color-error); border-color: #FECACA; padding: 6px 10px;"
                                >
                                    <i data-lucide="trash-2" style="width: 14px; height: 14px;"></i>
                                </button>
                            </div>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="6" style="text-align: center; padding: 48px; color: var(--color-text-muted);">
                            <i data-lucide="folder-search" style="width: 40px; height: 40px; margin: 0 auto 8px; opacity: 0.4;"></i>
                            <p style="font-size: 13.5px; font-weight: 600;">Tidak ada data proyek yang cocok.</p>
                        </td>
                    </tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>
