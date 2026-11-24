import React from 'react';
import { useAdmin } from '../context/AdminContext';
import { X, ExternalLink, Award, CheckCircle, Clock, AlertTriangle } from 'lucide-react';

export const StudentDetailModal: React.FC = () => {
  const { studentDetailModalId, closeAllModals, students, openPortfolioReviewModal } = useAdmin();

  if (!studentDetailModalId) return null;

  const student = students.find((s) => s.id === studentDetailModalId);
  if (!student) return null;

  return (
    <div className="modal-overlay" onClick={closeAllModals}>
      <div
        className="modal-content"
        onClick={(e) => e.stopPropagation()}
        style={{ maxWidth: '560px', maxHeight: '90vh', overflowY: 'auto', padding: '24px', borderRadius: '20px' }}
      >
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', paddingBottom: '12px', borderBottom: '1px solid var(--color-border)', marginBottom: '16px' }}>
          <h3 style={{ fontSize: '17px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
            Profil Lengkap Mahasiswa
          </h3>
          <button className="btn-icon" onClick={closeAllModals} style={{ width: '32px', height: '32px' }}>
            <X size={16} />
          </button>
        </div>

        {/* Profile Card Header */}
        <div style={{ textAlign: 'center', marginBottom: '18px' }}>
          <div style={{ position: 'relative', width: '80px', height: '80px', margin: '0 auto 10px' }}>
            {student.avatar ? (
              <img
                src={student.avatar}
                alt={student.name}
                style={{
                  width: '80px',
                  height: '80px',
                  borderRadius: '50%',
                  objectFit: 'cover',
                  border: '3px solid var(--color-primary)',
                  boxShadow: '0 4px 12px rgba(37, 99, 235, 0.2)',
                }}
                onError={(e) => {
                  (e.target as HTMLElement).style.display = 'none';
                  const fallback = (e.target as HTMLElement).nextElementSibling as HTMLElement;
                  if (fallback) fallback.style.display = 'flex';
                }}
              />
            ) : null}
            <div
              style={{
                display: student.avatar ? 'none' : 'flex',
                width: '80px',
                height: '80px',
                borderRadius: '50%',
                backgroundColor: '#E2E8F0',
                color: '#475569',
                alignItems: 'center',
                justifyContent: 'center',
                fontWeight: 800,
                fontSize: '28px',
                border: '3px solid var(--color-primary)',
                boxShadow: '0 4px 12px rgba(37, 99, 235, 0.2)',
              }}
            >
              {student.name.charAt(0).toUpperCase()}
            </div>
          </div>

          <h4 style={{ fontSize: '17px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
            {student.name}
          </h4>
          <p style={{ fontSize: '12px', color: 'var(--color-text-secondary)', marginTop: '2px' }}>
            NIM: {student.nim} • {student.prodi} (Angkatan {student.cohort})
          </p>

          {/* Team Status Badge */}
          <div style={{ marginTop: '10px', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: '4px' }}>
            <span
              className={`badge ${
                student.statusTeam === 'Belum Ada Tim'
                  ? 'badge-warning'
                  : student.statusTeam === 'Ketua Tim'
                  ? 'badge-primary'
                  : 'badge-success'
              }`}
              style={{ fontSize: '11.5px', padding: '4px 12px' }}
            >
              {student.statusTeam}
            </span>
            {student.activeProjectName && (
              <span style={{ fontSize: '12px', color: 'var(--color-primary)', fontWeight: 700 }}>
                Proyek: {student.activeProjectName}
              </span>
            )}
          </div>

          {/* Bio */}
          {student.bio && (
            <p style={{ fontSize: '12.5px', color: 'var(--color-text-secondary)', fontStyle: 'italic', margin: '12px 16px 0', lineHeight: 1.5 }}>
              "{student.bio}"
            </p>
          )}
        </div>

        {/* Academic and Skill Info */}
        <div
          style={{
            display: 'flex',
            flexDirection: 'column',
            gap: '10px',
            fontSize: '12.5px',
            backgroundColor: 'var(--color-surface-variant)',
            padding: '16px',
            borderRadius: '14px',
            marginBottom: '18px',
            border: '1px solid var(--color-border)',
          }}
        >
          <div style={{ display: 'flex', justifyContent: 'space-between' }}>
            <span style={{ color: 'var(--color-text-secondary)' }}>Indeks Prestasi Kumulatif (IPK):</span>
            <span style={{ fontWeight: 800, color: 'var(--color-text-primary)' }}>{student.gpa.toFixed(2)}</span>
          </div>
          <div style={{ display: 'flex', justifyContent: 'space-between' }}>
            <span style={{ color: 'var(--color-text-secondary)' }}>Ketersediaan Waktu:</span>
            <span style={{ fontWeight: 600, color: 'var(--color-text-primary)' }}>{student.availability}</span>
          </div>
          <div style={{ display: 'flex', justifyContent: 'space-between' }}>
            <span style={{ color: 'var(--color-text-secondary)' }}>Partisipasi Proyek:</span>
            <span style={{ fontWeight: 600, color: 'var(--color-text-primary)' }}>{student.projectCount} Proyek Selesai</span>
          </div>

          <div>
            <span style={{ color: 'var(--color-text-secondary)', display: 'block', marginBottom: '6px' }}>
              Keahlian Terdaftar ({student.skills.length}):
            </span>
            <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
              {student.skills.length > 0 ? (
                student.skills.map((sk) => (
                  <span key={sk} className="badge badge-sky" style={{ fontSize: '10.5px' }}>
                    {sk}
                  </span>
                ))
              ) : (
                <span style={{ color: 'var(--color-text-muted)', fontSize: '11.5px' }}>Belum mengisi keahlian</span>
              )}
            </div>
          </div>

          {student.interests && student.interests.length > 0 && (
            <div>
              <span style={{ color: 'var(--color-text-secondary)', display: 'block', marginBottom: '6px' }}>
                Bidang Minat:
              </span>
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
                {student.interests.map((it) => (
                  <span key={it} className="badge" style={{ backgroundColor: '#F3E8FF', color: '#7E22CE', border: '1px solid #E9D5FF', fontSize: '10.5px' }}>
                    {it}
                  </span>
                ))}
              </div>
            </div>
          )}
        </div>

        {/* Portofolio & Sertifikat Mahasiswa */}
        <div style={{ marginBottom: '18px' }}>
          <h5 style={{ fontSize: '14px', fontWeight: 800, color: 'var(--color-text-primary)', marginBottom: '10px', display: 'flex', alignItems: 'center', gap: '6px' }}>
            <Award size={16} color="var(--color-primary)" />
            <span>Portofolio & Sertifikat Terunggah ({student.portfolioItems?.length || 0})</span>
          </h5>

          {(!student.portfolioItems || student.portfolioItems.length === 0) ? (
            <p style={{ fontSize: '12px', color: 'var(--color-text-muted)', fontStyle: 'italic', margin: 0 }}>
              Mahasiswa belum mengunggah sertifikat atau dokumen portofolio.
            </p>
          ) : (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
              {student.portfolioItems.map((item) => (
                <div
                  key={item.id}
                  style={{
                    padding: '12px',
                    borderRadius: '12px',
                    backgroundColor: '#FFFFFF',
                    border: '1px solid var(--color-border)',
                    boxShadow: '0 1px 3px rgba(0,0,0,0.05)',
                  }}
                >
                  <div style={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', gap: '8px' }}>
                    <div>
                      <h6 style={{ fontSize: '13px', fontWeight: 700, color: 'var(--color-text-primary)', margin: 0 }}>
                        {item.title}
                      </h6>
                      {item.description && (
                        <p style={{ fontSize: '11.5px', color: 'var(--color-text-secondary)', margin: '4px 0 0', lineHeight: 1.4 }}>
                          {item.description}
                        </p>
                      )}
                    </div>

                    {/* Verification Status Badge */}
                    <div>
                      {item.verificationStatus === 'verified' && (
                        <span className="badge" style={{ backgroundColor: '#ECFDF5', color: '#059669', border: '1px solid #A7F3D0', fontWeight: 700, fontSize: '10px' }}>
                          <CheckCircle size={10} style={{ marginRight: '3px' }} />
                          ACC
                        </span>
                      )}
                      {item.verificationStatus === 'revision' && (
                        <span className="badge" style={{ backgroundColor: '#FFF1F2', color: '#E11D48', border: '1px solid #FECDD3', fontWeight: 700, fontSize: '10px' }}>
                          <AlertTriangle size={10} style={{ marginRight: '3px' }} />
                          Revisi
                        </span>
                      )}
                      {(item.verificationStatus === 'pending' || !item.verificationStatus) && (
                        <span className="badge" style={{ backgroundColor: '#FFFBEB', color: '#D97706', border: '1px solid #FDE68A', fontWeight: 700, fontSize: '10px' }}>
                          <Clock size={10} style={{ marginRight: '3px' }} />
                          Menunggu
                        </span>
                      )}
                    </div>
                  </div>

                  {/* Reviewer Notes if revision */}
                  {item.reviewerNotes && (
                    <div style={{ marginTop: '8px', padding: '8px 10px', backgroundColor: '#FFF1F2', borderRadius: '8px', border: '1px solid #FECDD3', fontSize: '11px', color: '#9F1239' }}>
                      <strong>Catatan Reviewer:</strong> {item.reviewerNotes}
                    </div>
                  )}

                  {/* Actions for this portfolio item */}
                  <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginTop: '10px', paddingTop: '8px', borderTop: '1px dashed var(--color-border)' }}>
                    {(item.fileUrl || item.link) ? (
                      <a
                        href={item.fileUrl || item.link}
                        target="_blank"
                        rel="noopener noreferrer"
                        style={{
                          display: 'inline-flex',
                          alignItems: 'center',
                          gap: '4px',
                          fontSize: '11.5px',
                          fontWeight: 600,
                          color: 'var(--color-primary)',
                          textDecoration: 'none',
                        }}
                      >
                        <ExternalLink size={12} />
                        <span>Lihat Dokumen / Bukti ↗</span>
                      </a>
                    ) : (
                      <span style={{ fontSize: '11px', color: 'var(--color-text-muted)' }}>Tidak ada tautan berkas</span>
                    )}

                    <button
                      type="button"
                      onClick={() => openPortfolioReviewModal(student.id, student.name, item)}
                      className="btn btn-primary btn-sm"
                      style={{ fontSize: '11px', padding: '3px 10px' }}
                    >
                      Moderasi / Review
                    </button>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>

        <div style={{ display: 'flex', justifyContent: 'flex-end' }}>
          <button onClick={closeAllModals} className="btn btn-outline btn-sm">
            Tutup
          </button>
        </div>
      </div>
    </div>
  );
};
