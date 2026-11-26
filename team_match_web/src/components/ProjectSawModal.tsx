import React, { useState, useMemo } from 'react';
import type { Project, RecommendationResult } from '../types';
import { useApp } from '../context/AppContext';
import { rankCandidates } from '../utils/sawEngine';
import { SawBreakdownModal } from './SawBreakdownModal';
import {
  Sparkles,
  X,
  Calculator,
  MessageSquare,
  User,
  Send,
  Users,
} from 'lucide-react';

interface ProjectSawModalProps {
  project: Project | null;
  onClose: () => void;
}

export const ProjectSawModal: React.FC<ProjectSawModalProps> = ({ project, onClose }) => {
  const {
    currentProfile,
    allProfiles,
    setSelectedCandidate,
    setInviteCandidateTarget,
    setActiveChatPartnerId,
    setActiveTab,
  } = useApp();

  const [breakdownTarget, setBreakdownTarget] = useState<RecommendationResult | null>(null);

  // Eligible candidates: exclude current student and existing project members
  const candidates = useMemo(() => {
    if (!project) return [];
    const memberIds = (project.members || []).map((m) => m.studentId);
    return allProfiles.filter(
      (p) => p.id !== currentProfile.id && !memberIds.includes(p.id)
    );
  }, [allProfiles, project, currentProfile.id]);

  // Run SAW calculations
  const recommendations = useMemo(() => {
    if (!project || candidates.length === 0) return [];
    return rankCandidates(candidates, project);
  }, [candidates, project]);

  if (!project) return null;

  const criteriaLabels: Record<string, string> = {
    skill_match: 'Skill',
    interest_match: 'Minat',
    study_program_match: 'Prodi',
    availability: 'Waktu',
    experience: 'Portofolio',
    gpa: 'IPK',
  };

  const handleChat = (candidateId: string) => {
    onClose();
    setActiveChatPartnerId(candidateId);
    setActiveTab('chat');
  };

  const handleInvite = (candidate: any) => {
    setInviteCandidateTarget({ candidate, project });
  };

  return (
    <>
      <div className="modal-overlay" onClick={onClose} style={{ zIndex: 990 }}>
        <div
          className="modal-content"
          style={{ maxWidth: '820px', maxHeight: '90vh', overflowY: 'auto' }}
          onClick={(e) => e.stopPropagation()}
        >
          {/* Header */}
          <div
            style={{
              padding: '22px 24px',
              background: 'linear-gradient(135deg, #EFF6FF 0%, #DBEAFE 100%)',
              borderBottom: '1.5px solid #BFDBFE',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              position: 'sticky',
              top: 0,
              zIndex: 10,
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
              <div
                style={{
                  width: '42px',
                  height: '42px',
                  borderRadius: '12px',
                  backgroundColor: 'var(--color-primary)',
                  color: '#FFFFFF',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  boxShadow: '0 4px 12px rgba(37, 99, 235, 0.25)',
                }}
              >
                <Sparkles size={22} />
              </div>
              <div>
                <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                  <h2 style={{ fontSize: '19px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                    Rekomendasi Anggota Tim
                  </h2>
                  <span className="badge badge-primary" style={{ fontSize: '11px', padding: '2px 8px' }}>
                    {project.category}
                  </span>
                </div>
                <p style={{ fontSize: '13px', color: 'var(--color-text-secondary)', marginTop: '2px' }}>
                  Target Proyek: <strong>{project.title}</strong> • Sisa Kuota: {project.memberSlots - project.filledSlots} Orang
                </p>
              </div>
            </div>

            <button onClick={onClose} className="btn-icon" style={{ width: '36px', height: '36px' }}>
              <X size={20} />
            </button>
          </div>

          {/* Modal Body */}
          <div style={{ padding: '22px 24px' }}>
            {/* Criteria Weights Box */}
            <div
              style={{
                backgroundColor: 'var(--color-surface)',
                border: '1px solid var(--color-border)',
                borderRadius: '14px',
                padding: '14px 16px',
                marginBottom: '20px',
              }}
            >
              <div style={{ fontSize: '11.5px', fontWeight: 700, color: 'var(--color-text-muted)', textTransform: 'uppercase', marginBottom: '8px' }}>
                Bobot Kriteria Penilaian SAW untuk Proyek Ini:
              </div>
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: '8px' }}>
                {Object.entries(project.criteriaWeights || {}).map(([key, weight]) => (
                  <div
                    key={key}
                    style={{
                      padding: '4px 10px',
                      backgroundColor: 'var(--color-primary-pale)',
                      border: '1px solid var(--color-primary-light)',
                      borderRadius: '8px',
                      fontSize: '12px',
                      display: 'flex',
                      alignItems: 'center',
                      gap: '6px',
                    }}
                  >
                    <span style={{ color: 'var(--color-text-secondary)', fontWeight: 500 }}>
                      {criteriaLabels[key] || key}:
                    </span>
                    <strong style={{ color: 'var(--color-primary)' }}>
                      {Math.round(weight * 100)}%
                    </strong>
                  </div>
                ))}
              </div>
            </div>

            {/* Candidates Ranking List */}
            {recommendations.length === 0 ? (
              <div style={{ padding: '40px 20px', textAlign: 'center', backgroundColor: '#F8FAFC', borderRadius: '16px' }}>
                <Users size={36} color="var(--color-text-muted)" style={{ margin: '0 auto 12px' }} />
                <h4 style={{ fontSize: '16px', fontWeight: 700, marginBottom: '6px' }}>
                  Tidak Ada Kandidat Tersedia
                </h4>
                <p style={{ fontSize: '13px', color: 'var(--color-text-secondary)', maxWidth: '400px', margin: '0 auto' }}>
                  Semua mahasiswa terdaftar telah bergabung dalam proyek ini atau belum ada profil baru yang memenuhi kriteria.
                </p>
              </div>
            ) : (
              <div style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
                {recommendations.map((rec, idx) => {
                  const candidate = rec.student;
                  const rank = idx + 1;
                  const isTop3 = rank <= 3;
                  const scorePercentage = Math.round(rec.score * 100);

                  const rankBg =
                    rank === 1
                      ? '#FEF3C7'
                      : rank === 2
                      ? '#F1F5F9'
                      : rank === 3
                      ? '#FFEDD5'
                      : 'var(--color-surface-variant)';
                  const rankColor =
                    rank === 1
                      ? '#D97706'
                      : rank === 2
                      ? '#475569'
                      : rank === 3
                      ? '#C2410C'
                      : 'var(--color-text-secondary)';

                  return (
                    <div
                      key={candidate.id}
                      className="tm-card"
                      style={{
                        padding: '18px 20px',
                        backgroundColor: '#FFFFFF',
                        border: isTop3
                          ? '1.5px solid var(--color-primary-light)'
                          : '1px solid var(--color-border)',
                        borderRadius: '16px',
                        boxShadow: 'var(--shadow-subtle)',
                        display: 'flex',
                        flexDirection: 'column',
                        gap: '14px',
                      }}
                    >
                      {/* Top Row: Rank, Avatar, Info, and Score */}
                      <div
                        style={{
                          display: 'flex',
                          alignItems: 'center',
                          justifyContent: 'space-between',
                          flexWrap: 'wrap',
                          gap: '12px',
                        }}
                      >
                        <div style={{ display: 'flex', alignItems: 'center', gap: '14px' }}>
                          {/* Rank Badge */}
                          <div
                            style={{
                              width: '36px',
                              height: '36px',
                              borderRadius: '10px',
                              backgroundColor: rankBg,
                              color: rankColor,
                              display: 'flex',
                              alignItems: 'center',
                              justifyContent: 'center',
                              fontWeight: 800,
                              fontSize: '15px',
                              flexShrink: 0,
                            }}
                          >
                            #{rank}
                          </div>

                          {/* Avatar */}
                          <div
                            style={{
                              width: '44px',
                              height: '44px',
                              borderRadius: '50%',
                              backgroundColor: 'var(--color-primary-pale)',
                              color: 'var(--color-primary)',
                              display: 'flex',
                              alignItems: 'center',
                              justifyContent: 'center',
                              fontWeight: 800,
                              fontSize: '17px',
                              flexShrink: 0,
                              border: '1.5px solid var(--color-primary-light)',
                            }}
                          >
                            {candidate.fullName.charAt(0)}
                          </div>

                          <div>
                            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                              <h4
                                onClick={() => setSelectedCandidate(candidate)}
                                style={{
                                  fontSize: '16px',
                                  fontWeight: 800,
                                  color: 'var(--color-text-primary)',
                                  cursor: 'pointer',
                                }}
                              >
                                {candidate.fullName}
                              </h4>
                              {isTop3 && (
                                <span
                                  className="badge badge-success"
                                  style={{ fontSize: '10.5px', padding: '2px 6px' }}
                                >
                                  Sangat Direkomendasikan
                                </span>
                              )}
                            </div>
                            <div style={{ fontSize: '12px', color: 'var(--color-text-secondary)', marginTop: '2px' }}>
                              {candidate.studyProgram} • Angkatan {candidate.cohortYear} • NIM: {candidate.studentNumberMock}
                            </div>
                          </div>
                        </div>

                        {/* SAW Final Score Display */}
                        <div style={{ textAlign: 'right', minWidth: '120px' }}>
                          <div style={{ fontSize: '11px', color: 'var(--color-text-muted)', fontWeight: 600 }}>
                            SKOR SAW
                          </div>
                          <div
                            style={{
                              fontSize: '20px',
                              fontWeight: 800,
                              color: 'var(--color-primary)',
                              lineHeight: 1.2,
                            }}
                          >
                            {rec.score.toFixed(3)}{' '}
                            <span style={{ fontSize: '12px', fontWeight: 600, color: 'var(--color-text-muted)' }}>
                              ({scorePercentage}%)
                            </span>
                          </div>
                          <div
                            style={{
                              height: '5px',
                              width: '100%',
                              backgroundColor: '#E2E8F0',
                              borderRadius: '999px',
                              overflow: 'hidden',
                              marginTop: '4px',
                            }}
                          >
                            <div
                              style={{
                                height: '100%',
                                width: `${scorePercentage}%`,
                                backgroundColor: isTop3 ? 'var(--color-primary)' : 'var(--color-secondary)',
                                borderRadius: '999px',
                              }}
                            />
                          </div>
                        </div>
                      </div>

                      {/* Skills match chips */}
                      <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
                        {candidate.skills.map((skill, sIdx) => {
                          const isReq = (project.requiredSkills || []).some(
                            (req) => req.toLowerCase() === skill.toLowerCase()
                          );
                          return (
                            <span
                              key={sIdx}
                              className={`badge ${isReq ? 'badge-primary' : 'badge-neutral'}`}
                              style={{ fontSize: '11px', padding: '2px 8px' }}
                            >
                              {skill} {isReq && '✓'}
                            </span>
                          );
                        })}
                      </div>

                      {/* Bottom Action Buttons */}
                      <div
                        style={{
                          display: 'flex',
                          alignItems: 'center',
                          justifyContent: 'space-between',
                          borderTop: '1px solid var(--color-border-subtle)',
                          paddingTop: '12px',
                          flexWrap: 'wrap',
                          gap: '8px',
                        }}
                      >
                        <div style={{ display: 'flex', gap: '8px' }}>
                          <button
                            onClick={() => setSelectedCandidate(candidate)}
                            className="btn btn-outline btn-sm"
                            style={{ fontSize: '12px' }}
                          >
                            <User size={14} />
                            <span>Lihat Profil</span>
                          </button>

                          <button
                            onClick={() => setBreakdownTarget(rec)}
                            className="btn btn-outline btn-sm"
                            style={{ fontSize: '12px', color: 'var(--color-primary)', borderColor: 'var(--color-primary-light)' }}
                          >
                            <Calculator size={14} />
                            <span>Rincian Nilai SAW</span>
                          </button>
                        </div>

                        <div style={{ display: 'flex', gap: '8px' }}>
                          <button
                            onClick={() => handleChat(candidate.id)}
                            className="btn btn-outline btn-sm"
                            style={{ fontSize: '12px' }}
                          >
                            <MessageSquare size={14} />
                            <span>Chat</span>
                          </button>

                          <button
                            onClick={() => handleInvite(candidate)}
                            className="btn btn-primary btn-sm"
                            style={{ fontSize: '12px', fontWeight: 700 }}
                          >
                            <Send size={13} />
                            <span>Undang Bergabung</span>
                          </button>
                        </div>
                      </div>
                    </div>
                  );
                })}
              </div>
            )}
          </div>
        </div>
      </div>

      {/* Rincian Perhitungan Matematis Modal */}
      {breakdownTarget && (
        <SawBreakdownModal
          result={breakdownTarget}
          project={project}
          onClose={() => setBreakdownTarget(null)}
        />
      )}
    </>
  );
};
