<!-- ==========================================
     1. PROJECT DETAIL MODAL (Mahasiswa)
     ========================================== -->
@if($selectedProjectId)
    @php
        $selectedProj = \App\Models\Project::with('members', 'owner')->find($selectedProjectId);
    @endphp
    @if($selectedProj)
        @php
            $isOwner = $selectedProj->owner_id === $currentStudentId;
            $isMember = $selectedProj->members->pluck('student_id')->contains($currentStudentId);
            $isBookmarked = in_array($selectedProj->id, $bookmarkedProjectIds);
            $remainingSlots = max(0, $selectedProj->member_slots - $selectedProj->filled_slots);
            $availableRoles = !empty($selectedProj->required_skills) ? $selectedProj->required_skills : ['Anggota Tim'];
        @endphp
        <div class="modal-overlay" wire:click.self="closeAllModals">
            <div class="modal-content" style="max-width: 680px; padding: 26px; max-height: 92vh; overflow-y: auto;">
                <!-- Header -->
                <div style="display: flex; align-items: flex-start; justify-content: space-between; margin-bottom: 16px;">
                    <div>
                        <div style="display: flex; align-items: center; gap: 8px; margin-bottom: 6px; flex-wrap: wrap;">
                            <span class="badge badge-sky">{{ $selectedProj->category }}</span>
                            <span class="badge {{ $remainingSlots > 0 ? 'badge-primary' : 'badge-warning' }}">
                                {{ $remainingSlots > 0 ? "Sisa {$remainingSlots} Slot" : 'Kuota Penuh' }}
                            </span>
                            @if($isOwner)
                                <span class="badge badge-success">Proyek Anda</span>
                            @elseif($isMember)
                                <span class="badge badge-success">Anda Terdaftar Sebagai Anggota</span>
                            @endif
                        </div>
                        <h2 style="font-size: 20px; font-weight: 900; color: var(--color-text-primary); line-height: 1.3;">
                            {{ $selectedProj->title }}
                        </h2>
                        <p style="font-size: 12.5px; color: var(--color-text-secondary); margin-top: 4px;">
                            Inisiator: <strong>{{ $selectedProj->owner_name }}</strong> • Target Prodi: <strong>{{ !empty($selectedProj->target_programs) ? implode(', ', $selectedProj->target_programs) : ($selectedProj->prodi ?: 'Semua Prodi') }}</strong> • Batas: {{ $selectedProj->deadline }}
                        </p>
                    </div>

                    <div style="display: flex; align-items: center; gap: 6px;">
                        <button
                            type="button"
                            wire:click="toggleProjectBookmark('{{ $selectedProj->id }}')"
                            class="btn-icon"
                            title="{{ $isBookmarked ? 'Hapus Simpanan' : 'Simpan Proyek' }}"
                            style="width: 32px; height: 32px; color: {{ $isBookmarked ? 'var(--color-primary)' : 'inherit' }};"
                        >
                            <i data-lucide="bookmark" style="width: 15px; height: 15px; {{ $isBookmarked ? 'fill: currentColor;' : '' }}"></i>
                        </button>
                        <button type="button" wire:click="closeAllModals" class="btn-icon" style="width: 32px; height: 32px;">
                            <i data-lucide="x" style="width: 16px; height: 16px;"></i>
                        </button>
                    </div>
                </div>

                <!-- Poster Image -->
                @if($selectedProj->poster_url)
                    <div style="border-radius: 14px; overflow: hidden; margin-bottom: 18px; max-height: 220px; border: 1px solid var(--color-border);">
                        <img src="{{ $selectedProj->poster_url }}" alt="Poster" style="width: 100%; height: 100%; object-fit: cover;" />
                    </div>
                @endif

                <!-- Description -->
                <div style="margin-bottom: 18px;">
                    <h4 style="font-size: 13.5px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 6px;">
                        Deskripsi & Sasaran Proyek
                    </h4>
                    <p style="font-size: 13px; color: var(--color-text-secondary); line-height: 1.55;">
                        {{ $selectedProj->description }}
                    </p>
                </div>

                <!-- Required Skills -->
                <div style="margin-bottom: 18px;">
                    <h4 style="font-size: 13px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 6px;">
                        Keahlian & Role yang Dibutuhkan:
                    </h4>
                    <div style="display: flex; flex-wrap: wrap; gap: 6px;">
                        @foreach($selectedProj->required_skills ?? [] as $sk)
                            <span class="badge badge-primary" style="font-size: 11.5px; padding: 4px 10px;">
                                {{ $sk }}
                            </span>
                        @endforeach
                    </div>
                </div>

                <!-- Current Members -->
                <div style="margin-bottom: 22px;">
                    <h4 style="font-size: 13px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 8px;">
                        Susunan Anggota Tim ({{ $selectedProj->filled_slots }}/{{ $selectedProj->member_slots }} Terisi):
                    </h4>
                    <div style="display: flex; flex-direction: column; gap: 8px;">
                        @foreach($selectedProj->members as $m)
                            <div style="display: flex; align-items: center; justify-content: space-between; padding: 10px 14px; background: var(--color-surface-variant); border-radius: 10px; border: 1px solid var(--color-border-subtle);">
                                <div style="display: flex; align-items: center; gap: 10px;">
                                    <div style="width: 32px; height: 32px; border-radius: 50%; background: var(--color-primary); color: #FFF; display: flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 800;">
                                        {{ $m->name[0] ?? 'M' }}
                                    </div>
                                    <div>
                                        <div style="font-size: 13px; font-weight: 700; color: var(--color-text-primary);">
                                            {{ $m->name }}
                                        </div>
                                        <div style="font-size: 11px; color: var(--color-text-muted);">
                                            {{ $m->student_id === $selectedProj->owner_id ? 'Ketua Tim & Inisiator' : 'Anggota Tim' }}
                                        </div>
                                    </div>
                                </div>
                                <span class="badge badge-sky" style="font-size: 11px;">{{ $m->role }}</span>
                            </div>
                        @endforeach
                    </div>
                </div>

                <!-- Application Form (Only if not owner and not member and open) -->
                @if(!$isOwner && !$isMember && $remainingSlots > 0 && $selectedProj->status === 'open')
                    <div style="background-color: var(--color-primary-pale); border: 1.5px solid var(--color-primary-light); border-radius: 14px; padding: 18px; margin-bottom: 20px;">
                        <h4 style="font-size: 14.5px; font-weight: 800; color: var(--color-primary-dark); margin-bottom: 12px; display: flex; align-items: center; gap: 6px;">
                            <i data-lucide="user-plus" style="width: 16px; height: 16px;"></i>
                            <span>Tertarik Bergabung? Ajukan Lamaran ke Inisiator</span>
                        </h4>

                        <div style="margin-bottom: 12px;">
                            <label style="font-size: 12px; font-weight: 700; color: var(--color-primary-dark); display: block; margin-bottom: 4px;">
                                Pilih Posisi / Role yang Anda Lamar:
                            </label>
                            <select wire:model="applyRole" class="input-field" style="height: 38px; font-size: 12.5px; background: #FFFFFF;">
                                @foreach($availableRoles as $role)
                                    <option value="{{ $role }}">{{ $role }}</option>
                                @endforeach
                            </select>
                        </div>

                        <div style="margin-bottom: 14px;">
                            <label style="font-size: 12px; font-weight: 700; color: var(--color-primary-dark); display: block; margin-bottom: 4px;">
                                Pesan Perkenalan & Motivasi:
                            </label>
                            <textarea wire:model="applyMessage" rows="2" class="textarea-field" style="font-size: 12.5px; background: #FFFFFF;" placeholder="Ceritakan keahlian dan kontribusi yang bisa Anda berikan..."></textarea>
                        </div>

                        <button
                            type="button"
                            wire:click="submitApply('{{ $selectedProj->id }}')"
                            class="btn btn-primary"
                            style="width: 100%; justify-content: center; font-size: 13px; font-weight: 700; height: 40px;"
                        >
                            <i data-lucide="send" style="width: 15px; height: 15px;"></i>
                            <span>Kirim Pengajuan Lamaran</span>
                        </button>
                    </div>
                @elseif(!$isOwner && !$isMember && $remainingSlots <= 0)
                    <div style="background-color: #F8FAFC; border: 1.5px solid #E2E8F0; border-radius: 14px; padding: 14px 18px; margin-bottom: 20px; text-align: center;">
                        <p style="font-size: 13px; font-weight: 600; color: var(--color-text-secondary); margin: 0;">
                            <i data-lucide="info" style="width: 15px; height: 15px; vertical-align: middle; margin-right: 4px;"></i>
                            Kuota tim untuk proyek ini sudah penuh ({{ $selectedProj->filled_slots }}/{{ $selectedProj->member_slots }}). Pengajuan lamaran baru ditutup.
                        </p>
                    </div>
                @endif

                <!-- Bottom Actions -->
                <div style="display: flex; align-items: center; justify-content: space-between; border-top: 1px solid var(--color-border); padding-top: 16px;">
                    <div>
                        @if(!$isOwner)
                            <button
                                type="button"
                                wire:click="openChatWith('{{ $selectedProj->owner_id }}')"
                                class="btn btn-sm btn-outline"
                                style="font-size: 12px;"
                            >
                                <i data-lucide="message-square" style="width: 14px; height: 14px;"></i>
                                <span>Chat Inisiator</span>
                            </button>
                        @endif
                    </div>

                    <div style="display: flex; align-items: center; gap: 8px;">
                        @if($isOwner)
                            <button
                                type="button"
                                wire:click="openProjectForm('{{ $selectedProj->id }}')"
                                class="btn btn-sm btn-outline"
                                style="font-size: 12px;"
                            >
                                <i data-lucide="edit" style="width: 13px; height: 13px;"></i>
                                <span>Edit Proyek</span>
                            </button>
                        @endif
                        <button type="button" wire:click="closeAllModals" class="btn btn-sm btn-outline" style="font-size: 12px;">
                            Tutup
                        </button>
                    </div>
                </div>
            </div>
        </div>
    @endif
@endif

<!-- ==========================================
     2. PROJECT FORM MODAL (Inisiasi / Edit Proyek)
     ========================================== -->
@if($isProjectFormOpen)
    <div class="modal-overlay" wire:click.self="closeAllModals">
        <div class="modal-content" style="max-width: 660px; padding: 26px; max-height: 92vh; overflow-y: auto;">
            <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 18px; padding-bottom: 12px; border-bottom: 1px solid var(--color-border);">
                <div>
                    <h3 style="font-size: 18px; font-weight: 900; color: var(--color-text-primary);">
                        {{ $editingProjectId ? 'Edit Informasi Proyek PJBL' : 'Inisiasi Lowongan Proyek PJBL Baru' }}
                    </h3>
                    <p style="font-size: 12px; color: var(--color-text-secondary); margin-top: 2px;">
                        Tentukan target kuota tim, keahlian yang dicari, dan kriteria kecocokan.
                    </p>
                </div>
                <button type="button" wire:click="closeAllModals" class="btn-icon" style="width: 32px; height: 32px;">
                    <i data-lucide="x" style="width: 16px; height: 16px;"></i>
                </button>
            </div>

            <form wire:submit.prevent="submitProjectForm" style="display: flex; flex-direction: column; gap: 14px;">
                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 5px;">Judul Proyek:</label>
                    <input type="text" wire:model="formTitle" required placeholder="Contoh: Sistem Cerdas Pemilah Sampah Berbasis IoT & Mobile" class="input-field" style="height: 40px;" />
                </div>

                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 6px;">
                        Target Program Studi (Dapat memilih lebih dari satu):
                    </label>
                    <div style="display: flex; flex-wrap: wrap; gap: 8px;">
                        @foreach(['TRPL', 'TRI', 'TRE', 'MI'] as $prodiOpt)
                            @php
                                $isSelected = in_array($prodiOpt, $formTargetPrograms ?? []);
                            @endphp
                            <button
                                type="button"
                                wire:click="toggleTargetProgram('{{ $prodiOpt }}')"
                                style="
                                    display: inline-flex;
                                    align-items: center;
                                    gap: 6px;
                                    padding: 7px 14px;
                                    border-radius: 8px;
                                    font-size: 13px;
                                    font-weight: 700;
                                    cursor: pointer;
                                    transition: all 0.15s ease;
                                    background-color: {{ $isSelected ? '#EFF6FF' : '#F8FAFC' }};
                                    color: {{ $isSelected ? '#1D4ED8' : '#64748B' }};
                                    border: 1.5px solid {{ $isSelected ? '#3B82F6' : '#E2E8F0' }};
                                "
                            >
                                @if($isSelected)
                                    <i data-lucide="check" style="width: 14px; height: 14px; color: #2563EB;"></i>
                                @endif
                                <span>{{ $prodiOpt }}</span>
                            </button>
                        @endforeach
                    </div>
                    @if(empty($formTargetPrograms))
                        <span style="font-size: 11px; color: #EF4444; margin-top: 4px; display: block;">
                            Wajib memilih minimal satu Program Studi.
                        </span>
                    @endif
                </div>

                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 5px;">Kategori Bidang:</label>
                    <select wire:model="formCategory" class="input-field" style="height: 40px;">
                        <option value="">-- Pilih Kategori --</option>
                        @php
                            $categoryOptions = [
                                'IoT & Lingkungan', 'EdTech', 'Healthcare', 'Artificial Intelligence',
                                'Mobile App', 'Sistem Informasi', 'FinTech', 'UI/UX Design',
                                'Software Dev', 'Data Science', 'Business', 'KTI'
                            ];
                        @endphp
                        @foreach($categoryOptions as $catOpt)
                            <option value="{{ $catOpt }}">{{ $catOpt }}</option>
                        @endforeach
                        @if(!empty($formCategory) && !in_array($formCategory, $categoryOptions))
                            <option value="{{ $formCategory }}">{{ $formCategory }}</option>
                        @endif
                    </select>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px;">
                    <div>
                        <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 5px;">Batas Pendaftaran (Deadline):</label>
                        <input type="date" wire:model="formDeadline" required class="input-field" style="height: 40px;" />
                    </div>

                    <div>
                        <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 5px;">Total Kuota Anggota (Tim):</label>
                        <input type="number" wire:model="formMemberSlots" min="2" max="6" class="input-field" style="height: 40px;" />
                    </div>
                </div>

                <!-- Upload Poster / Pamflet Proyek -->
                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 6px;">
                        Poster / Pamflet Proyek (Opsional):
                    </label>

                    @php
                        $hasFilePreview = $formPosterFile && method_exists($formPosterFile, 'temporaryUrl');
                        $currentPosterDisplay = $hasFilePreview ? $formPosterFile->temporaryUrl() : ($formPosterUrl ?: null);
                    @endphp

                    @if($currentPosterDisplay)
                        <div style="position: relative; border-radius: 12px; overflow: hidden; margin-bottom: 10px; max-height: 180px; border: 1.5px solid var(--color-border); background-color: #F8FAFC; display: flex; justify-content: center; align-items: center;">
                            <img src="{{ $currentPosterDisplay }}" alt="Preview Poster" style="width: 100%; max-height: 180px; object-fit: cover;" />
                            <div style="position: absolute; top: 8px; right: 8px; display: flex; gap: 6px;">
                                <label for="posterFileInput" class="btn btn-sm" style="background: rgba(15, 23, 42, 0.75); backdrop-filter: blur(4px); color: #FFF; border: none; font-size: 11px; padding: 4px 10px; cursor: pointer; border-radius: 6px;">
                                    <i data-lucide="refresh-cw" style="width: 12px; height: 12px;"></i>
                                    <span>Ganti Gambar</span>
                                </label>
                                <button type="button" wire:click="removePosterImage" class="btn btn-sm" style="background: rgba(220, 38, 38, 0.85); backdrop-filter: blur(4px); color: #FFF; border: none; font-size: 11px; padding: 4px 10px; cursor: pointer; border-radius: 6px;">
                                    <i data-lucide="trash-2" style="width: 12px; height: 12px;"></i>
                                    <span>Hapus</span>
                                </button>
                            </div>
                        </div>
                    @else
                        <div style="border: 2px dashed #CBD5E1; border-radius: 12px; padding: 18px; text-align: center; background: #F8FAFC; transition: all 0.2s ease; cursor: pointer;" onclick="document.getElementById('posterFileInput').click();">
                            <i data-lucide="image-plus" style="width: 28px; height: 28px; color: #64748B; margin: 0 auto 6px auto; display: block;"></i>
                            <div style="font-size: 12.5px; font-weight: 700; color: #1E293B; margin-bottom: 2px;">
                                Unggah File Poster / Pamflet dari Komputer
                            </div>
                            <div style="font-size: 11px; color: #64748B;">
                                Format JPG, PNG, WEBP (Maksimal 5 MB)
                            </div>
                        </div>
                    @endif

                    <input
                        type="file"
                        id="posterFileInput"
                        wire:model="formPosterFile"
                        accept="image/png, image/jpeg, image/jpg, image/webp"
                        style="display: none;"
                    />

                    <div wire:loading wire:target="formPosterFile" style="font-size: 11px; color: var(--color-primary); margin-top: 4px; font-weight: 600;">
                        <i data-lucide="loader" style="width: 12px; height: 12px; display: inline-block; vertical-align: middle;"></i>
                        <span>Memproses gambar...</span>
                    </div>

                    @error('formPosterFile')
                        <span style="font-size: 11px; color: #EF4444; margin-top: 4px; display: block; font-weight: 600;">
                            {{ $message }}
                        </span>
                    @enderror
                </div>

                <!-- Suggested Skills -->
                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 5px;">
                        Keahlian yang Dibutuhkan (Ketik dipisah koma):
                    </label>
                    <input type="text" wire:model="formRequiredSkillsInput" class="input-field" style="height: 40px; margin-bottom: 6px;" />
                    <div style="display: flex; flex-wrap: wrap; gap: 5px;">
                        <span style="font-size: 11px; color: var(--color-text-muted); align-self: center;">Saran Cepat:</span>
                        @foreach(['Flutter', 'Python', 'IoT', 'UI/UX', 'Figma', 'Node.js', 'Machine Learning', 'Docker'] as $sg)
                            <button
                                type="button"
                                onclick="let el = document.querySelector('input[wire\\:model=\'formRequiredSkillsInput\']'); if(!el.value.includes('{{ $sg }}')) { el.value = el.value ? el.value + ', {{ $sg }}' : '{{ $sg }}'; el.dispatchEvent(new Event('input')); }"
                                style="font-size: 10.5px; padding: 2px 7px; border-radius: 6px; border: 1px solid var(--color-border); background: #FFF; cursor: pointer;"
                            >
                                + {{ $sg }}
                            </button>
                        @endforeach
                    </div>
                </div>

                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 5px;">Deskripsi Proyek & Luaran yang Diharapkan:</label>
                    <textarea wire:model="formDescription" required rows="3" class="textarea-field" placeholder="Ceritakan tujuan proyek, teknologi yang dipakai, dan pembagian tugas dalam tim..."></textarea>
                </div>

                <!-- ========================================================
                     PENGATURAN REKOMENDASI ANGGOTA (METODE SPK SAW)
                     ======================================================== -->
                <div style="background: #F8FAFC; border: 1px solid #E2E8F0; border-radius: 12px; padding: 16px; margin-top: 4px;">
                    <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 12px;">
                        <div>
                            <label style="font-size: 13px; font-weight: 800; color: #1E293B; display: flex; align-items: center; gap: 6px; margin-bottom: 2px;">
                                <i data-lucide="sliders" style="width: 16px; height: 16px; color: #2563EB;"></i>
                                Pengaturan Rekomendasi Anggota
                            </label>
                            <span style="font-size: 11.5px; color: #64748B;">
                                Tentukan prioritas kriteria penilaian rekomendasi anggota tim
                            </span>
                        </div>
                        <span style="display: inline-block; padding: 4px 10px; font-size: 11px; font-weight: 800; color: #047857; background: #ECFDF5; border: 1px solid #A7F3D0; border-radius: 6px;">
                            Total Bobot: 100%
                        </span>
                    </div>

                    <!-- Dropdown & Pilihan Kartu Preset -->
                    @php
                        $isCustomForm = in_array(strtolower(trim($formPreset)), ['custom', 'kustom'], true);
                    @endphp
                    <div style="margin-bottom: 12px;">
                        <label style="font-size: 11.5px; font-weight: 700; color: #475569; display: block; margin-bottom: 6px;">
                            Pilihan Preset Rekomendasi:
                        </label>
                        <select wire:model.live="formPreset" class="input-field" style="height: 38px; margin-bottom: 10px; font-weight: 600;">
                            @foreach(\App\Services\SawCalculationService::PRESETS as $presetName => $presetInfo)
                                <option value="{{ $presetName }}">{{ $presetName }} — {{ $presetInfo['desc'] }}</option>
                            @endforeach
                            <option value="Custom">Custom — Atur bobot 5 kriteria SPK SAW secara manual.</option>
                        </select>

                        <div style="display: grid; grid-template-columns: repeat(2, 1fr); gap: 8px;">
                            @foreach(\App\Services\SawCalculationService::PRESETS as $presetName => $presetInfo)
                                @php
                                    $isSelected = !$isCustomForm && (\App\Services\SawCalculationService::normalizePresetName($formPreset) === $presetName);
                                @endphp
                                <div
                                    wire:click="$set('formPreset', '{{ $presetName }}')"
                                    style="padding: 10px 12px; border-radius: 8px; cursor: pointer; transition: all 0.2s ease; border: 2px solid {{ $isSelected ? '#2563EB' : '#E2E8F0' }}; background: {{ $isSelected ? '#EFF6FF' : '#FFFFFF' }};"
                                >
                                    <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 3px;">
                                        <span style="font-size: 12px; font-weight: 800; color: {{ $isSelected ? '#1D4ED8' : '#1E293B' }};">
                                            {{ $presetName }}
                                        </span>
                                        @if($isSelected)
                                            <span style="font-size: 9.5px; font-weight: 800; color: #FFFFFF; background: #2563EB; padding: 1px 6px; border-radius: 4px;">Aktif</span>
                                        @endif
                                    </div>
                                    <p style="font-size: 10.5px; color: #64748B; margin: 0; line-height: 1.35;">
                                        {{ $presetInfo['desc'] }}
                                    </p>
                                </div>
                            @endforeach
                        </div>

                        <!-- Kartu Preset Custom -->
                        <div
                            wire:click="$set('formPreset', 'Custom')"
                            style="margin-top: 8px; padding: 10px 12px; border-radius: 8px; cursor: pointer; transition: all 0.2s ease; border: 2px solid {{ $isCustomForm ? '#2563EB' : '#E2E8F0' }}; background: {{ $isCustomForm ? '#EFF6FF' : '#FFFFFF' }};"
                        >
                            <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 3px;">
                                <span style="font-size: 12px; font-weight: 800; color: {{ $isCustomForm ? '#1D4ED8' : '#1E293B' }}; display: inline-flex; align-items: center; gap: 5px;">
                                    <i data-lucide="sliders-horizontal" style="width: 13px; height: 13px;"></i>
                                    Custom (Atur Manual)
                                </span>
                                @if($isCustomForm)
                                    <span style="font-size: 9.5px; font-weight: 800; color: #FFFFFF; background: #2563EB; padding: 1px 6px; border-radius: 4px;">Aktif</span>
                                @endif
                            </div>
                            <p style="font-size: 10.5px; color: #64748B; margin: 0; line-height: 1.35;">
                                Atur bobot 5 kriteria SPK SAW secara manual dengan slider.
                            </p>
                        </div>
                    </div>

                    <!-- Rincian 5 Kriteria Bobot -->
                    @php
                        $presetDetails = \App\Services\SawCalculationService::getPresetDetails($formPreset);
                        $formCritLabels = [
                            'skill_match' => 'Skill',
                            'study_program_match' => 'Program Studi',
                            'availability' => 'Ketersediaan Waktu',
                            'experience' => 'Portofolio',
                            'gpa' => 'IPK',
                        ];
                        $totalFormPct = (int) round(array_sum($formCriteriaWeights ?: []) * 100);
                    @endphp
                    <div style="background: #FFFFFF; border: 1px solid #E2E8F0; border-radius: 8px; padding: 12px;">
                        <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 8px;">
                            <span style="font-size: 11px; font-weight: 700; color: #334155; text-transform: uppercase; letter-spacing: 0.5px;">
                                Rincian 5 Kriteria Bobot ({{ $isCustomForm ? 'CUSTOM' : $presetDetails['name'] }}):
                            </span>
                            <span style="font-size: 11px; font-weight: 800; color: #047857;">
                                Total Bobot — {{ $isCustomForm ? $totalFormPct : 100 }}%
                            </span>
                        </div>

                        @if($isCustomForm)
                            <div style="display: flex; flex-direction: column; gap: 10px;">
                                @foreach($formCritLabels as $fKey => $fLabel)
                                    @php
                                        $fPct = (int) round(((float) ($formCriteriaWeights[$fKey] ?? 0.0)) * 100);
                                        $isLocked = in_array($fKey, $lockedFormWeights ?? [], true);
                                    @endphp
                                    <div style="background: {{ $isLocked ? '#FFFBEB' : '#F8FAFC' }}; padding: 8px 12px; border-radius: 8px; border: 1px solid {{ $isLocked ? '#FCD34D' : '#E2E8F0' }};">
                                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 4px; gap: 8px;">
                                            <span style="font-size: 12px; font-weight: 700; color: #334155;">{{ $fLabel }}</span>
                                            <div style="display: flex; align-items: center; gap: 6px;">
                                                <button
                                                    type="button"
                                                    wire:click="toggleFormWeightLock('{{ $fKey }}')"
                                                    title="{{ $isLocked ? 'Buka kunci bobot' : 'Kunci bobot agar tidak ikut berubah' }}"
                                                    style="display: inline-flex; align-items: center; gap: 4px; padding: 2px 8px; border-radius: 6px; font-size: 11px; font-weight: 700; cursor: pointer; border: 1px solid {{ $isLocked ? '#F59E0B' : '#CBD5E1' }}; background: {{ $isLocked ? '#FEF3C7' : '#FFFFFF' }}; color: {{ $isLocked ? '#B45309' : '#64748B' }};"
                                                >
                                                    <i data-lucide="{{ $isLocked ? 'lock' : 'unlock' }}" style="width: 11px; height: 11px;"></i>
                                                    <span>{{ $isLocked ? 'Terkunci' : 'Kunci' }}</span>
                                                </button>
                                                <span class="form-saw-pct" style="font-size: 12px; font-weight: 800; color: {{ $isLocked ? '#B45309' : '#2563EB' }}; background: {{ $isLocked ? '#FEF3C7' : '#EFF6FF' }}; padding: 1px 8px; border-radius: 6px;">{{ $fPct }}%</span>
                                            </div>
                                        </div>
                                        <input
                                            type="range"
                                            min="0"
                                            max="100"
                                            step="5"
                                            value="{{ $fPct }}"
                                            @if($isLocked) disabled @endif
                                            oninput="this.previousElementSibling.querySelector('.form-saw-pct').textContent = this.value + '%'"
                                            wire:change="updateFormCustomWeight('{{ $fKey }}', $event.target.value)"
                                            style="width: 100%; accent-color: {{ $isLocked ? '#D97706' : '#2563EB' }}; cursor: {{ $isLocked ? 'not-allowed' : 'pointer' }}; opacity: {{ $isLocked ? '0.65' : '1' }};"
                                        />
                                    </div>
                                @endforeach
                            </div>
                        @else
                            <div style="display: grid; grid-template-columns: repeat(5, 1fr); gap: 6px; text-align: center;">
                                @foreach($presetDetails['percentages'] as $criterionName => $weightPct)
                                    <div style="background: #F8FAFC; border: 1px solid #E2E8F0; border-radius: 6px; padding: 6px 2px;">
                                        <div style="font-size: 14px; font-weight: 900; color: #1E293B;">{{ $weightPct }}%</div>
                                        <div style="font-size: 10px; font-weight: 600; color: #64748B; margin-top: 2px;">{{ $criterionName }}</div>
                                    </div>
                                @endforeach
                            </div>
                        @endif
                    </div>
                </div>

                <div style="display: flex; justify-content: flex-end; gap: 10px; margin-top: 10px; border-top: 1px solid var(--color-border); padding-top: 16px;">
                    <button type="button" wire:click="closeAllModals" class="btn btn-sm btn-outline">Batal</button>
                    <button type="submit" class="btn btn-sm btn-primary">
                        {{ $editingProjectId ? 'Simpan Perubahan' : 'Publikasikan Lowongan Proyek' }}
                    </button>
                </div>
            </form>
        </div>
    </div>
@endif

<!-- ==========================================
     3. SAW BREAKDOWN MODAL (Matriks Matematis)
     ========================================== -->
@if($breakdownCandidateId && $breakdownData)
    @php
        $candStudent = $breakdownData['student'];
    @endphp
    <div class="modal-overlay" wire:click.self="closeSawBreakdown">
        <div class="modal-content" style="max-width: 680px; padding: 26px; max-height: 90vh; overflow-y: auto;">
            <!-- Header -->
            <div style="display: flex; align-items: center; justify-content: space-between; border-bottom: 1px solid var(--color-border); padding-bottom: 16px; margin-bottom: 18px;">
                <div style="display: flex; align-items: center; gap: 10px;">
                    <div style="width: 38px; height: 38px; border-radius: 10px; background: var(--color-primary); color: #FFF; display: flex; align-items: center; justify-content: center;">
                        <i data-lucide="calculator" style="width: 18px; height: 18px;"></i>
                    </div>
                    <div>
                        <h3 style="font-size: 16.5px; font-weight: 800; color: var(--color-text-primary);">
                            Rincian Perhitungan Matematis SPK SAW
                        </h3>
                        <p style="font-size: 12px; color: var(--color-text-secondary); margin-top: 2px;">
                            Kandidat: <strong>{{ $candStudent->name }}</strong> • Proyek: <strong>{{ $sawProject->title ?? 'Proyek' }}</strong>
                        </p>
                    </div>
                </div>
                <button type="button" wire:click="closeSawBreakdown" class="btn-icon" style="width: 32px; height: 32px;">
                    <i data-lucide="x" style="width: 16px; height: 16px;"></i>
                </button>
            </div>

            <!-- Formula Box -->
            <div style="padding: 12px 16px; background-color: #F8FAFC; border-radius: 12px; border: 1px solid var(--color-border); margin-bottom: 20px; font-size: 12px; color: var(--color-text-secondary);">
                <div style="font-weight: 700; color: var(--color-text-primary); margin-bottom: 4px;">
                    Formula Simple Additive Weighting (SAW):
                </div>
                <div>1. Normalisasi Atribut Benefit: <code>r_ij = x_ij / max(x_j)</code></div>
                <div>2. Nilai Preferensi Akhir: <code>V_i = ∑ (w_j × r_ij)</code></div>
            </div>

            <!-- Matrix Breakdown Table -->
            <div style="overflow-x: auto; margin-bottom: 20px;">
                <table style="width: 100%; border-collapse: collapse; font-size: 12.5px;">
                    <thead>
                        <tr style="background-color: var(--color-surface-variant); border-bottom: 2px solid var(--color-border);">
                            <th style="text-align: left; padding: 10px 12px; font-weight: 700;">Kriteria (C_j)</th>
                            <th style="text-align: center; padding: 10px; font-weight: 700;">Bobot (w_j)</th>
                            <th style="text-align: center; padding: 10px; font-weight: 700;">Nilai Mentah (x_ij)</th>
                            <th style="text-align: center; padding: 10px; font-weight: 700;">Normalisasi (r_ij)</th>
                            <th style="text-align: right; padding: 10px 12px; font-weight: 700;">Kontribusi (w_j × r_ij)</th>
                        </tr>
                    </thead>
                    <tbody>
                        @php
                            $critInfo = [
                                'skill_match' => 'C1: Skill (Kesesuaian Keahlian)',
                                'study_program_match' => 'C2: Program Studi',
                                'availability' => 'C3: Ketersediaan Waktu',
                                'experience' => 'C4: Portofolio',
                                'gpa' => 'C5: IPK',
                            ];
                        @endphp
                        @foreach($critInfo as $key => $label)
                            @php
                                $w = (float) ($customSawWeights[$key] ?? 0.0);
                                $raw = (float) ($breakdownData['rawValues'][$key] ?? 0.0);
                                $norm = (float) ($breakdownData['normalizedValues'][$key] ?? 0.0);
                                $contrib = (float) ($breakdownData['criterionContributions'][$key] ?? 0.0);
                            @endphp
                            <tr style="border-bottom: 1px solid var(--color-border-subtle);">
                                <td style="padding: 10px 12px; font-weight: 600;">{{ $label }}</td>
                                <td style="text-align: center; padding: 10px; font-weight: 700; color: var(--color-primary);">{{ round($w * 100) }}%</td>
                                <td style="text-align: center; padding: 10px;">{{ number_format($raw, 2) }}</td>
                                <td style="text-align: center; padding: 10px; font-weight: 600;">{{ number_format($norm, 2) }}</td>
                                <td style="text-align: right; padding: 10px 12px; font-weight: 700; color: var(--color-primary-dark);">{{ number_format($contrib, 4) }}</td>
                            </tr>
                        @endforeach
                    </tbody>
                    <tfoot>
                        <tr style="background-color: var(--color-primary-pale); border-top: 2px solid var(--color-primary-light);">
                            <td colspan="4" style="padding: 12px; font-weight: 800; color: var(--color-primary-dark);">
                                Total Nilai Preferensi Akhir (V_i)
                            </td>
                            <td style="padding: 12px; text-align: right; font-weight: 900; font-size: 15px; color: var(--color-primary-dark);">
                                {{ number_format($breakdownData['score'], 4) }} ({{ $breakdownData['matchPercentage'] }}%)
                            </td>
                        </tr>
                    </tfoot>
                </table>
            </div>

            <div style="display: flex; justify-content: flex-end;">
                <button type="button" wire:click="closeSawBreakdown" class="btn btn-primary btn-sm">
                    Tutup Rincian
                </button>
            </div>
        </div>
    </div>
@endif

<!-- ==========================================
     4A. GLOBAL INVITE CANDIDATE MODAL (1 DOM Node, AJAX Submit)
     ========================================== -->
<div id="globalInviteModal" class="modal-overlay" style="display: none;" onclick="if(event.target === this) window.closeGlobalInviteModal();">
    <div class="modal-content" style="max-width: 520px; padding: 26px;">
        <div style="display: flex; align-items: center; justify-content: space-between; border-bottom: 1px solid var(--color-border); padding-bottom: 14px; margin-bottom: 16px;">
            <div>
                <h3 style="font-size: 17px; font-weight: 800; color: var(--color-text-primary);">
                    Kirim Undangan Kolaborasi Tim
                </h3>
                <p style="font-size: 12px; color: var(--color-text-secondary); margin-top: 2px;">
                    Undang <strong id="globalInviteTargetName">Kandidat</strong> untuk bergabung ke proyek Anda.
                </p>
            </div>
            <button type="button" onclick="window.closeGlobalInviteModal()" class="btn-icon" style="width: 32px; height: 32px;">
                <i data-lucide="x" style="width: 16px; height: 16px;"></i>
            </button>
        </div>

        @if(isset($myInitiated) && $myInitiated->isEmpty())
            <div style="padding: 20px; text-align: center; background: #FEF2F2; border-radius: 12px; color: #991B1B; font-size: 13px; margin-bottom: 16px;">
                Anda belum memiliki proyek yang diinisiasi sendiri untuk mengundang anggota. Inisiasi proyek baru terlebih dahulu.
            </div>
            <div style="display: flex; justify-content: flex-end;">
                <button type="button" onclick="window.closeGlobalInviteModal()" class="btn btn-sm btn-outline">Tutup</button>
            </div>
        @else
            <div id="globalInviteFullWarning" style="display: none; background-color: #FEF3C7; border: 1px solid #FDE68A; border-radius: 8px; padding: 10px 14px; color: #92400E; font-size: 12.5px; margin-bottom: 12px;">
                <strong>Perhatian:</strong> Kuota tim untuk proyek ini sudah penuh. Anda tidak dapat mengirimkan undangan baru ke proyek ini.
            </div>

            <div id="globalInviteErrorBox" style="display: none; background-color: #FEF2F2; border: 1px solid #FECACA; border-radius: 8px; padding: 10px 14px; color: #991B1B; font-size: 12.5px; margin-bottom: 12px;"></div>

            <form id="globalInviteForm" onsubmit="window.submitGlobalInvite(event)" style="display: flex; flex-direction: column; gap: 14px;">
                <input type="hidden" id="globalInviteTargetId" value="" />

                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 5px;">Pilih Proyek:</label>
                    <select id="globalInviteProjectId" onchange="window.syncGlobalInviteSlotState()" class="input-field" style="height: 40px; font-size: 13px;">
                        @foreach(($myInitiated ?? collect()) as $proj)
                            <option value="{{ $proj->id }}" data-remaining="{{ $proj->remaining_slots }}">
                                {{ $proj->title }} ({{ $proj->remaining_slots > 0 ? "Sisa {$proj->remaining_slots} slot" : "Penuh" }})
                            </option>
                        @endforeach
                    </select>
                </div>

                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 5px;">Peran / Role yang Ditawarkan:</label>
                    <input type="text" id="globalInviteRole" value="Frontend Developer" required class="input-field" style="height: 40px;" placeholder="Contoh: Mobile Developer, UI/UX Designer..." />
                </div>

                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 5px;">Pesan Undangan Personal:</label>
                    <textarea id="globalInviteMessage" rows="3" class="textarea-field" placeholder="Ceritakan kenapa keahlian beliau sangat dibutuhkan di tim...">Halo! Portofolio dan keahlianmu sangat cocok dengan kriteria tim kami. Tertarik untuk bergabung?</textarea>
                </div>

                <div style="display: flex; justify-content: flex-end; gap: 10px; margin-top: 10px;">
                    <button type="button" onclick="window.closeGlobalInviteModal()" class="btn btn-sm btn-outline">Batal</button>
                    <button type="submit" id="globalInviteSubmitBtn" class="btn btn-sm btn-primary">
                        <span>Kirim Undangan Sekarang</span>
                    </button>
                </div>
            </form>
        @endif
    </div>
</div>

<div id="globalInviteToast" style="display: none; position: fixed; bottom: 24px; right: 24px; z-index: 2000; padding: 12px 18px; border-radius: 12px; background: #0F172A; color: #FFFFFF; font-size: 13px; font-weight: 600; box-shadow: 0 10px 25px rgba(15, 23, 42, 0.25);"></div>

<script>
    window.syncGlobalInviteSlotState = function () {
        const select = document.getElementById('globalInviteProjectId');
        const warn = document.getElementById('globalInviteFullWarning');
        const btn = document.getElementById('globalInviteSubmitBtn');
        if (!select || !warn || !btn) return;
        const opt = select.options[select.selectedIndex];
        const remaining = opt ? parseInt(opt.getAttribute('data-remaining') || '0', 10) : 0;
        const isFull = remaining <= 0;
        warn.style.display = isFull ? 'block' : 'none';
        btn.disabled = isFull;
    };

    window.openGlobalInviteModal = function (candidateId, candidateName, candidateAvailability) {
        if (candidateAvailability && candidateAvailability.toLowerCase() === 'sibuk') {
            window.showGlobalInviteToast('Mahasiswa sedang berstatus sibuk dan tidak menerima ajakan.', true);
            return;
        }
        const modal = document.getElementById('globalInviteModal');
        if (!modal) return;
        const targetInput = document.getElementById('globalInviteTargetId');
        const targetNameEl = document.getElementById('globalInviteTargetName');
        const errBox = document.getElementById('globalInviteErrorBox');
        const sawSelect = document.querySelector('select[wire\\:model\\.live="sawProjectId"]');
        const projSelect = document.getElementById('globalInviteProjectId');

        if (targetInput) targetInput.value = candidateId;
        if (targetNameEl) targetNameEl.textContent = candidateName || 'Kandidat';
        if (errBox) { errBox.style.display = 'none'; errBox.textContent = ''; }
        if (sawSelect && projSelect && sawSelect.value) {
            projSelect.value = sawSelect.value;
        }
        window.syncGlobalInviteSlotState();
        modal.style.display = 'flex';
    };

    window.closeGlobalInviteModal = function () {
        const modal = document.getElementById('globalInviteModal');
        if (modal) modal.style.display = 'none';
    };

    window.showGlobalInviteToast = function (msg, isError) {
        const toast = document.getElementById('globalInviteToast');
        if (!toast) return;
        toast.textContent = msg;
        toast.style.background = isError ? '#991B1B' : '#0F172A';
        toast.style.display = 'block';
        clearTimeout(window._globalInviteToastTimer);
        window._globalInviteToastTimer = setTimeout(() => {
            toast.style.display = 'none';
        }, 3500);
    };

    window.submitGlobalInvite = async function (e) {
        e.preventDefault();
        const btn = document.getElementById('globalInviteSubmitBtn');
        const errBox = document.getElementById('globalInviteErrorBox');
        const targetId = document.getElementById('globalInviteTargetId')?.value;
        const projectId = document.getElementById('globalInviteProjectId')?.value;
        const roleOffered = document.getElementById('globalInviteRole')?.value || '';
        const message = document.getElementById('globalInviteMessage')?.value || '';
        const csrf = document.querySelector('meta[name="csrf-token"]')?.getAttribute('content') || '';

        if (!btn || btn.disabled) return;
        btn.disabled = true;
        const originalText = btn.innerHTML;
        btn.innerHTML = '<span>Mengirim...</span>';
        if (errBox) { errBox.style.display = 'none'; errBox.textContent = ''; }

        try {
            const resp = await fetch('{{ route('student.invite.store') }}', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'Accept': 'application/json',
                    'X-CSRF-TOKEN': csrf,
                },
                body: JSON.stringify({
                    target_student_id: targetId,
                    project_id: projectId,
                    role_offered: roleOffered,
                    message: message,
                }),
            });

            const data = await resp.json().catch(() => ({}));
            if (!resp.ok) {
                if (errBox) {
                    errBox.textContent = data.message || 'Gagal mengirim undangan.';
                    errBox.style.display = 'block';
                }
                return;
            }

            window.closeGlobalInviteModal();
            window.showGlobalInviteToast(data.message || 'Undangan berhasil dikirim!', false);

            const cardBtn = document.querySelector('[data-invite-btn="' + targetId + '"]');
            if (cardBtn) {
                cardBtn.disabled = true;
                cardBtn.style.opacity = '0.65';
                cardBtn.style.cursor = 'not-allowed';
                cardBtn.innerHTML = '<span>Sudah Diundang</span>';
            }
        } catch (err) {
            if (errBox) {
                errBox.textContent = 'Terjadi gangguan jaringan saat mengirim undangan.';
                errBox.style.display = 'block';
            }
        } finally {
            btn.disabled = false;
            btn.innerHTML = originalText;
        }
    };
</script>

<!-- ==========================================
     4. INVITE CANDIDATE MODAL (Livewire Fallback)
     ========================================== -->
@if($inviteCandidateTargetId)
    @php
        $targetCandidate = \App\Models\Student::find($inviteCandidateTargetId);
        $myOwnedProjects = \App\Models\Project::where('pembuat_id', $currentStudentId)->get();
    @endphp
    @if($targetCandidate)
        <div class="modal-overlay" wire:click.self="closeAllModals">
            <div class="modal-content" style="max-width: 520px; padding: 26px;">
                <div style="display: flex; align-items: center; justify-content: space-between; border-bottom: 1px solid var(--color-border); padding-bottom: 14px; margin-bottom: 16px;">
                    <div>
                        <h3 style="font-size: 17px; font-weight: 800; color: var(--color-text-primary);">
                            Kirim Undangan Kolaborasi Tim
                        </h3>
                        <p style="font-size: 12px; color: var(--color-text-secondary); margin-top: 2px;">
                            Undang <strong>{{ $targetCandidate->name }}</strong> untuk bergabung ke proyek Anda.
                        </p>
                    </div>
                    <button type="button" wire:click="closeAllModals" class="btn-icon" style="width: 32px; height: 32px;">
                        <i data-lucide="x" style="width: 16px; height: 16px;"></i>
                    </button>
                </div>

                @if($myOwnedProjects->isEmpty())
                    <div style="padding: 20px; text-align: center; background: #FEF2F2; border-radius: 12px; color: #991B1B; font-size: 13px; margin-bottom: 16px;">
                        Anda belum memiliki proyek yang diinisiasi sendiri untuk mengundang anggota. Inisiasi proyek baru terlebih dahulu.
                    </div>
                    <div style="display: flex; justify-content: flex-end;">
                        <button type="button" wire:click="closeAllModals" class="btn btn-sm btn-outline">Tutup</button>
                    </div>
                @else
                    @php
                        $selectedInviteProj = $myOwnedProjects->firstWhere('id', $inviteCandidateProjectId);
                        $isInviteProjFull = $selectedInviteProj && $selectedInviteProj->remaining_slots <= 0;
                    @endphp

                    @if($isInviteProjFull)
                        <div style="background-color: #FEF3C7; border: 1px solid #FDE68A; border-radius: 8px; padding: 10px 14px; color: #92400E; font-size: 12.5px;">
                            <strong>Perhatian:</strong> Kuota tim untuk proyek ini sudah penuh ({{ $selectedInviteProj->filled_slots }}/{{ $selectedInviteProj->member_slots }}). Anda tidak dapat mengirimkan undangan baru ke proyek ini.
                        </div>
                    @endif

                    <form wire:submit.prevent="submitInvitation" style="display: flex; flex-direction: column; gap: 14px;">
                        <div>
                            <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 5px;">Pilih Proyek:</label>
                            <select wire:model.live="inviteCandidateProjectId" class="input-field" style="height: 40px; font-size: 13px;">
                                @foreach($myOwnedProjects as $proj)
                                    <option value="{{ $proj->id }}">
                                        {{ $proj->title }} ({{ $proj->remaining_slots > 0 ? "Sisa {$proj->remaining_slots} slot" : "Penuh" }})
                                    </option>
                                @endforeach
                            </select>
                        </div>

                        <div>
                            <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 5px;">Peran / Role yang Ditawarkan:</label>
                            <input type="text" wire:model="inviteRoleOffered" required class="input-field" style="height: 40px;" placeholder="Contoh: Mobile Developer, UI/UX Designer..." />
                        </div>

                        <div>
                            <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 5px;">Pesan Undangan Personal:</label>
                            <textarea wire:model="inviteMessage" rows="3" class="textarea-field" placeholder="Ceritakan kenapa keahlian beliau sangat dibutuhkan di tim..."></textarea>
                        </div>

                        <div style="display: flex; justify-content: flex-end; gap: 10px; margin-top: 10px;">
                            <button type="button" wire:click="closeAllModals" class="btn btn-sm btn-outline">Batal</button>
                            <button type="submit" class="btn btn-sm btn-primary" @disabled($isInviteProjFull)>
                                <i data-lucide="send" style="width: 14px; height: 14px;"></i>
                                <span>Kirim Undangan Sekarang</span>
                            </button>
                        </div>
                    </form>
                @endif
            </div>
        </div>
    @endif
@endif

<!-- ==========================================
     5. CANDIDATE PROFILE MODAL
     ========================================== -->
@if($selectedCandidateId)
    @php
        $cand = \App\Models\Student::find($selectedCandidateId);
    @endphp
    @if($cand)
        <div class="modal-overlay" wire:click.self="closeAllModals">
            <div class="modal-content" style="max-width: 540px; padding: 26px; max-height: 90vh; overflow-y: auto;">
                <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 18px; padding-bottom: 12px; border-bottom: 1px solid var(--color-border);">
                    <div style="display: flex; align-items: center; gap: 14px;">
                        <img src="{{ $cand->avatar }}" alt="{{ $cand->name }}" style="width: 56px; height: 56px; border-radius: 50%; object-fit: cover; border: 2.5px solid var(--color-primary);" />
                        @php
                            $candDetailAvail = strtolower($cand->availability ?? 'tersedia');
                            $candDetailBadgeClass = match($candDetailAvail) {
                                'terbatas' => 'badge-warning',
                                'sibuk' => 'badge-danger',
                                default => 'badge-success',
                            };
                            $candDetailBadgeStyle = match($candDetailAvail) {
                                'terbatas' => 'background-color: #FEF3C7; color: #D97706; border: 1px solid #FCD34D;',
                                'sibuk' => 'background-color: #FEE2E2; color: #DC2626; border: 1px solid #FCA5A5;',
                                default => 'background-color: #DCFCE7; color: #16A34A; border: 1px solid #86EFAC;',
                            };
                            $candDetailAvailText = match($candDetailAvail) {
                                'terbatas' => 'Terbatas',
                                'sibuk' => 'Sibuk',
                                default => 'Tersedia',
                            };
                        @endphp
                        <div>
                            <div style="display: flex; align-items: center; gap: 8px; flex-wrap: wrap;">
                                <h3 style="font-size: 17px; font-weight: 800; color: var(--color-text-primary);">
                                    {{ $cand->name }}
                                </h3>
                                <span class="badge {{ $candDetailBadgeClass }}" style="{{ $candDetailBadgeStyle }} font-size: 11px; display: inline-flex; align-items: center; gap: 4px;">
                                    <i data-lucide="clock" style="width: 12px; height: 12px;"></i>
                                    <span>{{ $candDetailAvailText }}</span>
                                </span>
                            </div>
                            <p style="font-size: 12px; color: var(--color-text-secondary); margin-top: 2px;">
                                NIM: {{ $cand->nim }} • {{ $cand->prodi }} (Angkatan {{ $cand->cohort }})
                            </p>
                        </div>
                    </div>
                    <button type="button" wire:click="closeAllModals" class="btn-icon" style="width: 32px; height: 32px;">
                        <i data-lucide="x" style="width: 16px; height: 16px;"></i>
                    </button>
                </div>

                <div style="display: grid; grid-template-columns: repeat(2, 1fr); gap: 12px; margin-bottom: 16px;">
                    <div class="tm-card" style="padding: 12px; background: var(--color-surface-variant);">
                        <span style="font-size: 11px; color: var(--color-text-muted);">IPK Kumulatif:</span>
                        <div style="font-size: 18px; font-weight: 900; color: var(--color-primary);">{{ number_format($cand->gpa, 2) }}</div>
                    </div>
                    <div class="tm-card" style="padding: 12px; background: var(--color-surface-variant);">
                        <span style="font-size: 11px; color: var(--color-text-muted);">Komitmen Waktu:</span>
                        <div style="font-size: 15px; font-weight: 800; color: var(--color-success); margin-top: 2px;">{{ $cand->hours_available ?? 15 }} Jam/Minggu</div>
                    </div>
                </div>

                @if($cand->bio)
                    <div style="margin-bottom: 16px;">
                        <h5 style="font-size: 12.5px; font-weight: 800; margin-bottom: 4px;">Tentang Kandidat:</h5>
                        <p style="font-size: 12.5px; color: var(--color-text-secondary); line-height: 1.45;">{{ $cand->bio }}</p>
                    </div>
                @endif

                <div style="margin-bottom: 14px;">
                    <h5 style="font-size: 12.5px; font-weight: 800; margin-bottom: 6px;">Keahlian Utama:</h5>
                    <div style="display: flex; flex-wrap: wrap; gap: 6px;">
                        @foreach($cand->skills ?? [] as $sk)
                            <span class="badge badge-primary" style="font-size: 11px;">{{ $sk }}</span>
                        @endforeach
                    </div>
                </div>

                @if(!empty($cand->interests))
                <div style="margin-bottom: 20px;">
                    <h5 style="font-size: 12.5px; font-weight: 800; margin-bottom: 6px;">Minat Topik:</h5>
                    <div style="display: flex; flex-wrap: wrap; gap: 6px;">
                        @foreach($cand->interests ?? [] as $int)
                            <span class="badge badge-sky" style="font-size: 11px;">{{ $int }}</span>
                        @endforeach
                    </div>
                </div>
                @endif

                <div style="display: flex; justify-content: space-between; align-items: center; border-top: 1px solid var(--color-border); padding-top: 16px;">
                    <button
                        type="button"
                        wire:click="openChatWith('{{ $cand->id }}')"
                        class="btn btn-sm btn-outline"
                        style="font-size: 12px;"
                    >
                        <i data-lucide="message-square" style="width: 14px; height: 14px;"></i>
                        <span>Kirim Chat</span>
                    </button>

                    @if($candDetailAvail === 'sibuk')
                        <button
                            type="button"
                            disabled
                            class="btn btn-sm"
                            style="font-size: 12px; background-color: #F1F5F9; color: #94A3B8; border: 1px solid #CBD5E1; cursor: not-allowed; opacity: 0.75;"
                        >
                            <i data-lucide="slash" style="width: 14px; height: 14px;"></i>
                            <span>Tidak Menerima Ajakan</span>
                        </button>
                    @else
                        <button
                            type="button"
                            wire:click="openInviteCandidateModal('{{ $cand->id }}')"
                            class="btn btn-sm btn-primary"
                            style="font-size: 12px;"
                        >
                            <i data-lucide="send" style="width: 14px; height: 14px;"></i>
                            <span>Undang ke Tim</span>
                        </button>
                    @endif
                </div>
            </div>
        </div>
    @endif
@endif

<!-- ==========================================
     6. EDIT PROFILE MODAL
     ========================================== -->
@if($isEditProfileModalOpen)
    <div class="modal-overlay" wire:click.self="closeAllModals">
        <div class="modal-content" style="max-width: 580px; padding: 26px; max-height: 90vh; overflow-y: auto;">
            <div style="display: flex; align-items: center; justify-content: space-between; border-bottom: 1px solid var(--color-border); padding-bottom: 12px; margin-bottom: 16px;">
                <h3 style="font-size: 17px; font-weight: 800; color: var(--color-text-primary);">
                    Edit Profil Mahasiswa
                </h3>
                <button type="button" wire:click="closeAllModals" class="btn-icon" style="width: 32px; height: 32px;">
                    <i data-lucide="x" style="width: 16px; height: 16px;"></i>
                </button>
            </div>

            <form wire:submit.prevent="submitEditProfile" style="display: flex; flex-direction: column; gap: 14px;">
                <!-- Foto Profil Upload -->
                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 4px;">Foto Profil:</label>
                    <input type="file" wire:model="editAvatarFile" accept="image/*" class="input-field" style="padding: 5px; height: 38px;" />
                    <span style="font-size: 11px; color: var(--color-text-muted);">Format: JPG, PNG, WEBP (Maks 5MB)</span>
                    <div wire:loading wire:target="editAvatarFile" style="font-size: 11px; color: var(--color-primary); font-weight: 600; margin-top: 4px;">
                        Mengunggah foto sementara...
                    </div>
                    @error('editAvatarFile')
                        <div style="font-size: 11px; color: #DC2626; margin-top: 4px; font-weight: 600;">{{ $message }}</div>
                    @enderror
                    @if ($editAvatarFile)
                        <div style="margin-top: 6px; font-size: 11.5px; color: var(--color-success); font-weight: 700;">
                            Foto siap diunggah: {{ $editAvatarFile->getClientOriginalName() }}
                        </div>
                    @endif
                </div>

                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 4px;">Bio Perkenalan & Deskripsi Diri:</label>
                    <textarea wire:model="editBio" rows="3" class="textarea-field" placeholder="Ceritakan latar belakang, fokus studi, dan motivasi kolaborasi Anda..."></textarea>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px;">
                    <div>
                        <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 4px;">Program Studi:</label>
                        <select wire:model="editProdi" required class="input-field" style="height: 38px;">
                            <option value="TRPL">TRPL</option>
                            <option value="TRI">TRI</option>
                            <option value="TRE">TRE</option>
                            <option value="MI">MI</option>
                        </select>
                    </div>

                    <div>
                        <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 4px;">Status Ketersediaan Waktu:</label>
                        <select wire:model="editAvailability" class="input-field" style="height: 38px;">
                            <option value="tersedia">Tersedia (Siap Kolaborasi)</option>
                            <option value="terbatas">Terbatas (Waktu Fleksibel)</option>
                            <option value="sibuk">Sibuk (Fokus Proyek Lain)</option>
                        </select>
                    </div>
                </div>

                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 4px;">IPK Terakhir (Skala 0.00 - 4.00, Interval 0.01):</label>
                    <select wire:model="editGpa" class="input-field" style="height: 38px;">
                        @for($g = 400; $g >= 0; $g--)
                            @php $valStr = number_format($g / 100, 2, '.', ''); @endphp
                            <option value="{{ $valStr }}">{{ $valStr }}</option>
                        @endfor
                    </select>
                    @error('editGpa')
                        <div style="font-size: 11px; color: #DC2626; font-weight: 600; margin-top: 2px;">{{ $message }}</div>
                    @enderror
                </div>

                <!-- Keahlian Utama (Multi-select) -->
                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 4px;">
                        Keahlian Utama (Pilih dari 9 Keahlian Resmi):
                    </label>
                    
                    {{-- Selected Skills Chips --}}
                    <div style="display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 8px; min-height: 28px;">
                        @forelse($editSkills as $skill)
                            <span class="badge badge-primary" style="font-size: 11.5px; padding: 4px 10px; display: inline-flex; align-items: center; gap: 6px;">
                                {{ $skill }}
                                <button type="button" wire:click="removeEditSkill('{{ $skill }}')" style="background: none; border: none; color: inherit; cursor: pointer; font-size: 13px; line-height: 1; padding: 0;">
                                    &times;
                                </button>
                            </span>
                        @empty
                            <span style="font-size: 11.5px; color: var(--color-text-muted); font-style: italic;">
                                Belum ada keahlian yang dipilih. Silakan klik pilihan di bawah.
                            </span>
                        @endforelse
                    </div>

                    {{-- 9 Official Skills Selector --}}
                    <div style="display: flex; flex-wrap: wrap; gap: 6px; padding: 8px; background: #F8FAFC; border: 1px solid var(--color-border); border-radius: 8px;">
                        @foreach($officialSkills as $optSkill)
                            @php $isSelected = in_array($optSkill, $editSkills); @endphp
                            <button
                                type="button"
                                wire:click="toggleEditSkill('{{ $optSkill }}')"
                                style="font-size: 11px; padding: 4px 10px; border-radius: 6px; cursor: pointer; font-weight: 600; transition: all 0.15s ease; {{ $isSelected ? 'background: var(--color-primary); color: #FFF; border: 1px solid var(--color-primary);' : 'background: #FFF; color: var(--color-text-primary); border: 1px solid var(--color-border);' }}"
                            >
                                {{ $isSelected ? '✓ ' : '+ ' }}{{ $optSkill }}
                            </button>
                        @endforeach
                    </div>
                </div>

                <div>
                    <label style="font-size: 12px; font-weight: 700; display: block; margin-bottom: 4px;">Tautan Eksternal (GitHub / LinkedIn / Website, pisahkan koma):</label>
                    <input type="text" wire:model="editLinksInput" class="input-field" style="height: 38px;" placeholder="https://github.com/username, https://linkedin.com/in/username" />
                </div>

                <!-- Tambah Portofolio -->
                <div style="padding: 12px; background: #F8FAFC; border: 1px solid var(--color-border); border-radius: 10px;">
                    <label style="font-size: 12px; font-weight: 800; display: block; margin-bottom: 6px;">Tambah Berkas Portofolio Baru (Opsional):</label>
                    <div style="display: grid; grid-template-columns: 1fr; gap: 8px;">
                        <input type="file" wire:model="editPortfolioFile" accept=".pdf,.doc,.docx,.zip,image/*" class="input-field" style="padding: 5px; height: 38px;" />
                        <span style="font-size: 11px; color: var(--color-text-muted);">Format: PDF, DOCX, ZIP, JPG, PNG (Maks 10MB)</span>
                        <div wire:loading wire:target="editPortfolioFile" style="font-size: 11px; color: var(--color-primary); font-weight: 600;">
                            Mengunggah berkas portofolio sementara...
                        </div>
                        @error('editPortfolioFile')
                            <div style="font-size: 11px; color: #DC2626; font-weight: 600;">{{ $message }}</div>
                        @enderror
                        @if ($editPortfolioFile)
                            <div style="font-size: 11.5px; color: var(--color-success); font-weight: 700;">
                                Berkas siap diunggah: {{ $editPortfolioFile->getClientOriginalName() }}
                            </div>
                        @endif
                        <input type="text" wire:model="editPortfolioTitle" placeholder="Judul Portofolio / Proyek" class="input-field" style="height: 36px;" />
                        <input type="text" wire:model="editPortfolioLink" placeholder="Atau cantumkan URL Tautan (opsional jika upload berkas)" class="input-field" style="height: 36px;" />
                        <input type="text" wire:model="editPortfolioDesc" placeholder="Keterangan singkat luaran portofolio..." class="input-field" style="height: 36px;" />
                    </div>
                </div>

                <div style="display: flex; justify-content: flex-end; gap: 10px; margin-top: 8px;">
                    <button type="button" wire:click="closeAllModals" class="btn btn-sm btn-outline">Batal</button>
                    <button type="submit" class="btn btn-sm btn-primary">Simpan Perubahan Profil</button>
                </div>
            </form>
        </div>
    </div>
@endif

<!-- ==========================================
     7. FILTER DRAWER MODAL (Discovery)
     ========================================== -->
@if($isFilterDrawerOpen)
    <div class="modal-overlay" wire:click.self="toggleFilterDrawer">
        <div class="modal-content" style="max-width: 440px; padding: 24px;">
            <div style="display: flex; align-items: center; justify-content: space-between; border-bottom: 1px solid var(--color-border); padding-bottom: 12px; margin-bottom: 16px;">
                <div style="display: flex; align-items: center; gap: 8px;">
                    <i data-lucide="sliders-horizontal" style="width: 18px; height: 18px; color: var(--color-primary);"></i>
                    <h3 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary);">
                        Filter Pencarian Proyek
                    </h3>
                </div>
                <button type="button" wire:click="toggleFilterDrawer" class="btn-icon" style="width: 32px; height: 32px;">
                    <i data-lucide="x" style="width: 16px; height: 16px;"></i>
                </button>
            </div>

            <div style="display: flex; flex-direction: column; gap: 16px; margin-bottom: 20px;">
                <div>
                    <label style="font-size: 12.5px; font-weight: 700; color: var(--color-text-secondary); display: block; margin-bottom: 6px;">
                        Target Program Studi:
                    </label>
                    <select wire:model.live="filterProgram" class="input-field" style="height: 40px; font-size: 13px;">
                        <option value="Semua">Semua Program Studi</option>
                        <option value="Teknik Informatika">Teknik Informatika</option>
                        <option value="Sistem Informasi">Sistem Informasi</option>
                        <option value="Teknik Komputer">Teknik Komputer</option>
                        <option value="Desain Komunikasi Visual">Desain Komunikasi Visual</option>
                    </select>
                </div>

                <div>
                    <label style="font-size: 12.5px; font-weight: 700; color: var(--color-text-secondary); display: block; margin-bottom: 6px;">
                        Target Angkatan (Cohort):
                    </label>
                    <select wire:model.live="filterCohort" class="input-field" style="height: 40px; font-size: 13px;">
                        <option value="Semua">Semua Angkatan</option>
                        <option value="2021">Angkatan 2021</option>
                        <option value="2022">Angkatan 2022</option>
                        <option value="2023">Angkatan 2023</option>
                        <option value="2024">Angkatan 2024</option>
                    </select>
                </div>

                <div>
                    <label style="font-size: 12.5px; font-weight: 700; color: var(--color-text-secondary); display: block; margin-bottom: 6px;">
                        Status Lowongan:
                    </label>
                    <select wire:model.live="filterStatus" class="input-field" style="height: 40px; font-size: 13px;">
                        <option value="Semua">Semua Status</option>
                        <option value="Buka">Hanya yang Masih Buka Slot</option>
                        <option value="Penuh">Kuota Sudah Penuh</option>
                    </select>
                </div>
            </div>

            <div style="display: flex; justify-content: space-between; align-items: center; border-top: 1px solid var(--color-border); padding-top: 14px;">
                <button type="button" wire:click="resetDiscoveryFilters" class="btn btn-sm btn-outline" style="color: var(--color-error); border-color: #FECACA;">
                    Reset Filter
                </button>
                <button type="button" wire:click="toggleFilterDrawer" class="btn btn-sm btn-primary">
                    Terapkan Filter
                </button>
            </div>
        </div>
    </div>
@endif

<!-- ==========================================
     8. CERTIFICATE ZOOM MODAL
     ========================================== -->
@if($selectedCertificateItem)
    <div class="modal-overlay" wire:click.self="closeAllModals">
        <div class="modal-content" style="max-width: 600px; padding: 24px;">
            <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 14px;">
                <h3 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary);">
                    {{ $selectedCertificateItem['title'] ?? 'Sertifikat' }}
                </h3>
                <button type="button" wire:click="closeAllModals" class="btn-icon" style="width: 32px; height: 32px;">
                    <i data-lucide="x" style="width: 16px; height: 16px;"></i>
                </button>
            </div>

            @if(!empty($selectedCertificateItem['imageUrl']))
                <div style="border-radius: 12px; overflow: hidden; margin-bottom: 14px; border: 1px solid var(--color-border);">
                    <img src="{{ $selectedCertificateItem['imageUrl'] }}" alt="Certificate" style="width: 100%; height: auto; max-height: 400px; object-fit: contain;" />
                </div>
            @endif

            <p style="font-size: 13px; color: var(--color-text-secondary); line-height: 1.5; margin-bottom: 14px;">
                {{ $selectedCertificateItem['description'] ?? '' }}
            </p>

            <div style="display: flex; justify-content: flex-end;">
                <button type="button" wire:click="closeAllModals" class="btn btn-sm btn-outline">Tutup</button>
            </div>
        </div>
    </div>
@endif

<!-- ==========================================
     9. COMPETITION DETAIL MODAL
     ========================================== -->
@if($selectedCompetitionId)
    @php
        $comp = \App\Models\Competition::with('teams')->find($selectedCompetitionId);
    @endphp
    @if($comp)
        @php
            $isBookmarked = in_array($comp->id, $bookmarkedCompIds);
            $hasReminder = in_array($comp->id, $reminderCompIds);
        @endphp
        <div class="modal-overlay" wire:click.self="closeAllModals">
            <div class="modal-content" style="max-width: 640px; padding: 26px; max-height: 90vh; overflow-y: auto;">
                <div style="display: flex; align-items: flex-start; justify-content: space-between; margin-bottom: 16px;">
                    <div>
                        <span class="badge badge-sky" style="margin-bottom: 6px;">{{ $comp->category }}</span>
                        <h2 style="font-size: 19px; font-weight: 900; color: var(--color-text-primary);">
                            {{ $comp->title }}
                        </h2>
                        <p style="font-size: 12.5px; color: var(--color-text-secondary); margin-top: 2px;">
                            Penyelenggara: <strong>{{ $comp->organizer }}</strong> • Batas: {{ date('d M Y', strtotime($comp->deadline)) }}
                        </p>
                    </div>

                    <div style="display: flex; align-items: center; gap: 6px;">
                        <button
                            type="button"
                            wire:click="toggleCompetitionBookmark('{{ $comp->id }}')"
                            class="btn-icon"
                            style="width: 32px; height: 32px; color: {{ $isBookmarked ? 'var(--color-primary)' : 'inherit' }};"
                        >
                            <i data-lucide="bookmark" style="width: 15px; height: 15px; {{ $isBookmarked ? 'fill: currentColor;' : '' }}"></i>
                        </button>
                        <button type="button" wire:click="closeAllModals" class="btn-icon" style="width: 32px; height: 32px;">
                            <i data-lucide="x" style="width: 16px; height: 16px;"></i>
                        </button>
                    </div>
                </div>

                @if($comp->poster_url)
                    <div style="height: 200px; border-radius: 14px; overflow: hidden; margin-bottom: 16px; border: 1px solid var(--color-border);">
                        <img src="{{ $comp->poster_url }}" alt="Poster" style="width: 100%; height: 100%; object-fit: cover;" />
                    </div>
                @endif

                <p style="font-size: 13.5px; color: var(--color-text-secondary); line-height: 1.55; margin-bottom: 18px;">
                    {{ $comp->description }}
                </p>

                <!-- Teams registered -->
                <div style="background-color: var(--color-surface-variant); padding: 14px; border-radius: 12px; margin-bottom: 20px;">
                    <div style="display: flex; justify-content: space-between; font-size: 12.5px; font-weight: 700; margin-bottom: 4px;">
                        <span>Target Tim Delegasi Kampus:</span>
                        <span style="color: var(--color-primary);">{{ $comp->registered_teams }}/{{ $comp->target_teams }} Tim</span>
                    </div>
                    <div style="font-size: 11.5px; color: var(--color-text-muted);">
                        Delegasi resmi difasilitasi oleh Koordinator PJBL Kampus.
                    </div>
                </div>

                <div style="display: flex; justify-content: space-between; align-items: center; border-top: 1px solid var(--color-border); padding-top: 16px;">
                    <button
                        type="button"
                        wire:click="toggleCompetitionReminder('{{ $comp->id }}')"
                        class="btn btn-sm btn-outline"
                        style="color: {{ $hasReminder ? 'var(--color-warning)' : 'inherit' }}; font-size: 12px;"
                    >
                        <i data-lucide="bell" style="width: 14px; height: 14px; {{ $hasReminder ? 'fill: currentColor;' : '' }}"></i>
                        <span>{{ $hasReminder ? 'Pengingat Aktif' : 'Pasang Pengingat' }}</span>
                    </button>

                    <div style="display: flex; align-items: center; gap: 8px;">
                        @if($comp->guidebook_url && $comp->guidebook_url !== '#')
                            <a
                                href="{{ $comp->guidebook_url }}"
                                target="_blank"
                                rel="noopener noreferrer"
                                class="btn btn-sm btn-outline"
                                style="font-size: 12px;"
                            >
                                <i data-lucide="file-text" style="width: 13px; height: 13px;"></i>
                                <span>Unduh Juknis</span>
                            </a>
                        @endif
                        <button type="button" wire:click="closeAllModals" class="btn btn-sm btn-primary">
                            Tutup
                        </button>
                    </div>
                </div>
            </div>
        </div>
    @endif
@endif

<!-- ==========================================
     10. DECLINE INVITATION MODAL
     ========================================== -->
@if($declineInvModalId)
    <div class="modal-overlay" wire:click.self="closeAllModals">
        <div class="modal-content" style="max-width: 480px; padding: 24px;">
            <h3 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 8px;">
                Tolak Undangan Kolaborasi Tim
            </h3>
            <p style="font-size: 12.5px; color: var(--color-text-secondary); margin-bottom: 14px;">
                Sampaikan alasan penolakan secara santun kepada inisiator proyek:
            </p>

            <div style="margin-bottom: 16px;">
                <textarea wire:model="declineInvReason" rows="3" class="textarea-field" style="font-size: 13px;"></textarea>
            </div>

            <div style="display: flex; justify-content: flex-end; gap: 10px;">
                <button type="button" wire:click="closeAllModals" class="btn btn-sm btn-outline">Batal</button>
                <button type="button" wire:click="submitDeclineInvitation" class="btn btn-sm btn-danger">
                    Konfirmasi Penolakan
                </button>
            </div>
        </div>
    </div>
@endif

<!-- ==========================================
     11. REJECT JOIN REQUEST MODAL
     ========================================== -->
@if($rejectJoinReqModalId)
    <div class="modal-overlay" wire:click.self="closeAllModals">
        <div class="modal-content" style="max-width: 480px; padding: 24px;">
            <h3 style="font-size: 16px; font-weight: 800; color: var(--color-text-primary); margin-bottom: 8px;">
                Tolak Pengajuan Lamaran
            </h3>
            <p style="font-size: 12.5px; color: var(--color-text-secondary); margin-bottom: 14px;">
                Beri catatan penjelasan kepada mahasiswa mengapa lamaran belum dapat diterima:
            </p>

            <div style="margin-bottom: 16px;">
                <textarea wire:model="rejectJoinReqReason" rows="3" class="textarea-field" style="font-size: 13px;"></textarea>
            </div>

            <div style="display: flex; justify-content: flex-end; gap: 10px;">
                <button type="button" wire:click="closeAllModals" class="btn btn-sm btn-outline">Batal</button>
                <button type="button" wire:click="submitRejectJoinReq" class="btn btn-sm btn-danger">
                    Konfirmasi Tolak Lamaran
                </button>
            </div>
        </div>
    </div>
@endif
