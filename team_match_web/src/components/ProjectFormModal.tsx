import React, { useState, useEffect } from 'react';
import { useApp } from '../context/AppContext';
import type { ProjectCategory } from '../types';
import { defaultWeightPresets } from '../utils/sawEngine';
import {
  X,
  Plus,
  Sliders,
  Check,
  Image as ImageIcon,
  Calendar,
  Scale,
  Upload,
} from 'lucide-react';

const CATEGORIES: ProjectCategory[] = [
  'IoT & Lingkungan',
  'EdTech',
  'Healthcare',
  'Artificial Intelligence',
  'Mobile App',
  'Sistem Informasi',
  'FinTech',
  'UI/UX Design',
  'Software Dev',
  'Data Science',
  'Business',
  'KTI',
];

const SUGGESTED_SKILLS = [
  'Backend',
  'Frontend',
  'UIUX',
  'Mobile Dev',
  'Flutter',
  'IoT',
  'Machine Learning',
  'Data Science',
  'DevOps',
  'Database / SQL',
  'System Analyst',
  'Project Manager',
  'Cyber Security',
  'Academic Writing',
  'Figma',
];

const ALL_PROGRAMS = ['TRPL', 'TRI', 'TRE', 'MI'];
const ALL_COHORTS = [2021, 2022, 2023, 2024];

const SAMPLE_POSTERS = [
  {
    title: 'Tim Kolaborasi Tech',
    url: 'https://images.unsplash.com/photo-1522071820081-009f0129c71c?w=600',
  },
  {
    title: 'Presentasi & Ideation',
    url: 'https://images.unsplash.com/photo-1531482615713-2afd69097998?w=600',
  },
  {
    title: 'Hackathon & Coding',
    url: 'https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?w=600',
  },
  {
    title: 'Hardware & IoT Platform',
    url: 'https://images.unsplash.com/photo-1518770660439-4636190af475?w=600',
  },
];

const SAW_CRITERIA_LIST = [
  { key: 'skill_match', label: 'C1: Kecocokan Keahlian (Skill Match)' },
  { key: 'interest_match', label: 'C2: Kecocokan Minat / Topik' },
  { key: 'study_program_match', label: 'C3: Kesesuaian Program Studi' },
  { key: 'availability', label: 'C4: Ketersediaan Waktu / Komitmen' },
  { key: 'experience', label: 'C5: Pengalaman & Portofolio' },
  { key: 'gpa', label: 'C6: Indeks Prestasi Kumulatif (IPK)' },
];

export const ProjectFormModal: React.FC = () => {
  const {
    isProjectFormOpen,
    setIsProjectFormOpen,
    editingProject,
    setEditingProject,
    createProject,
    updateProject,
    showToast,
  } = useApp();

  const isEditing = Boolean(editingProject && editingProject.id);

  // Form Fields
  const [title, setTitle] = useState('');
  const [description, setDescription] = useState('');
  const [category, setCategory] = useState<ProjectCategory>('IoT & Lingkungan');
  const [posterUrl, setPosterUrl] = useState<string | undefined>(undefined);
  const [memberSlots, setMemberSlots] = useState<number>(3);
  const [deadline, setDeadline] = useState<string>('');

  // Skill Slots State
  const [skillInput, setSkillInput] = useState('');
  const [skillCountInput, setSkillCountInput] = useState<number>(1);
  const [skillSlots, setSkillSlots] = useState<Record<string, number>>({
    Backend: 2,
    UIUX: 2,
  });

  // Target Programs & Cohorts
  const [targetPrograms, setTargetPrograms] = useState<string[]>(['TRPL', 'TRI']);
  const [targetCohorts, setTargetCohorts] = useState<number[]>([2022, 2023]);

  // SAW Weights Auto-balancing (Total 100% in 5% units)
  const [selectedPreset, setSelectedPreset] = useState<string>('Standar Berimbang');
  const [weights, setWeights] = useState<Record<string, number>>({
    skill_match: 0.30,
    interest_match: 0.20,
    study_program_match: 0.15,
    availability: 0.15,
    experience: 0.10,
    gpa: 0.10,
  });

  // Poster Picker Modal / Popover state
  const [isPosterPickerOpen, setIsPosterPickerOpen] = useState(false);
  const [customPosterInput, setCustomPosterInput] = useState('');
  const [isSaving, setIsSaving] = useState(false);

  // Initialization & Reset when modal opens or editingProject changes
  useEffect(() => {
    if (editingProject) {
      setTitle(editingProject.title || '');
      setDescription(editingProject.description || '');
      setCategory(
        CATEGORIES.includes(editingProject.category)
          ? editingProject.category
          : 'IoT & Lingkungan'
      );
      setPosterUrl(editingProject.posterUrl);
      setMemberSlots(editingProject.memberSlots || 3);
      setDeadline(editingProject.deadline || '');

      if (editingProject.skillSlots && Object.keys(editingProject.skillSlots).length > 0) {
        setSkillSlots({ ...editingProject.skillSlots });
      } else if (editingProject.requiredSkills && editingProject.requiredSkills.length > 0) {
        const slots: Record<string, number> = {};
        editingProject.requiredSkills.forEach((s) => {
          slots[s] = 1;
        });
        setSkillSlots(slots);
      } else {
        setSkillSlots({ Backend: 2, UIUX: 2 });
      }

      setTargetPrograms(
        editingProject.targetPrograms && editingProject.targetPrograms.length > 0
          ? [...editingProject.targetPrograms]
          : ['TRPL', 'TRI']
      );
      setTargetCohorts(
        editingProject.targetCohorts && editingProject.targetCohorts.length > 0
          ? [...editingProject.targetCohorts]
          : [2022, 2023]
      );

      if (editingProject.criteriaWeights) {
        setWeights({ ...editingProject.criteriaWeights });
        // Match preset
        let matched = 'Kustom';
        for (const [pName, pWeights] of Object.entries(defaultWeightPresets)) {
          let isMatch = true;
          for (const k of Object.keys(pWeights)) {
            if (Math.abs((pWeights[k] || 0) - (editingProject.criteriaWeights[k] || 0)) > 0.01) {
              isMatch = false;
              break;
            }
          }
          if (isMatch) {
            matched = pName;
            break;
          }
        }
        setSelectedPreset(matched);
      } else {
        setSelectedPreset('Standar Berimbang');
        setWeights({ ...defaultWeightPresets['Standar Berimbang'] });
      }
    } else {
      // Default reset matching mobile project_form_screen.dart
      setTitle('');
      setDescription('');
      setCategory('IoT & Lingkungan');
      setPosterUrl(undefined);
      setMemberSlots(3);
      // Default deadline 60 days from now
      const d = new Date();
      d.setDate(d.getDate() + 60);
      setDeadline(d.toISOString().split('T')[0]);
      setSkillSlots({ Backend: 2, UIUX: 2 });
      setTargetPrograms(['TRPL', 'TRI']);
      setTargetCohorts([2022, 2023]);
      setSelectedPreset('Standar Berimbang');
      setWeights({ ...defaultWeightPresets['Standar Berimbang'] });
      setSkillInput('');
      setSkillCountInput(1);
    }
  }, [editingProject, isProjectFormOpen]);

  if (!isProjectFormOpen) return null;

  // Add / Remove Skill Slot
  const handleAddSkillSlot = () => {
    const text = skillInput.trim();
    if (!text) {
      showToast('Ketik atau pilih keahlian terlebih dahulu!', 'error');
      return;
    }
    const count = skillCountInput > 0 ? skillCountInput : 1;
    setSkillSlots((prev) => ({
      ...prev,
      [text]: count,
    }));
    setSkillInput('');
    setSkillCountInput(1);
  };

  const handleRemoveSkillSlot = (skillName: string) => {
    setSkillSlots((prev) => {
      const copy = { ...prev };
      delete copy[skillName];
      return copy;
    });
  };

  // Toggle Target Program
  const handleToggleProgram = (prog: string) => {
    setTargetPrograms((prev) =>
      prev.includes(prog) ? prev.filter((p) => p !== prog) : [...prev, prog]
    );
  };

  // Toggle Target Cohort
  const handleToggleCohort = (cohort: number) => {
    setTargetCohorts((prev) =>
      prev.includes(cohort) ? prev.filter((c) => c !== cohort) : [...prev, cohort]
    );
  };

  // Preset Selection
  const handlePresetChange = (presetName: string) => {
    setSelectedPreset(presetName);
    if (presetName !== 'Kustom' && defaultWeightPresets[presetName]) {
      setWeights({ ...defaultWeightPresets[presetName] });
    }
  };

  // Discrete 5% Step Auto-balancing Algorithm (Identical to Flutter project_form_screen.dart:147-241)
  const handleWeightSliderChange = (key: string, valPercentage: number) => {
    setSelectedPreset('Kustom');
    const allKeys = SAW_CRITERIA_LIST.map((c) => c.key);
    const otherKeys = allKeys.filter((k) => k !== key);

    // Convert incoming value into 5% units (0 to 20 units; 1 unit = 5%)
    const newUnits = Math.min(20, Math.max(0, Math.round(valPercentage / 5)));
    const remainingUnits = 20 - newUnits;

    // Calculate current units for other criteria
    let currentOtherUnitsSum = 0;
    const currentOtherUnits: Record<string, number> = {};
    for (const k of otherKeys) {
      const u = Math.min(20, Math.max(0, Math.round(((weights[k] ?? 0.0) * 100) / 5)));
      currentOtherUnits[k] = u;
      currentOtherUnitsSum += u;
    }

    const allocatedUnits: Record<string, number> = { [key]: newUnits };

    if (remainingUnits <= 0) {
      for (const k of otherKeys) {
        allocatedUnits[k] = 0;
      }
    } else if (currentOtherUnitsSum === 0) {
      const base = Math.floor(remainingUnits / otherKeys.length);
      const rem = remainingUnits % otherKeys.length;
      for (let i = 0; i < otherKeys.length; i++) {
        allocatedUnits[otherKeys[i]] = base + (i < rem ? 1 : 0);
      }
    } else {
      let sumAllocated = 0;
      let largestKey: string | null = null;
      let maxVal = -1;

      for (const k of otherKeys) {
        const oldU = currentOtherUnits[k]!;
        const scaled = Math.round((oldU * remainingUnits) / currentOtherUnitsSum);
        allocatedUnits[k] = scaled;
        sumAllocated += scaled;
        if (scaled > maxVal) {
          maxVal = scaled;
          largestKey = k;
        }
      }

      const diff = remainingUnits - sumAllocated;
      if (diff !== 0) {
        if (diff > 0) {
          if (largestKey) {
            allocatedUnits[largestKey] = Math.min(20, allocatedUnits[largestKey] + diff);
          }
        } else {
          let toDeduct = -diff;
          const sortedKeys = [...otherKeys].sort(
            (a, b) => allocatedUnits[b] - allocatedUnits[a]
          );
          for (const k of sortedKeys) {
            if (toDeduct <= 0) break;
            const currentVal = allocatedUnits[k];
            const deduct = Math.min(currentVal, toDeduct);
            allocatedUnits[k] = currentVal - deduct;
            toDeduct -= deduct;
          }
        }
      }
    }

    // Guarantee total units equals exactly 20 (100%)
    const totalUnits = Object.values(allocatedUnits).reduce((acc, u) => acc + u, 0);
    if (totalUnits !== 20) {
      const fix = 20 - totalUnits;
      for (const k of otherKeys) {
        if (allocatedUnits[k] + fix >= 0) {
          allocatedUnits[k] += fix;
          break;
        }
      }
    }

    const newWeights: Record<string, number> = {};
    for (const k of allKeys) {
      const units = allocatedUnits[k] ?? 0;
      newWeights[k] = parseFloat((units * 0.05).toFixed(2));
    }
    setWeights(newWeights);
  };

  // Normalization to 100% (Identical to Flutter project_form_screen.dart:244-277)
  const handleNormalizeWeights = () => {
    const sum = Object.values(weights).reduce((acc, v) => acc + v, 0);
    if (sum <= 0) return;
    const keys = Object.keys(weights);
    let allocatedUnits = 0;
    const newUnits: Record<string, number> = {};
    let largestKey: string | null = null;
    let maxUnits = -1;

    for (const k of keys) {
      const currentWeight = weights[k] ?? 0.0;
      const units = Math.min(20, Math.max(0, Math.round((currentWeight / sum) * 20)));
      newUnits[k] = units;
      allocatedUnits += units;
      if (units > maxUnits) {
        maxUnits = units;
        largestKey = k;
      }
    }

    const diff = 20 - allocatedUnits;
    if (diff !== 0 && largestKey) {
      newUnits[largestKey] = Math.min(20, newUnits[largestKey] + diff);
    }

    const normalized: Record<string, number> = {};
    for (const k of keys) {
      const u = newUnits[k] ?? 0;
      normalized[k] = parseFloat((u * 0.05).toFixed(2));
    }
    setWeights(normalized);
  };

  // Total Weights Percentage Calculation & Validation
  const totalWeightVal = Object.values(weights).reduce((acc, v) => acc + v, 0);
  const totalPercentage = Math.round(totalWeightVal * 100);
  const isWeightValid = Math.abs(totalWeightVal - 1.0) <= 0.02;

  // Submit Handler matching mobile validation
  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();

    if (!title.trim()) {
      showToast('Judul proyek wajib diisi', 'error');
      return;
    }
    if (title.trim().length < 5) {
      showToast('Judul minimal 5 karakter', 'error');
      return;
    }

    if (!description.trim()) {
      showToast('Deskripsi proyek wajib diisi', 'error');
      return;
    }
    if (description.trim().length < 10) {
      showToast('Deskripsi minimal 10 karakter', 'error');
      return;
    }

    if (!memberSlots || memberSlots < 1) {
      showToast('Jumlah kuota anggota tim minimal 1 orang', 'error');
      return;
    }

    if (Object.keys(skillSlots).length === 0) {
      showToast('Minimal masukkan 1 keahlian yang dibutuhkan', 'error');
      return;
    }

    if (targetPrograms.length === 0) {
      showToast('Pilih minimal 1 target program studi', 'error');
      return;
    }

    if (!isWeightValid) {
      showToast(
        `Total bobot kriteria SAW harus 100% (Saat ini: ${totalPercentage}%).`,
        'error'
      );
      return;
    }

    setIsSaving(true);

    const requiredSkills = Object.keys(skillSlots);

    if (isEditing && editingProject) {
      updateProject(editingProject.id, {
        title: title.trim(),
        description: description.trim(),
        category,
        posterUrl,
        memberSlots,
        deadline: deadline || '2026-12-31',
        requiredSkills,
        skillSlots,
        targetPrograms,
        targetCohorts,
        criteriaWeights: weights,
      });
      showToast('Proyek berhasil diperbarui!');
    } else {
      createProject({
        title: title.trim(),
        description: description.trim(),
        category,
        posterUrl,
        memberSlots,
        deadline: deadline || '2026-12-31',
        requiredSkills,
        skillSlots,
        targetPrograms,
        targetCohorts,
        criteriaWeights: weights,
        filledSlots: 1,
        status: 'open',
      });
      showToast('Proyek baru berhasil dibuat!');
    }

    setIsSaving(false);
    setIsProjectFormOpen(false);
    setEditingProject(null);
  };

  return (
    <>
      <div className="modal-overlay" onClick={() => setIsProjectFormOpen(false)}>
        <div
          className="modal-content"
          style={{
            maxWidth: '740px',
            borderRadius: '20px',
            maxHeight: '92vh',
            display: 'flex',
            flexDirection: 'column',
          }}
          onClick={(e) => e.stopPropagation()}
        >
          {/* Modal Header */}
          <div
            style={{
              padding: '20px 24px',
              borderBottom: '1px solid var(--color-border)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              backgroundColor: '#FFFFFF',
              borderTopLeftRadius: '20px',
              borderTopRightRadius: '20px',
            }}
          >
            <div>
              <h3 style={{ fontSize: '18px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                {isEditing ? 'Edit Lowongan Proyek' : 'Buat Lowongan Proyek'}
              </h3>
              <p style={{ fontSize: '12.5px', color: 'var(--color-text-secondary)', marginTop: '2px' }}>
                Publikasikan proyek Anda agar mahasiswa lain dapat melamar dan ditemukan oleh SPK SAW
              </p>
            </div>
            <button
              type="button"
              onClick={() => setIsProjectFormOpen(false)}
              className="btn-icon"
              style={{ width: '36px', height: '36px' }}
              title="Tutup Form"
            >
              <X size={18} />
            </button>
          </div>

          {/* Form Content (Scrollable) */}
          <form
            onSubmit={handleSubmit}
            style={{
              padding: '24px',
              overflowY: 'auto',
              flex: 1,
              display: 'flex',
              flexDirection: 'column',
              gap: '20px',
            }}
          >
            {/* 1. Judul Proyek PJBL */}
            <div>
              <label style={{ display: 'block', fontSize: '13px', fontWeight: 700, marginBottom: '6px' }}>
                Judul Proyek PJBL *
              </label>
              <input
                type="text"
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                placeholder="Contoh: Sistem Cerdas Pemantau Sampah IoT"
                className="input-field"
                required
              />
            </div>

            {/* 2. Deskripsi Rencana Proyek */}
            <div>
              <label style={{ display: 'block', fontSize: '13px', fontWeight: 700, marginBottom: '6px' }}>
                Deskripsi Rencana Proyek *
              </label>
              <textarea
                value={description}
                onChange={(e) => setDescription(e.target.value)}
                placeholder="Jelaskan tujuan, ruang lingkup, dan peran yang dicari..."
                className="textarea-field"
                rows={4}
                required
              />
            </div>

            {/* 3. Poster / Pamflet Proyek (Opsional) */}
            <div>
              <label style={{ display: 'block', fontSize: '13px', fontWeight: 700, marginBottom: '6px' }}>
                Poster / Pamflet Proyek (Opsional)
              </label>

              {posterUrl ? (
                <div>
                  <div
                    style={{
                      position: 'relative',
                      width: '100%',
                      aspectRatio: '16/9',
                      borderRadius: '14px',
                      overflow: 'hidden',
                      border: '1px solid var(--color-border)',
                      backgroundColor: '#F1F5F9',
                    }}
                  >
                    <img
                      src={posterUrl}
                      alt="Preview Poster"
                      style={{ width: '100%', height: '100%', objectFit: 'cover' }}
                      onError={() => {
                        showToast('Gagal memuat URL gambar poster', 'error');
                      }}
                    />
                    <button
                      type="button"
                      onClick={() => setPosterUrl(undefined)}
                      style={{
                        position: 'absolute',
                        top: '10px',
                        right: '10px',
                        width: '32px',
                        height: '32px',
                        borderRadius: '50%',
                        backgroundColor: 'rgba(0,0,0,0.6)',
                        border: 'none',
                        color: '#FFFFFF',
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'center',
                        cursor: 'pointer',
                        transition: 'background-color 0.2s',
                      }}
                      title="Hapus Poster"
                    >
                      <X size={18} />
                    </button>
                  </div>
                  <button
                    type="button"
                    onClick={() => {
                      setCustomPosterInput(posterUrl || '');
                      setIsPosterPickerOpen(true);
                    }}
                    className="btn btn-outline"
                    style={{ marginTop: '8px', fontSize: '12.5px', padding: '6px 14px' }}
                  >
                    <ImageIcon size={14} />
                    <span>Ganti Poster</span>
                  </button>
                </div>
              ) : (
                <div
                  onClick={() => {
                    setCustomPosterInput('');
                    setIsPosterPickerOpen(true);
                  }}
                  style={{
                    height: '100px',
                    width: '100%',
                    borderRadius: '14px',
                    border: '1.5px dashed var(--color-primary-light)',
                    backgroundColor: '#F8FAFC',
                    display: 'flex',
                    flexDirection: 'column',
                    alignItems: 'center',
                    justifyContent: 'center',
                    cursor: 'pointer',
                    transition: 'all 0.2s ease',
                  }}
                  onMouseEnter={(e) => {
                    e.currentTarget.style.borderColor = 'var(--color-primary)';
                    e.currentTarget.style.backgroundColor = 'var(--color-primary-pale)';
                  }}
                  onMouseLeave={(e) => {
                    e.currentTarget.style.borderColor = 'var(--color-primary-light)';
                    e.currentTarget.style.backgroundColor = '#F8FAFC';
                  }}
                >
                  <ImageIcon size={26} color="var(--color-primary)" />
                  <span
                    style={{
                      fontSize: '13px',
                      fontWeight: 700,
                      color: 'var(--color-primary)',
                      marginTop: '6px',
                    }}
                  >
                    Upload Poster / Pamflet Lowongan (Opsional)
                  </span>
                  <span style={{ fontSize: '11.5px', color: 'var(--color-text-secondary)', marginTop: '2px' }}>
                    Pilih template atau masukkan URL gambar pamflet
                  </span>
                </div>
              )}
            </div>

            {/* 4. Kategori Proyek & 5. Jumlah Kuota Anggota Tim */}
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '16px' }}>
              <div>
                <label style={{ display: 'block', fontSize: '13px', fontWeight: 700, marginBottom: '6px' }}>
                  Kategori Proyek *
                </label>
                <select
                  value={category}
                  onChange={(e) => setCategory(e.target.value as ProjectCategory)}
                  className="input-field"
                  style={{ cursor: 'pointer' }}
                >
                  {CATEGORIES.map((cat) => (
                    <option key={cat} value={cat}>
                      {cat}
                    </option>
                  ))}
                </select>
              </div>

              <div>
                <label style={{ display: 'block', fontSize: '13px', fontWeight: 700, marginBottom: '6px' }}>
                  Jumlah Kuota Anggota Tim *
                </label>
                <div style={{ position: 'relative' }}>
                  <input
                    type="number"
                    min={1}
                    max={15}
                    value={memberSlots}
                    onChange={(e) => setMemberSlots(parseInt(e.target.value) || 1)}
                    placeholder="Contoh: 3"
                    className="input-field"
                    style={{ paddingRight: '60px' }}
                    required
                  />
                  <span
                    style={{
                      position: 'absolute',
                      right: '14px',
                      top: '50%',
                      transform: 'translateY(-50%)',
                      fontSize: '13px',
                      color: 'var(--color-text-secondary)',
                      pointerEvents: 'none',
                      fontWeight: 600,
                    }}
                  >
                    Orang
                  </span>
                </div>
              </div>
            </div>

            {/* 6. Keahlian Yang Dibutuhkan (Visual Mockup Match) */}
            <div>
              <label style={{ display: 'block', fontSize: '13px', fontWeight: 700, marginBottom: '8px' }}>
                Keahlian Yang Dibutuhkan *
              </label>

              <div
                style={{
                  backgroundColor: 'var(--color-surface-variant)',
                  borderRadius: '16px',
                  border: '1px solid var(--color-border)',
                  padding: '16px',
                  boxShadow: '0 2px 8px rgba(0,0,0,0.03)',
                }}
              >
                {/* Input Row: Dropdown/text for Skill, input for count, and '+' button */}
                <div style={{ display: 'flex', gap: '8px', marginBottom: '14px' }}>
                  <div style={{ flex: 1, position: 'relative' }}>
                    <input
                      type="text"
                      list="project-suggested-skills"
                      value={skillInput}
                      onChange={(e) => setSkillInput(e.target.value)}
                      placeholder="Pilih atau ketik keahlian (cth: Backend, UIUX)..."
                      className="input-field"
                      style={{ backgroundColor: '#FFFFFF' }}
                      onKeyDown={(e) => {
                        if (e.key === 'Enter') {
                          e.preventDefault();
                          handleAddSkillSlot();
                        }
                      }}
                    />
                    <datalist id="project-suggested-skills">
                      {SUGGESTED_SKILLS.map((s) => (
                        <option key={s} value={s} />
                      ))}
                    </datalist>
                  </div>

                  <div style={{ width: '95px', position: 'relative' }}>
                    <input
                      type="number"
                      min={1}
                      max={10}
                      value={skillCountInput}
                      onChange={(e) => setSkillCountInput(parseInt(e.target.value) || 1)}
                      className="input-field"
                      style={{ textAlign: 'center', backgroundColor: '#FFFFFF', paddingRight: '36px' }}
                      title="Jumlah kuota orang untuk keahlian ini"
                      onKeyDown={(e) => {
                        if (e.key === 'Enter') {
                          e.preventDefault();
                          handleAddSkillSlot();
                        }
                      }}
                    />
                    <span
                      style={{
                        position: 'absolute',
                        right: '10px',
                        top: '50%',
                        transform: 'translateY(-50%)',
                        fontSize: '12px',
                        color: 'var(--color-text-secondary)',
                        fontWeight: 600,
                        pointerEvents: 'none',
                      }}
                    >
                      Org
                    </span>
                  </div>

                  <button
                    type="button"
                    onClick={handleAddSkillSlot}
                    className="btn btn-primary"
                    style={{ padding: '0 16px', height: '42px', flexShrink: 0 }}
                    title="Tambah Keahlian"
                  >
                    <Plus size={18} />
                    <span>Tambah</span>
                  </button>
                </div>

                {/* Skill List with Underline Divider */}
                {Object.keys(skillSlots).length === 0 ? (
                  <div
                    style={{
                      textAlign: 'center',
                      padding: '16px 0',
                      fontSize: '12.5px',
                      color: 'var(--color-text-secondary)',
                    }}
                  >
                    Belum ada keahlian ditambahkan. Pilih atau ketik skill di atas lalu klik +
                  </div>
                ) : (
                  <div style={{ display: 'flex', flexDirection: 'column' }}>
                    {Object.entries(skillSlots).map(([sName, sCount]) => (
                      <div
                        key={sName}
                        style={{
                          display: 'flex',
                          alignItems: 'center',
                          justifyContent: 'space-between',
                          padding: '10px 4px',
                          borderBottom: '1.5px solid #1E293B',
                        }}
                      >
                        <span style={{ fontSize: '14.5px', fontWeight: 600, color: 'var(--color-text-primary)' }}>
                          {sName}
                        </span>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                          <span style={{ fontSize: '13.5px', fontWeight: 600, color: '#334155' }}>
                            {sCount} Orang
                          </span>
                          <button
                            type="button"
                            onClick={() => handleRemoveSkillSlot(sName)}
                            style={{
                              background: 'transparent',
                              border: 'none',
                              color: 'var(--color-text-secondary)',
                              cursor: 'pointer',
                              padding: '4px',
                              display: 'flex',
                              alignItems: 'center',
                              borderRadius: '4px',
                            }}
                            title={`Hapus ${sName}`}
                          >
                            <X size={16} />
                          </button>
                        </div>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </div>

            {/* 7. Target Program Studi Chips */}
            <div>
              <label style={{ display: 'block', fontSize: '13px', fontWeight: 700, marginBottom: '8px' }}>
                Target Program Studi *
              </label>
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: '8px' }}>
                {ALL_PROGRAMS.map((prog) => {
                  const isSelected = targetPrograms.includes(prog);
                  return (
                    <button
                      key={prog}
                      type="button"
                      onClick={() => handleToggleProgram(prog)}
                      style={{
                        padding: '7px 16px',
                        borderRadius: '999px',
                        border: isSelected ? '1.5px solid var(--color-primary)' : '1px solid var(--color-border)',
                        backgroundColor: isSelected ? 'var(--color-primary)' : '#FFFFFF',
                        color: isSelected ? '#FFFFFF' : 'var(--color-text-primary)',
                        fontSize: '13px',
                        fontWeight: 700,
                        cursor: 'pointer',
                        transition: 'all 0.15s ease',
                      }}
                    >
                      {prog}
                    </button>
                  );
                })}
              </div>
            </div>

            {/* 8. Target Tahun Angkatan Chips */}
            <div>
              <label style={{ display: 'block', fontSize: '13px', fontWeight: 700, marginBottom: '8px' }}>
                Target Tahun Angkatan *
              </label>
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: '8px' }}>
                {ALL_COHORTS.map((cohort) => {
                  const isSelected = targetCohorts.includes(cohort);
                  return (
                    <button
                      key={cohort}
                      type="button"
                      onClick={() => handleToggleCohort(cohort)}
                      style={{
                        padding: '7px 16px',
                        borderRadius: '999px',
                        border: isSelected ? '1.5px solid var(--color-primary)' : '1px solid var(--color-border)',
                        backgroundColor: isSelected ? 'var(--color-primary)' : '#FFFFFF',
                        color: isSelected ? '#FFFFFF' : 'var(--color-text-primary)',
                        fontSize: '13px',
                        fontWeight: 700,
                        cursor: 'pointer',
                        transition: 'all 0.15s ease',
                      }}
                    >
                      Angkatan {cohort}
                    </button>
                  );
                })}
              </div>
            </div>

            {/* 9. Batas Waktu Pendaftaran (Opsional) */}
            <div>
              <label style={{ display: 'block', fontSize: '13px', fontWeight: 700, marginBottom: '6px' }}>
                Batas Waktu Pendaftaran (Opsional)
              </label>
              <div style={{ position: 'relative' }}>
                <input
                  type="date"
                  value={deadline}
                  onChange={(e) => setDeadline(e.target.value)}
                  className="input-field"
                  style={{ cursor: 'pointer' }}
                />
                <Calendar
                  size={18}
                  color="var(--color-primary)"
                  style={{
                    position: 'absolute',
                    right: '14px',
                    top: '50%',
                    transform: 'translateY(-50%)',
                    pointerEvents: 'none',
                  }}
                />
              </div>
            </div>

            <hr style={{ border: 'none', borderTop: '1px solid var(--color-border)', margin: '8px 0' }} />

            {/* 10. Prioritas Rekomendasi (SPK SAW) */}
            <div
              style={{
                backgroundColor: 'var(--color-primary-pale)',
                border: '1.5px solid var(--color-primary-light)',
                borderRadius: '16px',
                padding: '20px',
              }}
            >
              <div
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'space-between',
                  marginBottom: '10px',
                }}
              >
                <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                  <div
                    style={{
                      padding: '6px',
                      backgroundColor: 'rgba(37, 99, 235, 0.12)',
                      borderRadius: '8px',
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                    }}
                  >
                    <Sliders size={18} color="var(--color-primary)" />
                  </div>
                  <span style={{ fontSize: '14.5px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                    Prioritas Rekomendasi
                  </span>
                </div>

                <div
                  style={{
                    padding: '4px 12px',
                    borderRadius: '12px',
                    border: `1px solid ${isWeightValid ? 'var(--color-secondary)' : 'var(--color-error)'}`,
                    backgroundColor: isWeightValid
                      ? 'rgba(16, 185, 129, 0.12)'
                      : 'rgba(239, 68, 68, 0.12)',
                    color: isWeightValid ? 'var(--color-secondary)' : 'var(--color-error)',
                    fontSize: '12.5px',
                    fontWeight: 800,
                  }}
                >
                  Total: {totalPercentage}%
                </div>
              </div>

              <p style={{ fontSize: '12px', color: 'var(--color-text-secondary)', lineHeight: 1.45, marginBottom: '14px' }}>
                Sesuaikan kriteria prioritas calon anggota dengan kelipatan 5% (Total 100%). Misalnya untuk proyek lomba, prioritaskan IPK di atas pengalaman.
              </p>

              {/* Template Cepat */}
              <div style={{ marginBottom: '14px' }}>
                <span style={{ fontSize: '12px', fontWeight: 700, color: 'var(--color-text-secondary)', display: 'block', marginBottom: '8px' }}>
                  Pilih Template Cepat:
                </span>
                <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
                  {Object.keys(defaultWeightPresets).map((preset) => {
                    const isSelected = selectedPreset === preset;
                    return (
                      <button
                        key={preset}
                        type="button"
                        onClick={() => handlePresetChange(preset)}
                        style={{
                          padding: '6px 12px',
                          borderRadius: '8px',
                          border: isSelected
                            ? '1.5px solid var(--color-primary)'
                            : '1px solid var(--color-border)',
                          backgroundColor: isSelected ? 'var(--color-primary)' : '#FFFFFF',
                          color: isSelected ? '#FFFFFF' : 'var(--color-text-primary)',
                          fontSize: '12px',
                          fontWeight: 600,
                          cursor: 'pointer',
                        }}
                      >
                        {preset}
                      </button>
                    );
                  })}
                  <button
                    type="button"
                    onClick={() => setSelectedPreset('Kustom')}
                    style={{
                      padding: '6px 12px',
                      borderRadius: '8px',
                      border: selectedPreset === 'Kustom'
                        ? '1.5px solid var(--color-primary)'
                        : '1px solid var(--color-border)',
                      backgroundColor: selectedPreset === 'Kustom' ? 'var(--color-primary)' : '#FFFFFF',
                      color: selectedPreset === 'Kustom' ? '#FFFFFF' : 'var(--color-text-primary)',
                      fontSize: '12px',
                      fontWeight: 600,
                      cursor: 'pointer',
                    }}
                  >
                    Kustom
                  </button>
                </div>
              </div>

              {/* Criteria Sliders (5% Snapping) */}
              <div
                style={{
                  backgroundColor: '#FFFFFF',
                  borderRadius: '12px',
                  border: '1px solid var(--color-border)',
                  padding: '14px',
                  display: 'flex',
                  flexDirection: 'column',
                  gap: '10px',
                }}
              >
                {SAW_CRITERIA_LIST.map((c) => {
                  const weightVal = weights[c.key] ?? 0;
                  const percent = Math.round(weightVal * 100);

                  return (
                    <div key={c.key}>
                      <div
                        style={{
                          display: 'flex',
                          alignItems: 'center',
                          justifyContent: 'space-between',
                          marginBottom: '4px',
                        }}
                      >
                        <span style={{ fontSize: '13px', fontWeight: 600, color: 'var(--color-text-primary)' }}>
                          {c.label}
                        </span>
                        <span
                          style={{
                            padding: '2px 8px',
                            backgroundColor: 'var(--color-primary-pale)',
                            color: 'var(--color-primary)',
                            borderRadius: '6px',
                            fontSize: '12px',
                            fontWeight: 800,
                          }}
                        >
                          {percent}%
                        </span>
                      </div>
                      <input
                        type="range"
                        min={0}
                        max={100}
                        step={5}
                        value={percent}
                        onChange={(e) => handleWeightSliderChange(c.key, parseInt(e.target.value) || 0)}
                        style={{
                          width: '100%',
                          accentColor: 'var(--color-primary)',
                          cursor: 'pointer',
                          height: '5px',
                        }}
                      />
                    </div>
                  );
                })}
              </div>

              {/* Normalization Button if not balanced */}
              {!isWeightValid && (
                <div style={{ marginTop: '12px' }}>
                  <button
                    type="button"
                    onClick={handleNormalizeWeights}
                    className="btn btn-outline"
                    style={{
                      width: '100%',
                      justifyContent: 'center',
                      fontSize: '12.5px',
                      color: 'var(--color-primary)',
                      borderColor: 'var(--color-primary)',
                      backgroundColor: '#FFFFFF',
                    }}
                  >
                    <Scale size={16} />
                    <span>Normalisasi Otomatis ke 100%</span>
                  </button>
                </div>
              )}
            </div>

            {/* Form Actions */}
            <div
              style={{
                display: 'flex',
                justifyContent: 'flex-end',
                gap: '12px',
                paddingTop: '8px',
              }}
            >
              <button
                type="button"
                onClick={() => setIsProjectFormOpen(false)}
                className="btn btn-outline"
                style={{ padding: '10px 20px' }}
                disabled={isSaving}
              >
                Batal
              </button>
              <button
                type="submit"
                className="btn btn-primary"
                style={{ padding: '10px 24px' }}
                disabled={isSaving}
              >
                <Check size={18} />
                <span>{isEditing ? 'Simpan Perubahan' : 'Terbitkan Lowongan Proyek'}</span>
              </button>
            </div>
          </form>
        </div>
      </div>

      {/* Poster / Pamflet Picker Popover Dialog (Matching Flutter Bottom Sheet lines 323-462) */}
      {isPosterPickerOpen && (
        <div
          className="modal-overlay"
          style={{ zIndex: 1100 }}
          onClick={() => setIsPosterPickerOpen(false)}
        >
          <div
            className="modal-content"
            style={{ maxWidth: '580px', padding: '24px', borderRadius: '20px' }}
            onClick={(e) => e.stopPropagation()}
          >
            <div
              style={{
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                marginBottom: '16px',
              }}
            >
              <h4 style={{ fontSize: '16px', fontWeight: 800 }}>Poster / Pamflet Lowongan</h4>
              <button
                type="button"
                onClick={() => setIsPosterPickerOpen(false)}
                className="btn-icon"
                style={{ width: '32px', height: '32px' }}
              >
                <X size={16} />
              </button>
            </div>

            {/* File Upload Option */}
            <div style={{ marginBottom: '18px' }}>
              <label
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  gap: '8px',
                  padding: '12px 16px',
                  borderRadius: '12px',
                  border: '1.5px dashed var(--color-primary)',
                  backgroundColor: 'var(--color-primary-pale)',
                  color: 'var(--color-primary)',
                  fontWeight: 700,
                  fontSize: '13px',
                  cursor: 'pointer',
                  transition: 'all 0.2s',
                }}
              >
                <Upload size={16} />
                <span>Upload Pamflet / Foto dari Komputer</span>
                <input
                  type="file"
                  accept="image/*"
                  style={{ display: 'none' }}
                  onChange={(e) => {
                    const file = e.target.files?.[0];
                    if (file) {
                      if (file.size > 5 * 1024 * 1024) {
                        showToast('Ukuran berkas maksimal 5 MB', 'error');
                        return;
                      }
                      const reader = new FileReader();
                      reader.onload = (event) => {
                        const result = event.target?.result as string;
                        if (result) {
                          setPosterUrl(result);
                          setIsPosterPickerOpen(false);
                          showToast('Foto pamflet berhasil diunggah!');
                        }
                      };
                      reader.readAsDataURL(file);
                    }
                  }}
                />
              </label>
            </div>

            <p style={{ fontSize: '13px', color: 'var(--color-text-secondary)', marginBottom: '12px' }}>
              Atau pilih template poster relevan:
            </p>

            <div
              style={{
                display: 'grid',
                gridTemplateColumns: 'repeat(2, 1fr)',
                gap: '10px',
                marginBottom: '20px',
              }}
            >
              {SAMPLE_POSTERS.map((sample, idx) => (
                <div
                  key={idx}
                  onClick={() => {
                    setPosterUrl(sample.url);
                    setIsPosterPickerOpen(false);
                    showToast('Template poster dipilih!');
                  }}
                  style={{
                    cursor: 'pointer',
                    borderRadius: '10px',
                    overflow: 'hidden',
                    border:
                      posterUrl === sample.url
                        ? '3px solid var(--color-primary)'
                        : '1.5px solid var(--color-border)',
                    position: 'relative',
                    aspectRatio: '16/9',
                    backgroundColor: '#F1F5F9',
                  }}
                >
                  <img
                    src={sample.url}
                    alt={sample.title}
                    style={{ width: '100%', height: '100%', objectFit: 'cover' }}
                  />
                  <div
                    style={{
                      position: 'absolute',
                      bottom: 0,
                      left: 0,
                      right: 0,
                      backgroundColor: 'rgba(0,0,0,0.6)',
                      padding: '4px 8px',
                      color: '#FFFFFF',
                      fontSize: '11px',
                      fontWeight: 600,
                    }}
                  >
                    {sample.title}
                  </div>
                </div>
              ))}
            </div>

            <p style={{ fontSize: '13px', color: 'var(--color-text-secondary)', marginBottom: '8px' }}>
              Atau masukkan URL gambar / pamflet online:
            </p>
            <div style={{ display: 'flex', gap: '8px' }}>
              <input
                type="url"
                value={customPosterInput}
                onChange={(e) => setCustomPosterInput(e.target.value)}
                placeholder="https://..."
                className="input-field"
                style={{ flex: 1 }}
              />
              <button
                type="button"
                onClick={() => {
                  const trimmed = customPosterInput.trim();
                  setPosterUrl(trimmed || undefined);
                  setIsPosterPickerOpen(false);
                  if (trimmed) {
                    showToast('Poster pamflet diterapkan!');
                  }
                }}
                className="btn btn-primary"
              >
                Terapkan
              </button>
            </div>
          </div>
        </div>
      )}
    </>
  );
};
