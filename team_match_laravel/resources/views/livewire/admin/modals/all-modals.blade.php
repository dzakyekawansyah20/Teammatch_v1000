<!-- 1. Project Detail Modal -->
@if($selectedProjectId)
    @php
        $selectedProj = \App\Models\Project::with('members')->find($selectedProjectId);
    @endphp
    @if($selectedProj)
        <div class="modal-overlay" wire:click.self="closeAllModals">
            <div class="modal-content" style="max-width: 680px; padding: 26px;">
                <div style="display: flex; align-items: flex-start; justify-content: space-between; margin-bottom: 18px;">
                    <div>
                        <div style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px;">
                            <span class="badge badge-sky">{{ $selectedProj->category }}</span>
                            <span class="badge {{ $selectedProj->status === 'pending' ? 'badge-warning' : 'badge-success' }}">
                                {{ $selectedProj->status === 'pending' ? 'Menunggu Approval' : ucfirst($selectedProj->status) }}
                            </span>
                        </div>
                        <h2 style="font-size: 19px; font-weight: 900; color: var(--color-text-primary);">
                            {{ $selectedProj->title }}
                        </h2>
                        <p style="font-size: 12px; color: var(--color-text-muted); margin-top: 2px;">
                            Inisiator: <strong>{{ $selectedProj->owner_name }}</strong> ({{ $selectedProj->prodi }})
                        </p>
                    </div>
                    <button wire:click="closeAllModals" class="btn-icon" style="width: 32px; height: 32px;">
                        <i data-lucide="x" style="width: 16px; height: 16px;"></i>
                    </button>
                </div>

                @if($selectedProj->poster_url)
                    <div style="margin-bottom: 18px; border-radius: 14px; overflow: hidden; border: 1px solid var(--color-border); max-height: 240px;">
                        <img src="{{ $selectedProj->poster_url }}" alt="Poster" style="width: 100%; height: 100%; object-fit: cover;" />
                    </div>
                @endif

                <div style="margin-bottom: 18px;">
                    <h4 style="font-size: 13.5px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 6px;">
                        Deskripsi Proyek
                    </h4>
                    <p style="font-size: 13px; color: var(--color-text-secondary); line-height: 1.5;">
                        {{ $selectedProj->description }}
                    </p>
                </div>

                <!-- Anggota Tim -->
                <div style="margin-bottom: 22px;">
                    <h4 style="font-size: 13.5px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 8px;">
                        Susunan Anggota Tim ({{ $selectedProj->filled_slots }}/{{ $selectedProj->member_slots }})
                    </h4>
                    <div style="display: flex; flex-direction: column; gap: 8px;">
                        @foreach($selectedProj->members as $m)
                            <div style="display: flex; align-items: center; justify-content: space-between; padding: 10px 14px; background: var(--color-surface-variant); border-radius: 10px; border: 1px solid var(--color-border);">
                                <div style="display: flex; align-items: center; gap: 10px;">
                                    <div style="width: 28px; height: 28px; border-radius: 50%; background: var(--color-primary); color: #FFF; display: flex; align-items: center; justify-content: center; font-size: 11px; font-weight: 800;">
                                        {{ $m->name[0] ?? 'M' }}
                                    </div>
                                    <span style="font-size: 13px; font-weight: 700; color: var(--color-text-primary);">
                                        {{ $m->name }}
                                    </span>
                                </div>
                                <div style="display: flex; align-items: center; gap: 8px;">
                                    <span class="badge badge-primary" style="font-size: 11px;">
                                        {{ $m->role }}
                                    </span>
                                    @if($m->student_id !== $selectedProj->owner_id)
                                        <button
                                            type="button"
                                            wire:click="removeProjectMember({{ $m->id }})"
                                            onclick="confirm('Keluarkan anggota ini dari tim?') || event.stopImmediatePropagation()"
                                            class="btn-icon"
                                            title="Keluarkan anggota dari tim"
                                            style="width: 26px; height: 26px; color: var(--color-error); border: none;"
                                        >
                                            <i data-lucide="trash-2" style="width: 14px; height: 14px;"></i>
                                        </button>
                                    @endif
                                </div>
                            </div>
                        @endforeach
                    </div>
                </div>

                <!-- Modal Actions -->
                <div style="display: flex; align-items: center; justify-content: space-between; border-top: 1px solid var(--color-border); padding-top: 16px;">
                    <button wire:click="openTakeDownModal('{{ $selectedProj->id }}')" class="btn btn-sm btn-outline" style="color: var(--color-error); border-color: #FECACA;">
                        <i data-lucide="alert-triangle" style="width: 14px; height: 14px;"></i>
                        <span>Take Down</span>
                    </button>

                    <div style="display: flex; align-items: center; gap: 8px;">
                        @if($selectedProj->status === 'pending')
                            <button wire:click="rejectProject('{{ $selectedProj->id }}')" class="btn btn-sm btn-danger">
                                Tolak Proposal
                            </button>
                            <button wire:click="approveProject('{{ $selectedProj->id }}')" class="btn btn-sm btn-success">
                                Setujui Proposal (ACC)
                            </button>
                        @endif
                        <button wire:click="closeAllModals" class="btn btn-sm btn-outline">
                            Tutup
                        </button>
                    </div>
                </div>
            </div>
        </div>
    @endif
@endif

<!-- 2. Take Down Project Modal -->
@if($takedownProjectId)
    <div class="modal-overlay" wire:click.self="closeAllModals">
        <div class="modal-content" style="max-width: 520px; padding: 24px;">
            <div style="display: flex; align-items: center; gap: 10px; margin-bottom: 14px; color: var(--color-error);">
                <i data-lucide="alert-triangle" style="width: 24px; height: 24px;"></i>
                <h3 style="font-size: 17px; font-weight: 800; color: var(--color-text-primary);">
                    Konfirmasi Penurunan Paksa (Take Down)
                </h3>
            </div>

            <p style="font-size: 13px; color: var(--color-text-secondary); margin-bottom: 14px;">
                Proyek ini akan segera dihapus dari platform. Seluruh mahasiswa yang tergabung akan dikembalikan ke status <strong>"Belum Ada Tim"</strong>.
            </p>

            <div style="margin-bottom: 18px;">
                <label style="font-size: 12px; font-weight: 700; color: var(--color-text-primary); display: block; margin-bottom: 6px;">
                    Alasan Pelanggaran:
                </label>
                <select wire:model="takedownReason" class="input-field" style="height: 40px; font-size: 13px;">
                    <option value="Pelanggaran Ketentuan Proyek & Judol">Promosi Judi Online / Judol / Konten Terlarang</option>
                    <option value="Proyek Fiktif Tanpa Bimbingan Dosen">Proyek Fiktif / Tidak Ada Kaitan Akademik</option>
                    <option value="Plagiarisme Proposal">Plagiarisme / Duplikasi Proposal Lain</option>
                    <option value="Ketua Tim Tidak Aktif">Ketua Tim Tidak Aktif / Mengundurkan Diri</option>
                    <option value="Lainnya">Alasan Lainnya</option>
                </select>
            </div>

            <div style="display: flex; justify-content: flex-end; gap: 10px;">
                <button wire:click="closeAllModals" class="btn btn-sm btn-outline">
                    Batal
                </button>
                <button wire:click="submitTakeDown" class="btn btn-sm btn-danger">
                    Eksekusi Take Down
                </button>
            </div>
        </div>
    </div>
@endif

<!-- 3. Intervention Modal -->
@if($interventionProjectId)
    @php
        $targetProject = \App\Models\Project::find($interventionProjectId);
        $unassignedList = \App\Models\Student::where('status_team', 'Belum Ada Tim')->get();
    @endphp
    <div class="modal-overlay" wire:click.self="closeAllModals">
        <div class="modal-content" style="max-width: 520px; padding: 24px;">
            <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 14px;">
                <h3 style="font-size: 17px; font-weight: 800; color: var(--color-text-primary);">
                    Intervensi Koordinator: Pasangkan Mahasiswa
                </h3>
                <button wire:click="closeAllModals" class="btn-icon" style="width: 30px; height: 30px;">
                    <i data-lucide="x" style="width: 15px; height: 15px;"></i>
                </button>
            </div>

            <p style="font-size: 12.5px; color: var(--color-text-secondary); margin-bottom: 16px;">
                Target Proyek: <strong>{{ $targetProject->title ?? '' }}</strong>
            </p>

            <div style="margin-bottom: 14px;">
                <label style="font-size: 12px; font-weight: 700; color: var(--color-text-primary); display: block; margin-bottom: 6px;">
                    Pilih Mahasiswa (Belum Ada Tim):
                </label>
                <select wire:model="interventionStudentId" class="input-field" style="height: 40px; font-size: 13px;">
                    @foreach($unassignedList as $stu)
                        <option value="{{ $stu->id }}">{{ $stu->name }} (NIM: {{ $stu->nim }} - {{ $stu->prodi }})</option>
                    @endforeach
                </select>
            </div>

            <div style="margin-bottom: 20px;">
                <label style="font-size: 12px; font-weight: 700; color: var(--color-text-primary); display: block; margin-bottom: 6px;">
                    Peran / Posisi dalam Tim:
                </label>
                <input type="text" wire:model="interventionRole" placeholder="Contoh: Frontend Developer, IoT Engineer..." class="input-field" style="height: 40px; font-size: 13px;" />
            </div>

            <div style="display: flex; justify-content: flex-end; gap: 10px;">
                <button wire:click="closeAllModals" class="btn btn-sm btn-outline">
                    Batal
                </button>
                <button wire:click="submitIntervention" class="btn btn-sm btn-primary">
                    Pasangkan Sekarang
                </button>
            </div>
        </div>
    </div>
@endif

<!-- 4. Student Detail Modal -->
@if($selectedStudentId)
    @php
        $stu = \App\Models\Student::find($selectedStudentId);
    @endphp
    @if($stu)
        <div class="modal-overlay" wire:click.self="closeAllModals">
            <div class="modal-content" style="max-width: 520px; padding: 26px;">
                <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 18px;">
                    <div style="display: flex; align-items: center; gap: 14px;">
                        @if($stu->avatar)
                            <img src="{{ $stu->avatar }}" alt="{{ $stu->name }}" style="width: 54px; height: 54px; border-radius: 50%; object-fit: cover; border: 2px solid var(--color-primary);" />
                        @else
                            <div style="width: 54px; height: 54px; border-radius: 50%; background: linear-gradient(135deg, #3B82F6 0%, #1D4ED8 100%); color: #FFFFFF; display: flex; align-items: center; justify-content: center; font-weight: 800; font-size: 16px; border: 2px solid var(--color-primary);">
                                {{ collect(explode(' ', $stu->name))->map(fn($w) => $w[0] ?? '')->take(2)->join('') }}
                            </div>
                        @endif
                        <div>
                            <h3 style="font-size: 17px; font-weight: 900; color: var(--color-text-primary);">
                                {{ $stu->name }}
                            </h3>
                            <p style="font-size: 12px; color: var(--color-text-muted);">
                                NIM: {{ $stu->nim }} • {{ $stu->prodi }}
                            </p>
                        </div>
                    </div>
                    <button wire:click="closeAllModals" class="btn-icon" style="width: 32px; height: 32px;">
                        <i data-lucide="x" style="width: 16px; height: 16px;"></i>
                    </button>
                </div>

                <div style="display: grid; grid-template-columns: repeat(2, 1fr); gap: 12px; margin-bottom: 16px;">
                    <div class="tm-card" style="padding: 12px 14px;">
                        <span style="font-size: 11px; color: var(--color-text-muted);">IPK Kumulatif:</span>
                        <div style="font-size: 18px; font-weight: 900; color: var(--color-primary);">
                            {{ number_format($stu->gpa, 2) }}
                        </div>
                    </div>
                    <div class="tm-card" style="padding: 12px 14px;">
                        <span style="font-size: 11px; color: var(--color-text-muted);">Ketersediaan:</span>
                        <div style="font-size: 14px; font-weight: 800; color: var(--color-success); margin-top: 4px;">
                            {{ $stu->availability }}
                        </div>
                    </div>
                </div>

                @if($stu->bio)
                    <div style="margin-bottom: 16px;">
                        <h5 style="font-size: 12.5px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 4px;">Bio / Deskripsi:</h5>
                        <p style="font-size: 12px; color: var(--color-text-secondary); line-height: 1.5; background: var(--color-bg-secondary, #f8fafc); padding: 10px 12px; border-radius: 8px;">
                            {{ $stu->bio }}
                        </p>
                    </div>
                @endif

                <div style="margin-bottom: 16px;">
                    <h5 style="font-size: 12.5px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 6px;">Keahlian:</h5>
                    <div style="display: flex; flex-wrap: wrap; gap: 6px;">
                        @forelse($stu->skills ?? [] as $sk)
                            <span class="badge badge-primary" style="font-size: 11px;">{{ $sk }}</span>
                        @empty
                            <span style="font-size: 11.5px; color: var(--color-text-muted); font-style: italic;">Belum ada data keahlian</span>
                        @endforelse
                    </div>
                </div>

                <div style="margin-bottom: 16px;">
                    <h5 style="font-size: 12.5px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 6px;">Minat Studi / Topik:</h5>
                    <div style="display: flex; flex-wrap: wrap; gap: 6px;">
                        @forelse($stu->interests ?? [] as $int)
                            <span class="badge badge-sky" style="font-size: 11px;">{{ $int }}</span>
                        @empty
                            <span style="font-size: 11.5px; color: var(--color-text-muted); font-style: italic;">Belum ada data minat</span>
                        @endforelse
                    </div>
                </div>

                @if(!empty($stu->portfolio_items))
                    <div style="margin-bottom: 16px;">
                        <h5 style="font-size: 12.5px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 6px;">Portofolio & Sertifikat:</h5>
                        <div style="display: flex; flex-direction: column; gap: 6px; max-height: 160px; overflow-y: auto;">
                            @foreach($stu->portfolio_items as $porto)
                                @php
                                    $portoUrl = $porto['file_url'] ?? $porto['link'] ?? '';
                                    $portoTitle = $porto['title'] ?? 'Dokumen Portofolio';
                                    $isPdf = str_contains(strtolower($portoUrl), '.pdf') || str_contains(strtolower($porto['file_name'] ?? ''), '.pdf');
                                @endphp
                                <div style="display: flex; align-items: center; justify-content: space-between; padding: 8px 10px; background: var(--color-bg-secondary, #f8fafc); border-radius: 6px; border: 1px solid var(--color-border, #e2e8f0);">
                                    <div style="display: flex; align-items: center; gap: 8px; overflow: hidden;">
                                        <span style="font-size: 11px; padding: 2px 6px; border-radius: 4px; font-weight: 700; background: {{ $isPdf ? '#fee2e2' : '#e0e7ff' }}; color: {{ $isPdf ? '#b91c1c' : '#4338ca' }};">
                                            {{ $isPdf ? 'PDF' : 'LINK' }}
                                        </span>
                                        <span style="font-size: 12px; font-weight: 600; color: var(--color-text-primary); text-overflow: ellipsis; overflow: hidden; white-space: nowrap;">
                                            {{ $portoTitle }}
                                        </span>
                                    </div>
                                    @if($portoUrl)
                                        <a href="{{ $portoUrl }}" target="_blank" rel="noopener noreferrer" class="btn btn-xs btn-outline" style="font-size: 11px; padding: 2px 8px; text-decoration: none; display: inline-flex; align-items: center; gap: 4px;">
                                            Lihat <i data-lucide="external-link" style="width: 12px; height: 12px;"></i>
                                        </a>
                                    @endif
                                </div>
                            @endforeach
                        </div>
                    </div>
                @endif

                @if(!empty($stu->portfolio_links))
                    <div style="margin-bottom: 20px;">
                        <h5 style="font-size: 12.5px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 6px;">Tautan Eksternal / Portofolio:</h5>
                        <div style="display: flex; flex-wrap: wrap; gap: 6px;">
                            @foreach($stu->portfolio_links as $tLink)
                                <a href="{{ $tLink }}" target="_blank" rel="noopener noreferrer" style="font-size: 11px; color: var(--color-primary); text-decoration: underline; word-break: break-all;">
                                    {{ $tLink }}
                                </a>
                            @endforeach
                        </div>
                    </div>
                @endif

                <div style="display: flex; justify-content: flex-end;">
                    <button wire:click="closeAllModals" class="btn btn-sm btn-outline">
                        Tutup
                    </button>
                </div>
            </div>
        </div>
    @endif
@endif

<!-- 5. Competition Detail Modal -->
@if($selectedCompetitionId)
    @php
        $comp = \App\Models\Competition::with('teams')->find($selectedCompetitionId);
    @endphp
    @if($comp)
        <div class="modal-overlay" wire:click.self="closeAllModals">
            <div class="modal-content" style="max-width: 600px; padding: 26px;">
                <div style="display: flex; align-items: flex-start; justify-content: space-between; margin-bottom: 16px;">
                    <div>
                        <span class="badge badge-sky" style="margin-bottom: 6px;">{{ $comp->category }}</span>
                        <h2 style="font-size: 18px; font-weight: 900; color: var(--color-text-primary);">
                            {{ $comp->title }}
                        </h2>
                        <p style="font-size: 12px; color: var(--color-text-muted); margin-top: 2px;">
                            Penyelenggara: {{ $comp->organizer }} • Batas: {{ date('d M Y', strtotime($comp->deadline)) }}
                        </p>
                    </div>
                    <button wire:click="closeAllModals" class="btn-icon" style="width: 32px; height: 32px;">
                        <i data-lucide="x" style="width: 16px; height: 16px;"></i>
                    </button>
                </div>

                @if($comp->poster_url)
                    <div style="height: 180px; border-radius: 14px; overflow: hidden; margin-bottom: 16px;">
                        <img src="{{ $comp->poster_url }}" alt="Poster" style="width: 100%; height: 100%; object-fit: cover;" />
                    </div>
                @endif

                <p style="font-size: 13px; color: var(--color-text-secondary); line-height: 1.5; margin-bottom: 18px;">
                    {{ $comp->description }}
                </p>

                <!-- Delegasi Tim -->
                <div style="margin-bottom: 20px;">
                    <h4 style="font-size: 13.5px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 8px;">
                        Tim Delegasi Kampus Terdaftar ({{ $comp->teams->count() }})
                    </h4>
                    @forelse($comp->teams as $t)
                        <div style="padding: 10px 14px; background: var(--color-surface-variant); border-radius: 10px; margin-bottom: 6px; display: flex; justify-content: space-between; align-items: center;">
                            <div>
                                <strong style="font-size: 13px;">{{ $t->name }}</strong>
                                <div style="font-size: 11px; color: var(--color-text-muted);">Ketua: {{ $t->leader }} ({{ $t->prodi }})</div>
                            </div>
                            <span class="badge badge-success" style="font-size: 10.5px;">Terdaftar</span>
                        </div>
                    @empty
                        <p style="font-size: 12px; color: var(--color-text-muted);">Belum ada tim delegasi terdaftar.</p>
                    @endforelse
                </div>

                <div style="display: flex; justify-content: flex-end;">
                    <button wire:click="closeAllModals" class="btn btn-sm btn-outline">
                        Tutup
                    </button>
                </div>
            </div>
        </div>
    @endif
@endif

<!-- 6. Add Competition Modal -->
@if($isAddCompetitionModalOpen)
    <div class="modal-overlay" wire:click.self="closeAllModals">
        <div class="modal-content" style="max-width: 560px; padding: 24px;">
            <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 16px;">
                <h3 style="font-size: 17px; font-weight: 800; color: var(--color-text-primary);">
                    Tambah Kompetisi Baru
                </h3>
                <button wire:click="closeAllModals" class="btn-icon" style="width: 30px; height: 30px;">
                    <i data-lucide="x" style="width: 15px; height: 15px;"></i>
                </button>
            </div>

            <form wire:submit.prevent="submitAddCompetition" style="display: flex; flex-direction: column; gap: 12px;">
                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 4px;">Nama Kompetisi:</label>
                    <input type="text" wire:model="compTitle" required class="input-field" style="height: 38px;" />
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 10px;">
                    <div>
                        <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 4px;">Kategori:</label>
                        <select wire:model="compCategory" class="input-field" style="height: 38px;">
                            <option value="Software Development">Software Development</option>
                            <option value="IoT & Smart City">IoT & Smart City</option>
                            <option value="UI/UX Design">UI/UX Design</option>
                            <option value="AI & Data Science">AI & Data Science</option>
                            <option value="Bisnis TIK">Bisnis TIK</option>
                        </select>
                    </div>
                    <div>
                        <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 4px;">Batas Pendaftaran:</label>
                        <input type="date" wire:model="compDeadline" required class="input-field" style="height: 38px;" />
                    </div>
                </div>

                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 4px;">Penyelenggara:</label>
                    <input type="text" wire:model="compOrganizer" required class="input-field" style="height: 38px;" />
                </div>

                <div
                    x-data="{
                        handleFile(e) {
                            const file = e.target.files[0];
                            if (file) {
                                if (file.size > 8 * 1024 * 1024) {
                                    alert('Ukuran file maksimal 8MB');
                                    return;
                                }
                                const reader = new FileReader();
                                reader.onload = (ev) => {
                                    $wire.set('compPosterUrl', ev.target.result);
                                };
                                reader.readAsDataURL(file);
                            }
                        }
                    }"
                    style="padding: 12px; background: var(--color-surface-variant); border-radius: 12px; border: 1px solid var(--color-border); display: flex; flex-direction: column; gap: 8px;"
                >
                    <label style="font-size: 12px; font-weight: 700; display: block;">Poster / Pamflet Lomba:</label>
                    <div style="display: flex; align-items: center; gap: 10px;">
                        <input type="file" accept="image/*" @change="handleFile" style="font-size: 11.5px; flex: 1;" />
                    </div>
                    <div style="font-size: 11px; color: var(--color-text-muted);">
                        Atau masukkan URL gambar langsung:
                    </div>
                    <input type="text" wire:model="compPosterUrl" placeholder="https://..." class="input-field" style="height: 36px; font-size: 12px;" />
                </div>

                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 4px;">Deskripsi Singkat:</label>
                    <textarea wire:model="compDescription" class="textarea-field" style="min-height: 70px;"></textarea>
                </div>

                <div style="display: flex; justify-content: flex-end; gap: 8px; margin-top: 6px;">
                    <button type="button" wire:click="closeAllModals" class="btn btn-sm btn-outline">Batal</button>
                    <button type="submit" class="btn btn-sm btn-primary">Simpan & Publikasikan</button>
                </div>
            </form>
        </div>
    </div>
@endif

<!-- 7. Poster Zoom Modal -->
@if($posterModalUrl)
    <div class="modal-overlay" wire:click.self="closeAllModals" style="background-color: rgba(15, 23, 42, 0.85);">
        <div style="position: relative; max-width: 90vw; max-height: 90vh;">
            <button wire:click="closeAllModals" class="btn-icon" style="position: absolute; right: -15px; top: -15px; background: #FFFFFF;">
                <i data-lucide="x" style="width: 18px; height: 18px;"></i>
            </button>
            <img src="{{ $posterModalUrl }}" alt="{{ $posterModalTitle }}" style="max-width: 100%; max-height: 85vh; border-radius: 16px; object-fit: contain; box-shadow: 0 20px 50px rgba(0,0,0,0.5);" />
        </div>
    </div>
@endif
