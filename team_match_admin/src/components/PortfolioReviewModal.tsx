import React, { useState } from 'react';
import { useAdmin } from '../context/AdminContext';
import { X, CheckCircle, AlertTriangle, ExternalLink, Calendar, Award, User, Send } from 'lucide-react';

export const PortfolioReviewModal: React.FC = () => {
  const { portfolioReviewModalData, closePortfolioReviewModal, verifyStudentPortfolio, requestStudentPortfolioRevision } = useAdmin();

  const [isRevisionOpen, setIsRevisionOpen] = useState(false);
  const [revisionNotes, setRevisionNotes] = useState('');

  if (!portfolioReviewModalData) return null;

  const { studentId, studentName, item } = portfolioReviewModalData;

  const quickRevisionSuggestions = [
    'Tautan repositori atau file belum di-set public (permission denied).',
    'Berkas sertifikat buram/tidak terbaca jelas. Mohon unggah scan resolusi tinggi.',
    'Deskripsi peran dan teknologi yang digunakan kurang mendalam.',
  ];

  const handleApprove = () => {
    verifyStudentPortfolio(studentId, item.id);
  };

  const handleRequestRevision = (e: React.FormEvent) => {
    e.preventDefault();
    if (!revisionNotes.trim()) return;
    requestStudentPortfolioRevision(studentId, item.id, revisionNotes.trim());
    setIsRevisionOpen(false);
    setRevisionNotes('');
  };

  return (
    <div
      style={{
        position: 'fixed',
        inset: 0,
        backgroundColor: 'rgba(15, 23, 42, 0.65)',
        backdropFilter: 'blur(4px)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        zIndex: 9999,
        padding: '16px',
      }}
      onClick={closePortfolioReviewModal}
    >
      <div
        className="tm-card"
        style={{
          width: '100%',
          maxWidth: '620px',
          maxHeight: '90vh',
          overflowY: 'auto',
          backgroundColor: '#FFFFFF',
          borderRadius: '20px',
          padding: '24px',
          boxShadow: '0 25px 50px -12px rgba(0, 0, 0, 0.25)',
          border: '1px solid #BFDBFE',
        }}
        onClick={(e) => e.stopPropagation()}
      >
        {/* Header */}
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '16px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
            <div
              style={{
                width: '40px',
                height: '40px',
                borderRadius: '10px',
                backgroundColor: '#EFF6FF',
                color: 'var(--color-primary)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <Award size={22} />
            </div>
            <div>
              <h3 style={{ fontSize: '18px', fontWeight: 800, color: 'var(--color-text-primary)', margin: 0 }}>
                Verifikasi Portofolio Mahasiswa
              </h3>
              <p style={{ fontSize: '12.5px', color: 'var(--color-text-secondary)', margin: '2px 0 0' }}>
                Moderasi berkas resmi untuk kalkulasi algoritma SPK SAW (Kriteria C5)
              </p>
            </div>
          </div>
          <button
            onClick={closePortfolioReviewModal}
            style={{
              background: 'none',
              border: 'none',
              color: 'var(--color-text-muted)',
              cursor: 'pointer',
              padding: '4px',
            }}
          >
            <X size={20} />
          </button>
        </div>

        {/* Student Identity Pill */}
        <div
          style={{
            padding: '10px 14px',
            backgroundColor: '#F8FAFC',
            borderRadius: '12px',
            border: '1px solid #E2E8F0',
            marginBottom: '16px',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <User size={16} color="var(--color-primary)" />
            <span style={{ fontSize: '13px', fontWeight: 700, color: 'var(--color-text-primary)' }}>
              {studentName}
            </span>
          </div>
          <span style={{ fontSize: '12px', color: 'var(--color-text-muted)', fontWeight: 600 }}>
            ID: {studentId}
          </span>
        </div>

        {/* Certificate / Project Preview */}
        {item.imageUrl && (
          <div
            style={{
              width: '100%',
              height: '220px',
              borderRadius: '12px',
              overflow: 'hidden',
              backgroundColor: '#F1F5F9',
              marginBottom: '16px',
              border: '1px solid #CBD5E1',
            }}
          >
            <img
              src={item.imageUrl}
              alt={item.title}
              style={{ width: '100%', height: '100%', objectFit: 'cover' }}
            />
          </div>
        )}

        {/* Portfolio Details */}
        <div style={{ marginBottom: '18px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '8px', flexWrap: 'wrap' }}>
            {item.verificationStatus === 'verified' && (
              <span className="badge" style={{ backgroundColor: '#ECFDF5', color: '#059669', border: '1px solid #A7F3D0', fontWeight: 700, fontSize: '11px' }}>
                <CheckCircle size={12} />
                <span>Terverifikasi (ACC)</span>
              </span>
            )}
            {item.verificationStatus === 'pending' && (
              <span className="badge" style={{ backgroundColor: '#FFFBEB', color: '#D97706', border: '1px solid #FDE68A', fontWeight: 700, fontSize: '11px' }}>
                ⏳ Menunggu Review Dosen
              </span>
            )}
            {item.verificationStatus === 'revision' && (
              <span className="badge" style={{ backgroundColor: '#FFF1F2', color: '#E11D48', border: '1px solid #FECDD3', fontWeight: 700, fontSize: '11px' }}>
                <AlertTriangle size={12} />
                <span>Perlu Revisi</span>
              </span>
            )}
            {item.date && (
              <span style={{ fontSize: '12px', color: 'var(--color-text-muted)', display: 'flex', alignItems: 'center', gap: '4px' }}>
                <Calendar size={13} />
                <span>{item.date}</span>
              </span>
            )}
          </div>

          <h4 style={{ fontSize: '16px', fontWeight: 800, color: 'var(--color-text-primary)', marginBottom: '8px', lineHeight: 1.4 }}>
            {item.title}
          </h4>
          <p style={{ fontSize: '13px', color: 'var(--color-text-secondary)', lineHeight: 1.6, margin: '0 0 12px' }}>
            {item.description}
          </p>

          {(item.fileUrl || item.link) && (
            <a
              href={item.fileUrl || item.link}
              target="_blank"
              rel="noopener noreferrer"
              style={{
                display: 'inline-flex',
                alignItems: 'center',
                gap: '6px',
                padding: '8px 12px',
                borderRadius: '8px',
                backgroundColor: '#EFF6FF',
                border: '1px solid #BFDBFE',
                color: 'var(--color-primary)',
                fontSize: '12.5px',
                fontWeight: 600,
                textDecoration: 'none',
              }}
            >
              <ExternalLink size={14} />
              <span>{item.fileUrl ? 'Buka Berkas Portofolio / Dokumen (PDF) ↗' : 'Buka Tautan Portofolio / Bukti Eksternal ↗'}</span>
            </a>
          )}
        </div>

        {/* Existing Reviewer Notes if revision */}
        {item.reviewerNotes && (
          <div
            style={{
              padding: '12px',
              backgroundColor: item.verificationStatus === 'verified' ? '#ECFDF5' : '#FFF1F2',
              borderRadius: '10px',
              border: `1px solid ${item.verificationStatus === 'verified' ? '#A7F3D0' : '#FECDD3'}`,
              marginBottom: '18px',
            }}
          >
            <span
              style={{
                display: 'block',
                fontSize: '11.5px',
                fontWeight: 700,
                color: item.verificationStatus === 'verified' ? '#065F46' : '#9F1239',
                marginBottom: '4px',
              }}
            >
              {item.verificationStatus === 'verified' ? 'Catatan Validasi Dosen:' : 'Catatan Revisi Terakhir:'}
            </span>
            <p style={{ fontSize: '12.5px', color: item.verificationStatus === 'verified' ? '#047857' : '#BE123C', margin: 0 }}>
              {item.reviewerNotes}
            </p>
          </div>
        )}

        {/* Revision Input Box */}
        {isRevisionOpen && (
          <form onSubmit={handleRequestRevision} style={{ marginBottom: '18px', padding: '16px', backgroundColor: '#FFF1F2', borderRadius: '12px', border: '1px solid #FECDD3' }}>
            <label style={{ display: 'block', fontSize: '12.5px', fontWeight: 700, color: '#9F1239', marginBottom: '6px' }}>
              Tulis Catatan Perbaikan untuk {studentName} *
            </label>
            <textarea
              className="tm-input"
              value={revisionNotes}
              onChange={(e) => setRevisionNotes(e.target.value)}
              placeholder="Jelaskan bagian mana yang perlu diperbaiki (contoh: akses link figma tertutup, berkas tidak jelas, dsb)..."
              rows={3}
              required
              style={{ width: '100%', backgroundColor: '#FFFFFF', resize: 'vertical' }}
            />

            <div style={{ display: 'flex', gap: '6px', flexWrap: 'wrap', marginTop: '8px' }}>
              {quickRevisionSuggestions.map((suggestion, i) => (
                <button
                  key={i}
                  type="button"
                  onClick={() => setRevisionNotes(suggestion)}
                  style={{
                    padding: '3px 8px',
                    fontSize: '11px',
                    borderRadius: '6px',
                    backgroundColor: '#FFE4E6',
                    border: '1px solid #FDA4AF',
                    color: '#9F1239',
                    cursor: 'pointer',
                  }}
                >
                  + {suggestion.slice(0, 32)}...
                </button>
              ))}
            </div>

            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '8px', marginTop: '12px' }}>
              <button
                type="button"
                className="btn btn-outline"
                onClick={() => setIsRevisionOpen(false)}
                style={{ padding: '6px 12px', fontSize: '12px' }}
              >
                Batal
              </button>
              <button
                type="submit"
                className="btn"
                style={{
                  padding: '6px 14px',
                  fontSize: '12px',
                  backgroundColor: '#E11D48',
                  color: '#FFFFFF',
                  border: 'none',
                  display: 'inline-flex',
                  alignItems: 'center',
                  gap: '6px',
                }}
              >
                <Send size={13} />
                <span>Kirim Permintaan Revisi</span>
              </button>
            </div>
          </form>
        )}

        {/* Action Moderation Footer */}
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', borderTop: '1px solid #F1F5F9', paddingTop: '16px' }}>
          <button
            type="button"
            className="btn btn-outline"
            onClick={closePortfolioReviewModal}
            style={{ padding: '8px 16px', fontSize: '13px' }}
          >
            Tutup
          </button>

          <div style={{ display: 'flex', gap: '10px' }}>
            {!isRevisionOpen && (
              <button
                type="button"
                onClick={() => setIsRevisionOpen(true)}
                style={{
                  padding: '8px 16px',
                  fontSize: '13px',
                  fontWeight: 700,
                  borderRadius: '10px',
                  backgroundColor: '#FFF1F2',
                  color: '#E11D48',
                  border: '1px solid #FECDD3',
                  cursor: 'pointer',
                  display: 'inline-flex',
                  alignItems: 'center',
                  gap: '6px',
                }}
              >
                <AlertTriangle size={15} />
                <span>Minta Revisi</span>
              </button>
            )}

            <button
              type="button"
              onClick={handleApprove}
              style={{
                padding: '8px 18px',
                fontSize: '13px',
                fontWeight: 700,
                borderRadius: '10px',
                backgroundColor: '#059669',
                color: '#FFFFFF',
                border: 'none',
                cursor: 'pointer',
                display: 'inline-flex',
                alignItems: 'center',
                gap: '6px',
                boxShadow: '0 4px 12px rgba(5, 150, 105, 0.25)',
              }}
            >
              <CheckCircle size={16} />
              <span>Setujui Portofolio (ACC)</span>
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};
