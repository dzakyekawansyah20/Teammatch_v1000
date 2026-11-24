import React, { useState } from 'react';
import { useAdmin } from '../context/AdminContext';
import { RefreshCw, Check, Award, Clock, AlertTriangle } from 'lucide-react';

export const StudentsView: React.FC = () => {
  const { students, globalSearch, simulateSiakadSync, openStudentDetailModal, openPortfolioReviewModal } = useAdmin();

  const [prodiFilter, setProdiFilter] = useState('all');
  const [verificationFilter, setVerificationFilter] = useState<'all' | 'pending' | 'verified' | 'revision'>('all');

  const pendingCount = students.filter((s) => s.portfolioVerificationStatus === 'pending').length;
  const verifiedCount = students.filter((s) => s.portfolioVerificationStatus === 'verified').length;
  const revisionCount = students.filter((s) => s.portfolioVerificationStatus === 'revision').length;

  const filteredStudents = students.filter((s) => {
    const matchProdi = prodiFilter === 'all' || s.prodi === prodiFilter;
    const matchVerification =
      verificationFilter === 'all' || s.portfolioVerificationStatus === verificationFilter;

    const q = globalSearch.toLowerCase().trim();
    const matchSearch =
      !q ||
      s.name.toLowerCase().includes(q) ||
      s.nim.includes(q) ||
      s.prodi.toLowerCase().includes(q) ||
      s.skills.some((sk) => sk.toLowerCase().includes(q));

    return matchProdi && matchVerification && matchSearch;
  });

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {/* Header */}
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', flexWrap: 'wrap', gap: '12px' }}>
        <div>
          <h2 style={{ fontSize: '20px', fontWeight: 900, color: 'var(--color-text-primary)', letterSpacing: '-0.3px' }}>
            Basis Data Mahasiswa PJBL
          </h2>
          <p style={{ fontSize: '12.5px', color: 'var(--color-text-secondary)', marginTop: '2px' }}>
            Daftar mahasiswa terdaftar, indeks prestasi, status tim, dan sinkronisasi SIAKAD.
          </p>
        </div>

        <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
          <select
            className="input-field"
            style={{ width: 'auto', minWidth: '190px', height: '38px', fontSize: '12.5px' }}
            value={prodiFilter}
            onChange={(e) => setProdiFilter(e.target.value)}
          >
            <option value="all">Semua Program Studi</option>
            <option value="Teknik Informatika">Teknik Informatika</option>
            <option value="Sistem Informasi">Sistem Informasi</option>
            <option value="Teknik Komputer">Teknik Komputer</option>
            <option value="Desain Komunikasi Visual">Desain Komunikasi Visual</option>
            <option value="Teknik Elektronika">Teknik Elektronika</option>
          </select>

          <button
            onClick={simulateSiakadSync}
            className="btn btn-primary btn-sm"
            style={{ height: '38px' }}
          >
            <RefreshCw size={14} />
            <span>Sinkronkan SIAKAD</span>
          </button>
        </div>
      </div>

      {/* Verification Filter Tabs */}
      <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap' }}>
        <button
          type="button"
          onClick={() => setVerificationFilter('all')}
          className={`btn btn-sm ${verificationFilter === 'all' ? 'btn-primary' : 'btn-outline'}`}
          style={{ fontSize: '12px' }}
        >
          Semua ({students.length})
        </button>
        <button
          type="button"
          onClick={() => setVerificationFilter('pending')}
          className={`btn btn-sm ${verificationFilter === 'pending' ? 'btn-primary' : 'btn-outline'}`}
          style={{
            fontSize: '12px',
            borderColor: '#FDE68A',
            color: verificationFilter === 'pending' ? '#fff' : '#D97706',
            backgroundColor: verificationFilter === 'pending' ? '#D97706' : '#FFFBEB',
          }}
        >
          <Clock size={13} />
          <span>Menunggu Verifikasi ({pendingCount})</span>
        </button>
        <button
          type="button"
          onClick={() => setVerificationFilter('verified')}
          className={`btn btn-sm ${verificationFilter === 'verified' ? 'btn-primary' : 'btn-outline'}`}
          style={{
            fontSize: '12px',
            borderColor: '#A7F3D0',
            color: verificationFilter === 'verified' ? '#fff' : '#059669',
            backgroundColor: verificationFilter === 'verified' ? '#059669' : '#ECFDF5',
          }}
        >
          <Check size={13} />
          <span>Terverifikasi ({verifiedCount})</span>
        </button>
        <button
          type="button"
          onClick={() => setVerificationFilter('revision')}
          className={`btn btn-sm ${verificationFilter === 'revision' ? 'btn-primary' : 'btn-outline'}`}
          style={{
            fontSize: '12px',
            borderColor: '#FECDD3',
            color: verificationFilter === 'revision' ? '#fff' : '#E11D48',
            backgroundColor: verificationFilter === 'revision' ? '#E11D48' : '#FFF1F2',
          }}
        >
          <AlertTriangle size={13} />
          <span>Perlu Revisi ({revisionCount})</span>
        </button>
      </div>

      {/* Table */}
      <div className="admin-table-container">
        <table className="admin-table">
          <thead>
            <tr>
              <th>Nama & NIM Mahasiswa</th>
              <th>Program Studi</th>
              <th>IPK</th>
              <th>Keahlian Utama</th>
              <th>Portofolio & Verifikasi</th>
              <th>Status Tim PJBL</th>
              <th style={{ textAlign: 'right' }}>Aksi</th>
            </tr>
          </thead>
          <tbody>
            {filteredStudents.length === 0 ? (
              <tr>
                <td colSpan={7} style={{ textAlign: 'center', padding: '36px', color: 'var(--color-text-muted)' }}>
                  Tidak ada mahasiswa yang sesuai dengan filter.
                </td>
              </tr>
            ) : (
              filteredStudents.map((s) => (
                <tr key={s.id}>
                  {/* Avatar, Name & NIM */}
                  <td>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                      <div style={{ position: 'relative', width: '38px', height: '38px', flexShrink: 0 }}>
                        {s.avatar ? (
                          <img
                            src={s.avatar}
                            alt={s.name}
                            style={{ width: '38px', height: '38px', borderRadius: '50%', objectFit: 'cover', border: '1px solid var(--color-border)' }}
                            onError={(e) => {
                              (e.target as HTMLElement).style.display = 'none';
                              const fallback = (e.target as HTMLElement).nextElementSibling as HTMLElement;
                              if (fallback) fallback.style.display = 'flex';
                            }}
                          />
                        ) : null}
                        <div
                          style={{
                            display: s.avatar ? 'none' : 'flex',
                            width: '38px',
                            height: '38px',
                            borderRadius: '50%',
                            backgroundColor: '#E2E8F0',
                            color: '#475569',
                            alignItems: 'center',
                            justifyContent: 'center',
                            fontWeight: 700,
                            fontSize: '14px',
                            border: '1px solid var(--color-border)',
                          }}
                        >
                          {s.name.charAt(0).toUpperCase()}
                        </div>
                      </div>
                      <div>
                        <p style={{ fontSize: '13.5px', fontWeight: 700, color: 'var(--color-text-primary)' }}>
                          {s.name}
                        </p>
                        <p style={{ fontSize: '11px', color: 'var(--color-text-muted)' }}>
                          NIM: {s.nim} • {s.email}
                        </p>
                      </div>
                    </div>
                  </td>

                  {/* Prodi */}
                  <td>
                    <span style={{ fontSize: '12.5px', fontWeight: 600, color: 'var(--color-text-primary)' }}>
                      {s.prodi}
                    </span>
                    <span style={{ fontSize: '10.5px', color: 'var(--color-text-muted)', display: 'block' }}>
                      Angkatan {s.cohort}
                    </span>
                  </td>

                  {/* IPK */}
                  <td>
                    <span style={{ fontSize: '13px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                      {s.gpa.toFixed(2)}
                    </span>
                  </td>

                  {/* Skills */}
                  <td>
                    <div style={{ display: 'flex', flexWrap: 'wrap', gap: '4px', maxWidth: '200px' }}>
                      {s.skills.slice(0, 3).map((sk) => (
                        <span
                          key={sk}
                          style={{
                            fontSize: '10.5px',
                            fontWeight: 600,
                            padding: '2px 8px',
                            borderRadius: '6px',
                            backgroundColor: '#F1F5F9',
                            color: '#475569',
                          }}
                        >
                          {sk}
                        </span>
                      ))}
                      {s.skills.length > 3 && (
                        <span
                          style={{
                            fontSize: '10.5px',
                            fontWeight: 600,
                            padding: '2px 6px',
                            borderRadius: '6px',
                            backgroundColor: '#F1F5F9',
                            color: '#94A3B8',
                          }}
                        >
                          +{s.skills.length - 3}
                        </span>
                      )}
                    </div>
                  </td>

                  {/* Portofolio & Verifikasi */}
                  <td>
                    <div style={{ display: 'flex', flexDirection: 'column', gap: '4px', alignItems: 'flex-start' }}>
                      {s.portfolioVerificationStatus === 'verified' && (
                        <span className="badge" style={{ backgroundColor: '#ECFDF5', color: '#059669', border: '1px solid #A7F3D0', fontWeight: 700, fontSize: '10.5px' }}>
                          ✓ Terverifikasi (ACC)
                        </span>
                      )}
                      {s.portfolioVerificationStatus === 'pending' && (
                        <span className="badge" style={{ backgroundColor: '#FFFBEB', color: '#D97706', border: '1px solid #FDE68A', fontWeight: 700, fontSize: '10.5px' }}>
                          ⏳ Menunggu Review
                        </span>
                      )}
                      {s.portfolioVerificationStatus === 'revision' && (
                        <span className="badge" style={{ backgroundColor: '#FFF1F2', color: '#E11D48', border: '1px solid #FECDD3', fontWeight: 700, fontSize: '10.5px' }}>
                          ⚠️ Perlu Revisi
                        </span>
                      )}
                      {(!s.portfolioVerificationStatus || s.portfolioVerificationStatus === 'unsubmitted') && (
                        <span style={{ fontSize: '11px', color: 'var(--color-text-muted)' }}>Belum Unggah</span>
                      )}

                      {s.portfolioItems && s.portfolioItems.length > 0 && (
                        <button
                          type="button"
                          onClick={() => openPortfolioReviewModal(s.id, s.name, s.portfolioItems![0])}
                          style={{
                            padding: '3px 8px',
                            fontSize: '11px',
                            fontWeight: 700,
                            borderRadius: '6px',
                            backgroundColor: '#EFF6FF',
                            color: 'var(--color-primary)',
                            border: '1px solid #BFDBFE',
                            cursor: 'pointer',
                            marginTop: '2px',
                          }}
                        >
                          Review ({s.portfolioItems.length}) &rarr;
                        </button>
                      )}
                    </div>
                  </td>

                  {/* Status Tim */}
                  <td>
                    {s.statusTeam === 'Belum Ada Tim' ? (
                      <span className="badge badge-warning" style={{ fontSize: '11px' }}>
                        Belum Ada Tim
                      </span>
                    ) : (
                      <div style={{ display: 'flex', flexDirection: 'column', gap: '3px', alignItems: 'flex-start' }}>
                        <span className={`badge ${s.statusTeam === 'Ketua Tim' ? 'badge-primary' : 'badge-success'}`} style={{ fontSize: '11px' }}>
                          <Check size={12} />
                          {s.statusTeam}
                        </span>
                        {s.activeProjectName && (
                          <span style={{ fontSize: '11px', color: 'var(--color-primary)', fontWeight: 600, maxWidth: '160px', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }} title={s.activeProjectName}>
                            {s.activeProjectName}
                          </span>
                        )}
                      </div>
                    )}
                  </td>

                  {/* Aksi */}
                  <td style={{ textAlign: 'right' }}>
                    <button
                      onClick={() => openStudentDetailModal(s.id)}
                      className="btn btn-outline btn-sm"
                      style={{ padding: '4px 12px', fontSize: '11.5px' }}
                    >
                      Detail
                    </button>
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
};
