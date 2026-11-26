import React, { useState } from 'react';
import { useApp } from '../context/AppContext';
import type { StudentProfile } from '../types';
import {
  X,
  Share2,
  Bookmark,
  Users,
  Sparkles,
  MessageSquare,
  Maximize2,
  Clock,
  CheckCircle2,
  XCircle,
  Hourglass,
  MoreVertical,
  Edit,
  Lock,
  Unlock,
  Trash2,
  School,
  Send,
  Info,
} from 'lucide-react';

export const ProjectDetailModal: React.FC = () => {
  const {
    selectedProjectId,
    setSelectedProjectId,
    projects,
    currentProfile,
    allProfiles,
    joinRequests,
    applyToProject,
    cancelJoinRequest,
    toggleBookmarkProject,
    bookmarkedProjectIds,
    updateProject,
    deleteProject,
    showToast,
    setActiveTab,
    setActiveChatPartnerId,
    setIsProjectFormOpen,
    setEditingProject,
    setSelectedCandidate,
  } = useApp();

  const [isApplying, setIsApplying] = useState(false);
  const [selectedRole, setSelectedRole] = useState('');
  const [motivationMessage, setMotivationMessage] = useState(
    'Halo, saya tertarik bergabung pada proyek ini dan memiliki keterampilan yang relevan.'
  );
  const [showPosterZoom, setShowPosterZoom] = useState(false);
  const [showOwnerMenu, setShowOwnerMenu] = useState(false);
  const [showCancelConfirm, setShowCancelConfirm] = useState(false);

  if (!selectedProjectId) return null;

  const project = projects.find((p) => p.id === selectedProjectId);
  if (!project) return null;

  const isBookmarked = bookmarkedProjectIds.includes(project.id);
  const isOwner = project.ownerId === currentProfile.id;
  const owner = allProfiles.find((p) => p.id === project.ownerId);

  // Check if current user has an application
  const existingRequest = joinRequests.find(
    (r) => r.projectId === project.id && r.studentId === currentProfile.id
  );
  const hasSentRequest = !!existingRequest && existingRequest.status !== 'rejected';
  const isPending = existingRequest?.status === 'pending';
  const isOpen = project.status === 'open';
  const remainingSlots = Math.max(0, project.memberSlots - project.filledSlots);

  // Available roles calculation
  const availableRoles = project.requiredSkills && project.requiredSkills.length > 0
    ? project.requiredSkills
    : ['Anggota Tim'];

  const handleShare = () => {
    const shareText = `Ayo bergabung di proyek "${project.title}" pada aplikasi TeamMatch! Kunjungi: https://teammatch.id/projects/${project.id}`;
    if (navigator.clipboard) {
      navigator.clipboard.writeText(shareText);
    }
    showToast(`Tautan proyek "${project.title}" berhasil disalin!`);
  };

  const handleToggleBookmark = () => {
    toggleBookmarkProject(project.id);
    showToast(
      isBookmarked
        ? 'Lowongan proyek dihapus dari simpanan'
        : 'Lowongan proyek disimpan ke profil Anda'
    );
  };

  const handleApplySubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const role = selectedRole || availableRoles[0] || 'Anggota Tim';
    if (!motivationMessage.trim()) {
      showToast('Tuliskan pesan motivasi bergabung!', 'error');
      return;
    }
    applyToProject(project.id, role, motivationMessage.trim());
    setIsApplying(false);
    showToast('Permintaan bergabung berhasil diajukan!', 'success');
  };

  const handleConfirmCancelRequest = () => {
    if (existingRequest) {
      cancelJoinRequest(existingRequest.id);
      setShowCancelConfirm(false);
      showToast('Pengajuan bergabung telah dibatalkan.');
    }
  };

  const handleChatOwner = () => {
    setSelectedProjectId(null);
    setActiveChatPartnerId(project.ownerId);
    setActiveTab('chat');
  };

  const handleOpenProfile = (studentId: string, defaultName?: string) => {
    const profile = allProfiles.find((p) => p.id === studentId);
    if (profile) {
      setSelectedCandidate(profile);
    } else {
      const fallback: StudentProfile = {
        id: studentId,
        fullName: defaultName || 'Mahasiswa Tim',
        studentNumberMock: '220101099',
        studyProgram: 'Teknik Informatika',
        cohortYear: 2022,
        bio: 'Profil anggota tim proyek.',
        skills: ['Kolaborasi', 'Problem Solving'],
        interests: ['PJBL', 'Inovasi Teknologi'],
        portfolioLinks: [],
        availability: 'Tersedia',
        projectCount: 2,
        gpa: 3.75,
      };
      setSelectedCandidate(fallback);
    }
  };

  const criteriaLabels: Record<string, string> = {
    skill_match: 'Kecocokan Keahlian (C1)',
    interest_match: 'Kecocokan Minat & Topik (C2)',
    study_program_match: 'Kesesuaian Program Studi (C3)',
    availability: 'Ketersediaan Waktu (C4)',
    experience: 'Pengalaman & Portofolio (C5)',
    gpa: 'Prestasi Akademik / IPK (C6)',
  };

  return (
    <>
      <div className="modal-overlay" onClick={() => setSelectedProjectId(null)} style={{ zIndex: 980 }}>
        <div
          className="modal-content"
          style={{ maxWidth: '680px', maxHeight: '92vh', display: 'flex', flexDirection: 'column' }}
          onClick={(e) => e.stopPropagation()}
        >
          {/* Top Header Bar (Sinkron dengan AppBar Flutter project_detail_screen.dart) */}
          <div
            style={{
              padding: '16px 20px',
              borderBottom: '1px solid var(--color-border)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              backgroundColor: '#FFFFFF',
              position: 'sticky',
              top: 0,
              zIndex: 10,
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <button
                onClick={() => setSelectedProjectId(null)}
                className="btn-icon"
                style={{ width: '34px', height: '34px' }}
                title="Tutup"
              >
                <X size={18} />
              </button>
              <h3 style={{ fontSize: '17px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                Detail Proyek PJBL
              </h3>
            </div>

            <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
              <button
                onClick={handleShare}
                className="btn-icon"
                style={{ width: '36px', height: '36px' }}
                title="Bagikan Proyek"
              >
                <Share2 size={16} />
              </button>

              <button
                onClick={handleToggleBookmark}
                className="btn-icon"
                style={{
                  width: '36px',
                  height: '36px',
                  color: isBookmarked ? 'var(--color-primary)' : 'inherit',
                  backgroundColor: isBookmarked ? 'var(--color-primary-pale)' : 'transparent',
                }}
                title={isBookmarked ? 'Hapus Simpan' : 'Simpan Proyek'}
              >
                <Bookmark size={16} fill={isBookmarked ? 'currentColor' : 'none'} />
              </button>

              {/* Owner 3-dots Menu */}
              {isOwner && (
                <div style={{ position: 'relative' }}>
                  <button
                    onClick={() => setShowOwnerMenu(!showOwnerMenu)}
                    className="btn-icon"
                    style={{ width: '36px', height: '36px' }}
                    title="Menu Pemilik"
                  >
                    <MoreVertical size={16} />
                  </button>

                  {showOwnerMenu && (
                    <div
                      style={{
                        position: 'absolute',
                        right: 0,
                        top: '40px',
                        backgroundColor: '#FFFFFF',
                        border: '1px solid var(--color-border)',
                        borderRadius: '12px',
                        boxShadow: '0 8px 24px rgba(0,0,0,0.12)',
                        padding: '6px',
                        width: '180px',
                        zIndex: 20,
                      }}
                    >
                      <button
                        onClick={() => {
                          setShowOwnerMenu(false);
                          setSelectedProjectId(null);
                          setEditingProject(project);
                          setIsProjectFormOpen(true);
                        }}
                        style={{
                          width: '100%',
                          display: 'flex',
                          alignItems: 'center',
                          gap: '8px',
                          padding: '8px 10px',
                          border: 'none',
                          background: 'none',
                          borderRadius: '8px',
                          fontSize: '12.5px',
                          color: 'var(--color-text-primary)',
                          cursor: 'pointer',
                          textAlign: 'left',
                        }}
                      >
                        <Edit size={14} />
                        <span>Edit Proyek</span>
                      </button>

                      <button
                        onClick={() => {
                          setShowOwnerMenu(false);
                          const nextStatus = isOpen ? 'closed' : 'open';
                          updateProject(project.id, { status: nextStatus });
                          showToast(
                            nextStatus === 'closed'
                              ? 'Lowongan proyek telah ditutup'
                              : 'Lowongan proyek dibuka kembali'
                          );
                        }}
                        style={{
                          width: '100%',
                          display: 'flex',
                          alignItems: 'center',
                          gap: '8px',
                          padding: '8px 10px',
                          border: 'none',
                          background: 'none',
                          borderRadius: '8px',
                          fontSize: '12.5px',
                          color: 'var(--color-text-primary)',
                          cursor: 'pointer',
                          textAlign: 'left',
                        }}
                      >
                        {isOpen ? <Lock size={14} /> : <Unlock size={14} />}
                        <span>{isOpen ? 'Tutup Lowongan' : 'Buka Lowongan'}</span>
                      </button>

                      <button
                        onClick={() => {
                          setShowOwnerMenu(false);
                          if (window.confirm('Apakah Anda yakin ingin menghapus proyek ini?')) {
                            deleteProject(project.id);
                            setSelectedProjectId(null);
                            showToast('Proyek berhasil dihapus');
                          }
                        }}
                        style={{
                          width: '100%',
                          display: 'flex',
                          alignItems: 'center',
                          gap: '8px',
                          padding: '8px 10px',
                          border: 'none',
                          background: 'none',
                          borderRadius: '8px',
                          fontSize: '12.5px',
                          color: 'var(--color-error)',
                          cursor: 'pointer',
                          textAlign: 'left',
                        }}
                      >
                        <Trash2 size={14} />
                        <span>Hapus Proyek</span>
                      </button>
                    </div>
                  )}
                </div>
              )}
            </div>
          </div>

          {/* Modal Scrollable Body */}
          <div style={{ padding: '20px', overflowY: 'auto', flex: 1 }}>
            {/* 1. Poster Pamflet Banner with Perbesar */}
            {project.posterUrl && (
              <div
                style={{
                  position: 'relative',
                  width: '100%',
                  aspectRatio: '16 / 9',
                  borderRadius: '20px',
                  overflow: 'hidden',
                  border: '1.5px solid #BFDBFE',
                  marginBottom: '16px',
                  backgroundColor: '#0F172A',
                  cursor: 'pointer',
                }}
                onClick={() => setShowPosterZoom(true)}
              >
                <img
                  src={project.posterUrl}
                  alt={project.title}
                  style={{ width: '100%', height: '100%', objectFit: 'cover' }}
                />
                <button
                  onClick={(e) => {
                    e.stopPropagation();
                    setShowPosterZoom(true);
                  }}
                  style={{
                    position: 'absolute',
                    bottom: '10px',
                    right: '10px',
                    backgroundColor: 'rgba(0, 0, 0, 0.65)',
                    backdropFilter: 'blur(4px)',
                    color: '#FFFFFF',
                    border: 'none',
                    borderRadius: '999px',
                    padding: '5px 12px',
                    fontSize: '11px',
                    fontWeight: 700,
                    display: 'flex',
                    alignItems: 'center',
                    gap: '5px',
                    cursor: 'pointer',
                  }}
                >
                  <Maximize2 size={13} />
                  <span>Perbesar</span>
                </button>
              </div>
            )}

            {/* 2. Category & Status Row */}
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '14px' }}>
              <span
                style={{
                  padding: '5px 14px',
                  backgroundColor: 'var(--color-primary-pale)',
                  border: '1px solid var(--color-primary-light)',
                  borderRadius: '999px',
                  fontSize: '12px',
                  fontWeight: 700,
                  color: 'var(--color-primary)',
                }}
              >
                {project.category}
              </span>

              <span
                style={{
                  padding: '5px 14px',
                  backgroundColor: isOpen ? '#E8F5E9' : '#FFEBEE',
                  border: isOpen ? '1px solid #A7F3D0' : '1px solid #FECACA',
                  borderRadius: '999px',
                  fontSize: '12px',
                  fontWeight: 700,
                  color: isOpen ? '#166534' : '#991B1B',
                }}
              >
                {isOpen ? 'Buka' : 'Ditutup'}
              </span>
            </div>

            {/* 3. Title */}
            <h2
              style={{
                fontSize: '22px',
                fontWeight: 800,
                color: 'var(--color-text-primary)',
                letterSpacing: '-0.4px',
                marginBottom: '16px',
                lineHeight: 1.3,
              }}
            >
              {project.title}
            </h2>

            {/* 4. Owner Card (Inisiator) */}
            <div
              className="tm-card"
              style={{
                padding: '16px',
                backgroundColor: '#FFFFFF',
                borderRadius: '16px',
                border: '1px solid var(--color-border)',
                marginBottom: '16px',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                gap: '12px',
              }}
            >
              <div style={{ display: 'flex', alignItems: 'center', gap: '14px' }}>
                <div
                  style={{
                    width: '46px',
                    height: '46px',
                    borderRadius: '50%',
                    backgroundColor: 'var(--color-primary-pale)',
                    color: 'var(--color-primary)',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    fontWeight: 800,
                    fontSize: '18px',
                    border: '1.5px solid var(--color-primary-light)',
                  }}
                >
                  {owner?.fullName ? owner.fullName[0] : 'M'}
                </div>
                <div>
                  <div style={{ fontSize: '11px', color: 'var(--color-text-muted)', fontWeight: 600 }}>
                    Pemilik Proyek (Inisiator)
                  </div>
                  <div style={{ fontSize: '15px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                    {owner?.fullName || 'Pemilik Proyek'}
                  </div>
                  <div style={{ fontSize: '12px', color: 'var(--color-text-secondary)', marginTop: '1px' }}>
                    {owner?.studyProgram || 'Program Studi Mahasiswa'}
                  </div>
                </div>
              </div>

              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <button
                  onClick={() => handleOpenProfile(project.ownerId, owner?.fullName)}
                  className="btn btn-outline btn-sm"
                  style={{ fontSize: '12px', padding: '6px 12px' }}
                >
                  Lihat Profil
                </button>
                {!isOwner && (
                  <button
                    onClick={handleChatOwner}
                    className="btn btn-outline btn-sm"
                    style={{
                      width: '32px',
                      height: '32px',
                      padding: 0,
                      justifyContent: 'center',
                      color: 'var(--color-primary)',
                      borderColor: 'var(--color-primary-light)',
                    }}
                    title="Chat Privat"
                  >
                    <MessageSquare size={15} />
                  </button>
                )}
              </div>
            </div>

            {/* 5. Slot & Deadline Card */}
            <div
              className="tm-card"
              style={{
                padding: '16px',
                backgroundColor: '#FFFFFF',
                borderRadius: '16px',
                border: '1px solid var(--color-border)',
                marginBottom: '20px',
                display: 'grid',
                gridTemplateColumns: '1fr 1fr',
              }}
            >
              <div style={{ textAlign: 'center', borderRight: '1px solid var(--color-border)', paddingRight: '12px' }}>
                <Users size={22} color="var(--color-primary)" style={{ margin: '0 auto 4px' }} />
                <div style={{ fontSize: '16px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                  {remainingSlots} dari {project.memberSlots}
                </div>
                <div style={{ fontSize: '11px', color: 'var(--color-text-muted)', fontWeight: 600 }}>
                  Slot Tersisa
                </div>
              </div>

              <div style={{ textAlign: 'center', paddingLeft: '12px' }}>
                <Clock size={22} color="var(--color-secondary)" style={{ margin: '0 auto 4px' }} />
                <div style={{ fontSize: '16px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                  {project.deadline || 'Fleksibel'}
                </div>
                <div style={{ fontSize: '11px', color: 'var(--color-text-muted)', fontWeight: 600 }}>
                  Batas Waktu
                </div>
              </div>
            </div>

            {/* 6. Deskripsi Proyek */}
            <div style={{ marginBottom: '22px' }}>
              <h4 style={{ fontSize: '15px', fontWeight: 800, color: 'var(--color-text-primary)', marginBottom: '8px' }}>
                Deskripsi Proyek
              </h4>
              <p style={{ fontSize: '13.5px', color: 'var(--color-text-secondary)', lineHeight: 1.6 }}>
                {project.description}
              </p>
            </div>

            {/* 7. Keahlian yang Dibutuhkan */}
            <div style={{ marginBottom: '22px' }}>
              <h4 style={{ fontSize: '15px', fontWeight: 800, color: 'var(--color-text-primary)', marginBottom: '10px' }}>
                Keahlian yang Dibutuhkan
              </h4>
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: '8px' }}>
                {project.requiredSkills.map((skill, idx) => {
                  const quota = project.skillSlots?.[skill] ? `${project.skillSlots[skill]} Orang` : '1 Orang';
                  return (
                    <span
                      key={idx}
                      style={{
                        padding: '6px 14px',
                        backgroundColor: 'var(--color-primary-pale)',
                        border: '1px solid var(--color-primary-light)',
                        borderRadius: '999px',
                        fontSize: '12px',
                        fontWeight: 700,
                        color: 'var(--color-primary)',
                      }}
                    >
                      {skill} ({quota})
                    </span>
                  );
                })}
              </div>
            </div>

            {/* 8. Anggota Tim yang Bergabung */}
            <div style={{ marginBottom: '22px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '10px' }}>
                <Users size={18} color="var(--color-primary)" />
                <h4 style={{ fontSize: '15px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                  Anggota Tim yang Bergabung ({(project.members || []).length})
                </h4>
              </div>

              {(project.members || []).length === 0 ? (
                <div
                  style={{
                    padding: '14px 16px',
                    backgroundColor: 'var(--color-surface)',
                    border: '1px solid var(--color-border)',
                    borderRadius: '12px',
                    display: 'flex',
                    alignItems: 'center',
                    gap: '10px',
                  }}
                >
                  <Info size={18} color="var(--color-text-muted)" />
                  <span style={{ fontSize: '12.5px', color: 'var(--color-text-muted)' }}>
                    Belum ada anggota tim tambahan yang bergabung. Jadilah yang pertama!
                  </span>
                </div>
              ) : (
                <div style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
                  {(project.members || []).map((m, idx) => (
                    <div
                      key={idx}
                      style={{
                        padding: '10px 14px',
                        backgroundColor: '#FFFFFF',
                        border: '1px solid var(--color-border)',
                        borderRadius: '12px',
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'space-between',
                      }}
                    >
                      <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                        <div
                          style={{
                            width: '32px',
                            height: '32px',
                            borderRadius: '50%',
                            backgroundColor: 'rgba(14, 165, 233, 0.15)',
                            color: 'var(--color-secondary)',
                            display: 'flex',
                            alignItems: 'center',
                            justifyContent: 'center',
                            fontWeight: 700,
                            fontSize: '13px',
                          }}
                        >
                          {m.studentName ? m.studentName[0] : 'A'}
                        </div>
                        <div>
                          <div style={{ fontSize: '13.5px', fontWeight: 700, color: 'var(--color-text-primary)' }}>
                            {m.studentName || 'Anggota Tim'}
                          </div>
                          <span
                            className="badge badge-primary"
                            style={{ fontSize: '10.5px', padding: '1px 6px', marginTop: '2px' }}
                          >
                            {m.role}
                          </span>
                        </div>
                      </div>

                      <button
                        onClick={() => handleOpenProfile(m.studentId, m.studentName)}
                        className="btn btn-outline btn-sm"
                        style={{ fontSize: '11.5px', padding: '4px 10px' }}
                      >
                        Lihat Profil
                      </button>
                    </div>
                  ))}
                </div>
              )}
            </div>

            {/* 9. Target Program Studi & Angkatan */}
            <div
              className="tm-card"
              style={{
                padding: '16px',
                backgroundColor: '#FFFFFF',
                borderRadius: '16px',
                border: '1px solid var(--color-border)',
                marginBottom: '20px',
              }}
            >
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '12px' }}>
                <School size={18} color="var(--color-primary)" />
                <h4 style={{ fontSize: '14.5px', fontWeight: 700, color: 'var(--color-text-primary)' }}>
                  Kriteria Kolaborator
                </h4>
              </div>

              <div style={{ marginBottom: '10px' }}>
                <div style={{ fontSize: '11.5px', fontWeight: 700, color: 'var(--color-text-muted)' }}>
                  Target Program Studi:
                </div>
                <div style={{ fontSize: '13px', color: 'var(--color-text-primary)', marginTop: '2px' }}>
                  {project.targetPrograms.join(', ')}
                </div>
              </div>

              <div>
                <div style={{ fontSize: '11.5px', fontWeight: 700, color: 'var(--color-text-muted)' }}>
                  Target Tahun Angkatan:
                </div>
                <div style={{ fontSize: '13px', color: 'var(--color-text-primary)', marginTop: '2px' }}>
                  {project.targetCohorts.map((c) => `Angkatan ${c}`).join(', ')}
                </div>
              </div>
            </div>

            {/* 10. Kriteria & Bobot SPK SAW */}
            <div
              style={{
                backgroundColor: 'var(--color-primary-pale)',
                border: '1px solid var(--color-primary-light)',
                borderRadius: '16px',
                padding: '16px',
                marginBottom: '20px',
              }}
            >
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '10px' }}>
                <Sparkles size={16} color="var(--color-primary)" />
                <h4 style={{ fontSize: '14px', fontWeight: 700, color: 'var(--color-primary-dark)' }}>
                  Prioritas Rekomendasi (Bobot Kriteria Proyek)
                </h4>
              </div>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
                {Object.entries(project.criteriaWeights || {}).map(([key, weight]) => (
                  <div key={key}>
                    <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '12px', marginBottom: '3px' }}>
                      <span style={{ color: 'var(--color-text-secondary)', fontWeight: 500 }}>
                        {criteriaLabels[key] || key}
                      </span>
                      <span style={{ fontWeight: 700, color: 'var(--color-primary-dark)' }}>
                        {Math.round(weight * 100)}%
                      </span>
                    </div>
                    <div style={{ height: '6px', backgroundColor: '#DBEAFE', borderRadius: '999px', overflow: 'hidden' }}>
                      <div
                        style={{
                          height: '100%',
                          width: `${Math.round(weight * 100)}%`,
                          backgroundColor: 'var(--color-primary)',
                          borderRadius: '999px',
                        }}
                      />
                    </div>
                  </div>
                ))}
              </div>
            </div>

            {/* 11. Form Pengajuan Bergabung Modal Sheet (jika tombol ajukan diklik) */}
            {isApplying && (
              <form
                onSubmit={handleApplySubmit}
                style={{
                  backgroundColor: '#F8FAFC',
                  border: '1.5px solid var(--color-primary)',
                  borderRadius: '16px',
                  padding: '18px',
                  marginBottom: '16px',
                  animation: 'fadeIn 0.2s ease',
                }}
              >
                <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '8px' }}>
                  <h4 style={{ fontSize: '15px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                    Ajukan Minat Bergabung
                  </h4>
                  <button
                    type="button"
                    onClick={() => setIsApplying(false)}
                    className="btn-icon"
                    style={{ width: '28px', height: '28px' }}
                  >
                    <X size={16} />
                  </button>
                </div>
                <p style={{ fontSize: '12.5px', color: 'var(--color-text-secondary)', marginBottom: '14px' }}>
                  Pilih peran dan kirimkan pesan pengantar kepada pemilik proyek: {project.title}
                </p>

                <div style={{ marginBottom: '14px' }}>
                  <label style={{ display: 'block', fontSize: '12px', fontWeight: 700, marginBottom: '6px' }}>
                    PILIH POSISI / ROLE YANG INGIN DIAJUKAN
                  </label>
                  <select
                    value={selectedRole}
                    onChange={(e) => setSelectedRole(e.target.value)}
                    className="input-field"
                    style={{ width: '100%', borderRadius: '12px' }}
                    required
                  >
                    {availableRoles.map((role, idx) => (
                      <option key={idx} value={role}>
                        {role}
                      </option>
                    ))}
                  </select>
                </div>

                <div style={{ marginBottom: '16px' }}>
                  <label style={{ display: 'block', fontSize: '12px', fontWeight: 700, marginBottom: '6px' }}>
                    PESAN / MOTIVASI BERGABUNG
                  </label>
                  <textarea
                    value={motivationMessage}
                    onChange={(e) => setMotivationMessage(e.target.value)}
                    placeholder="Jelaskan kontribusi yang dapat Anda berikan..."
                    className="textarea-field"
                    rows={4}
                    required
                  />
                </div>

                <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '8px' }}>
                  <button
                    type="button"
                    onClick={() => setIsApplying(false)}
                    className="btn btn-outline btn-sm"
                  >
                    Batal
                  </button>
                  <button
                    type="submit"
                    className="btn btn-primary btn-sm"
                    style={{ fontWeight: 700, display: 'flex', alignItems: 'center', gap: '6px' }}
                  >
                    <Send size={14} />
                    <span>Kirim Permintaan Bergabung</span>
                  </button>
                </div>
              </form>
            )}
          </div>

          {/* Bottom Action Bar (Sinkron 1:1 dengan _buildBottomAction Flutter) */}
          <div
            style={{
              padding: '16px 20px',
              borderTop: '1px solid var(--color-border)',
              backgroundColor: '#FFFFFF',
              position: 'sticky',
              bottom: 0,
              zIndex: 10,
            }}
          >
            {isOwner ? (
              <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: '10px' }}>
                <span style={{ fontSize: '13px', color: 'var(--color-text-secondary)', fontWeight: 600 }}>
                  Anda adalah inisiator proyek ini.
                </span>
                <button
                  onClick={() => {
                    setSelectedProjectId(null);
                    setActiveTab('my-projects');
                  }}
                  className="btn btn-primary btn-sm"
                  style={{ fontWeight: 700 }}
                >
                  Kelola di Proyek Saya
                </button>
              </div>
            ) : hasSentRequest ? (
              <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
                <div
                  style={{
                    padding: '10px 16px',
                    borderRadius: '10px',
                    backgroundColor: isPending
                      ? '#EFF6FF'
                      : existingRequest?.status === 'accepted'
                      ? '#E8F5E9'
                      : '#FFEBEE',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    gap: '8px',
                  }}
                >
                  {isPending ? (
                    <Hourglass size={16} color="var(--color-primary)" />
                  ) : existingRequest?.status === 'accepted' ? (
                    <CheckCircle2 size={16} color="#2E7D32" />
                  ) : (
                    <XCircle size={16} color="#C62828" />
                  )}
                  <span
                    style={{
                      fontSize: '13px',
                      fontWeight: 700,
                      color: isPending
                        ? 'var(--color-primary)'
                        : existingRequest?.status === 'accepted'
                        ? '#2E7D32'
                        : '#C62828',
                    }}
                  >
                    Status Pengajuan:{' '}
                    {isPending
                      ? 'Menunggu Konfirmasi Inisiator'
                      : existingRequest?.status === 'accepted'
                      ? 'Diterima'
                      : 'Ditolak'}
                  </span>
                </div>

                {isPending && (
                  <button
                    onClick={() => setShowCancelConfirm(true)}
                    className="btn btn-outline btn-sm"
                    style={{ width: '100%', justifyContent: 'center', color: 'var(--color-error)', borderColor: '#FECACA' }}
                  >
                    Batalkan Pengajuan
                  </button>
                )}
              </div>
            ) : !isOpen ? (
              <button disabled className="btn btn-outline" style={{ width: '100%', opacity: 0.6 }}>
                Lowongan Proyek Telah Ditutup
              </button>
            ) : remainingSlots <= 0 ? (
              <button disabled className="btn btn-outline" style={{ width: '100%', opacity: 0.6 }}>
                Kuota Tim Telah Penuh
              </button>
            ) : (
              !isApplying && (
                <button
                  onClick={() => setIsApplying(true)}
                  className="btn btn-primary btn-lg"
                  style={{ width: '100%', justifyContent: 'center', fontWeight: 800, gap: '8px' }}
                >
                  <Send size={18} />
                  <span>Ajukan Minat Bergabung</span>
                </button>
              )
            )}
          </div>
        </div>
      </div>

      {/* Fullscreen Poster Dialog (Matching _showPosterPreview) */}
      {showPosterZoom && project.posterUrl && (
        <div
          className="modal-overlay"
          onClick={() => setShowPosterZoom(false)}
          style={{ zIndex: 1000, backgroundColor: 'rgba(0, 0, 0, 0.85)' }}
        >
          <div
            style={{
              position: 'relative',
              maxWidth: '90vw',
              maxHeight: '90vh',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}
            onClick={(e) => e.stopPropagation()}
          >
            <img
              src={project.posterUrl}
              alt={project.title}
              style={{
                maxWidth: '100%',
                maxHeight: '85vh',
                objectFit: 'contain',
                borderRadius: '16px',
                boxShadow: '0 20px 40px rgba(0,0,0,0.5)',
              }}
            />
            <button
              onClick={() => setShowPosterZoom(false)}
              style={{
                position: 'absolute',
                top: '-15px',
                right: '-15px',
                width: '36px',
                height: '36px',
                borderRadius: '50%',
                backgroundColor: 'rgba(0,0,0,0.7)',
                color: '#fff',
                border: '2px solid #fff',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                cursor: 'pointer',
              }}
            >
              <X size={18} />
            </button>
          </div>
        </div>
      )}

      {/* Confirmation Dialog: Batalkan Pengajuan */}
      {showCancelConfirm && (
        <div
          className="modal-overlay"
          onClick={() => setShowCancelConfirm(false)}
          style={{ zIndex: 1000 }}
        >
          <div
            className="modal-content"
            style={{ maxWidth: '400px', padding: '24px' }}
            onClick={(e) => e.stopPropagation()}
          >
            <h3 style={{ fontSize: '18px', fontWeight: 800, marginBottom: '8px' }}>
              Batalkan Pengajuan
            </h3>
            <p style={{ fontSize: '13px', color: 'var(--color-text-secondary)', marginBottom: '20px' }}>
              Apakah Anda yakin ingin membatalkan pengajuan bergabung ke proyek "{project.title}"?
            </p>
            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '8px' }}>
              <button
                onClick={() => setShowCancelConfirm(false)}
                className="btn btn-outline btn-sm"
              >
                Batal
              </button>
              <button
                onClick={handleConfirmCancelRequest}
                className="btn btn-danger btn-sm"
              >
                Ya, Batalkan
              </button>
            </div>
          </div>
        </div>
      )}
    </>
  );
};
