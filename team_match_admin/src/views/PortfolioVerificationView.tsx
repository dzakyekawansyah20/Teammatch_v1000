import React, { useState, useMemo } from 'react';
import { useAdmin } from '../context/AdminContext';
import type { PortfolioItem, StudentProfile } from '../types';
import {
  ShieldCheck,
  Clock,
  AlertTriangle,
  Award,
  CheckCircle2,
  ExternalLink,
  Search,
  Filter,
  Eye,
  Calendar,
  User,
  GraduationCap,
  Sparkles,
} from 'lucide-react';

export const PortfolioVerificationView: React.FC = () => {
  const {
    students,
    verifyStudentPortfolio,
    openPortfolioReviewModal,
    showToast,
    globalSearch,
    setGlobalSearch,
  } = useAdmin();

  const [statusFilter, setStatusFilter] = useState<'all' | 'pending' | 'verified' | 'revision'>('all');
  const [selectedProdi, setSelectedProdi] = useState<string>('all');
  const [localSearch, setLocalSearch] = useState<string>('');

  // Extract all portfolio items linked with their student profile
  const allPortfolioRecords = useMemo(() => {
    const records: { student: StudentProfile; item: PortfolioItem }[] = [];
    students.forEach((student) => {
      (student.portfolioItems || []).forEach((item) => {
        records.push({ student, item });
      });
    });
    return records;
  }, [students]);

  // Unique Prodis for dropdown filter
  const prodiOptions = useMemo(() => {
    const set = new Set<string>();
    students.forEach((s) => set.add(s.prodi));
    return Array.from(set);
  }, [students]);

  // Stat Counters
  const totalCount = allPortfolioRecords.length;
  const pendingCount = allPortfolioRecords.filter((r) => r.item.verificationStatus === 'pending').length;
  const verifiedCount = allPortfolioRecords.filter((r) => r.item.verificationStatus === 'verified').length;
  const revisionCount = allPortfolioRecords.filter((r) => r.item.verificationStatus === 'revision').length;

  // Filtered records
  const filteredRecords = useMemo(() => {
    const q = (localSearch || globalSearch).toLowerCase().trim();

    return allPortfolioRecords.filter(({ student, item }) => {
      // 1. Status Filter
      if (statusFilter !== 'all') {
        const itemStatus = item.verificationStatus || 'unsubmitted';
        if (itemStatus !== statusFilter) return false;
      }

      // 2. Prodi Filter
      if (selectedProdi !== 'all' && student.prodi !== selectedProdi) {
        return false;
      }

      // 3. Search Query
      if (q) {
        const matchTitle = item.title.toLowerCase().includes(q);
        const matchDesc = item.description.toLowerCase().includes(q);
        const matchStudent = student.name.toLowerCase().includes(q);
        const matchNim = student.nim.toLowerCase().includes(q);
        const matchProdi = student.prodi.toLowerCase().includes(q);
        if (!matchTitle && !matchDesc && !matchStudent && !matchNim && !matchProdi) {
          return false;
        }
      }

      return true;
    });
  }, [allPortfolioRecords, statusFilter, selectedProdi, localSearch, globalSearch]);

  const handleQuickApprove = (studentId: string, item: PortfolioItem) => {
    verifyStudentPortfolio(studentId, item.id);
    showToast(`Portofolio "${item.title}" berhasil di-ACC!`, 'success');
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
      {/* 1. Header Section */}
      <div style={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', flexWrap: 'wrap', gap: '16px' }}>
        <div>
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '4px' }}>
            <div
              style={{
                width: '38px',
                height: '38px',
                borderRadius: '12px',
                background: 'linear-gradient(135deg, #2563EB 0%, #1D4ED8 100%)',
                color: '#FFFFFF',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                boxShadow: '0 4px 12px rgba(37, 99, 235, 0.3)',
              }}
            >
              <ShieldCheck size={22} />
            </div>
            <div>
              <h2 style={{ fontSize: '20px', fontWeight: 800, color: 'var(--color-text-primary)', margin: 0, letterSpacing: '-0.02em' }}>
                Verifikasi Portofolio & Sertifikat Mahasiswa
              </h2>
              <p style={{ fontSize: '13px', color: 'var(--color-text-secondary)', margin: '2px 0 0' }}>
                Validasi keaslian dokumen sertifikat lomba dan kompetensi mahasiswa untuk kalkulasi kriteria SPK SAW C5
              </p>
            </div>
          </div>
        </div>

        {/* Global info pill */}
        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            padding: '8px 14px',
            backgroundColor: '#EFF6FF',
            borderRadius: '12px',
            border: '1px solid #BFDBFE',
            fontSize: '12px',
            color: '#1E40AF',
            fontWeight: 600,
          }}
        >
          <Sparkles size={15} color="#2563EB" />
          <span>Sertifikat ACC otomatis mendongkrak bobot SAW C5 (1.00)</span>
        </div>
      </div>

      {/* 2. Metric Stat Cards */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(220px, 1fr))', gap: '16px' }}>
        {/* Pending Card */}
        <div
          onClick={() => setStatusFilter('pending')}
          className="tm-card tm-card-interactive"
          style={{
            padding: '18px 20px',
            backgroundColor: '#FFFFFF',
            borderRadius: '16px',
            border: statusFilter === 'pending' ? '2px solid #F59E0B' : '1px solid #E2E8F0',
            cursor: 'pointer',
            boxShadow: statusFilter === 'pending' ? '0 4px 16px rgba(245, 158, 11, 0.2)' : undefined,
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '8px' }}>
            <span style={{ fontSize: '12.5px', fontWeight: 700, color: '#92400E' }}>Menunggu Review Dosen</span>
            <div style={{ width: '32px', height: '32px', borderRadius: '8px', backgroundColor: '#FEF3C7', color: '#D97706', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <Clock size={16} />
            </div>
          </div>
          <div style={{ fontSize: '26px', fontWeight: 900, color: '#B45309', lineHeight: 1 }}>
            {pendingCount}
          </div>
          <p style={{ fontSize: '11.5px', color: '#B45309', marginTop: '6px', margin: '6px 0 0' }}>
            Memerlukan persetujuan (ACC) atau revisi
          </p>
        </div>

        {/* Verified Card */}
        <div
          onClick={() => setStatusFilter('verified')}
          className="tm-card tm-card-interactive"
          style={{
            padding: '18px 20px',
            backgroundColor: '#FFFFFF',
            borderRadius: '16px',
            border: statusFilter === 'verified' ? '2px solid #10B981' : '1px solid #E2E8F0',
            cursor: 'pointer',
            boxShadow: statusFilter === 'verified' ? '0 4px 16px rgba(16, 185, 129, 0.2)' : undefined,
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '8px' }}>
            <span style={{ fontSize: '12.5px', fontWeight: 700, color: '#065F46' }}>Terverifikasi (ACC)</span>
            <div style={{ width: '32px', height: '32px', borderRadius: '8px', backgroundColor: '#DCFCE7', color: '#059669', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <CheckCircle2 size={16} />
            </div>
          </div>
          <div style={{ fontSize: '26px', fontWeight: 900, color: '#047857', lineHeight: 1 }}>
            {verifiedCount}
          </div>
          <p style={{ fontSize: '11.5px', color: '#047857', marginTop: '6px', margin: '6px 0 0' }}>
            Lencana resmi aktif & SAW C5 skor 1.00
          </p>
        </div>

        {/* Revision Card */}
        <div
          onClick={() => setStatusFilter('revision')}
          className="tm-card tm-card-interactive"
          style={{
            padding: '18px 20px',
            backgroundColor: '#FFFFFF',
            borderRadius: '16px',
            border: statusFilter === 'revision' ? '2px solid #EF4444' : '1px solid #E2E8F0',
            cursor: 'pointer',
            boxShadow: statusFilter === 'revision' ? '0 4px 16px rgba(239, 68, 68, 0.2)' : undefined,
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '8px' }}>
            <span style={{ fontSize: '12.5px', fontWeight: 700, color: '#991B1B' }}>Perlu Revisi Mahasiswa</span>
            <div style={{ width: '32px', height: '32px', borderRadius: '8px', backgroundColor: '#FEE2E2', color: '#DC2626', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <AlertTriangle size={16} />
            </div>
          </div>
          <div style={{ fontSize: '26px', fontWeight: 900, color: '#B91C1C', lineHeight: 1 }}>
            {revisionCount}
          </div>
          <p style={{ fontSize: '11.5px', color: '#B91C1C', marginTop: '6px', margin: '6px 0 0' }}>
            Menunggu berkas perbaikan diunggah ulang
          </p>
        </div>

        {/* Total Card */}
        <div
          onClick={() => setStatusFilter('all')}
          className="tm-card tm-card-interactive"
          style={{
            padding: '18px 20px',
            backgroundColor: '#FFFFFF',
            borderRadius: '16px',
            border: statusFilter === 'all' ? '2px solid #2563EB' : '1px solid #E2E8F0',
            cursor: 'pointer',
            boxShadow: statusFilter === 'all' ? '0 4px 16px rgba(37, 99, 235, 0.2)' : undefined,
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '8px' }}>
            <span style={{ fontSize: '12.5px', fontWeight: 700, color: '#1E3A8A' }}>Total Portofolio Masuk</span>
            <div style={{ width: '32px', height: '32px', borderRadius: '8px', backgroundColor: '#EFF6FF', color: '#2563EB', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <Award size={16} />
            </div>
          </div>
          <div style={{ fontSize: '26px', fontWeight: 900, color: '#1D4ED8', lineHeight: 1 }}>
            {totalCount}
          </div>
          <p style={{ fontSize: '11.5px', color: '#1D4ED8', marginTop: '6px', margin: '6px 0 0' }}>
            Seluruh berkas terdaftar dari semua prodi
          </p>
        </div>
      </div>

      {/* 3. Filter Bar & Controls */}
      <div
        className="tm-card"
        style={{
          padding: '16px 20px',
          backgroundColor: '#FFFFFF',
          borderRadius: '16px',
          border: '1px solid #E2E8F0',
          display: 'flex',
          flexWrap: 'wrap',
          alignItems: 'center',
          justifyContent: 'space-between',
          gap: '14px',
        }}
      >
        {/* Status Filter Tabs */}
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px', flexWrap: 'wrap' }}>
          <button
            type="button"
            onClick={() => setStatusFilter('all')}
            style={{
              padding: '7px 14px',
              fontSize: '12.5px',
              fontWeight: 700,
              borderRadius: '999px',
              border: statusFilter === 'all' ? '1.5px solid var(--color-primary)' : '1px solid #CBD5E1',
              backgroundColor: statusFilter === 'all' ? '#EFF6FF' : '#FFFFFF',
              color: statusFilter === 'all' ? 'var(--color-primary)' : 'var(--color-text-secondary)',
              cursor: 'pointer',
              transition: 'all 0.15s ease',
            }}
          >
            Semua ({totalCount})
          </button>

          <button
            type="button"
            onClick={() => setStatusFilter('pending')}
            style={{
              padding: '7px 14px',
              fontSize: '12.5px',
              fontWeight: 700,
              borderRadius: '999px',
              border: statusFilter === 'pending' ? '1.5px solid #F59E0B' : '1px solid #CBD5E1',
              backgroundColor: statusFilter === 'pending' ? '#FEF3C7' : '#FFFFFF',
              color: statusFilter === 'pending' ? '#B45309' : 'var(--color-text-secondary)',
              cursor: 'pointer',
              display: 'inline-flex',
              alignItems: 'center',
              gap: '6px',
              transition: 'all 0.15s ease',
            }}
          >
            <Clock size={13} />
            <span>Menunggu Review ({pendingCount})</span>
          </button>

          <button
            type="button"
            onClick={() => setStatusFilter('verified')}
            style={{
              padding: '7px 14px',
              fontSize: '12.5px',
              fontWeight: 700,
              borderRadius: '999px',
              border: statusFilter === 'verified' ? '1.5px solid #10B981' : '1px solid #CBD5E1',
              backgroundColor: statusFilter === 'verified' ? '#DCFCE7' : '#FFFFFF',
              color: statusFilter === 'verified' ? '#047857' : 'var(--color-text-secondary)',
              cursor: 'pointer',
              display: 'inline-flex',
              alignItems: 'center',
              gap: '6px',
              transition: 'all 0.15s ease',
            }}
          >
            <CheckCircle2 size={13} />
            <span>Terverifikasi ({verifiedCount})</span>
          </button>

          <button
            type="button"
            onClick={() => setStatusFilter('revision')}
            style={{
              padding: '7px 14px',
              fontSize: '12.5px',
              fontWeight: 700,
              borderRadius: '999px',
              border: statusFilter === 'revision' ? '1.5px solid #EF4444' : '1px solid #CBD5E1',
              backgroundColor: statusFilter === 'revision' ? '#FEE2E2' : '#FFFFFF',
              color: statusFilter === 'revision' ? '#B91C1C' : 'var(--color-text-secondary)',
              cursor: 'pointer',
              display: 'inline-flex',
              alignItems: 'center',
              gap: '6px',
              transition: 'all 0.15s ease',
            }}
          >
            <AlertTriangle size={13} />
            <span>Perlu Revisi ({revisionCount})</span>
          </button>
        </div>

        {/* Right Search & Prodi Controls */}
        <div style={{ display: 'flex', alignItems: 'center', gap: '10px', flexWrap: 'wrap', flex: '1 1 320px', justifyContent: 'flex-end' }}>
          {/* Prodi Filter */}
          <div style={{ position: 'relative' }}>
            <select
              value={selectedProdi}
              onChange={(e) => setSelectedProdi(e.target.value)}
              className="input-field"
              style={{
                padding: '7px 28px 7px 12px',
                fontSize: '12px',
                height: '38px',
                borderRadius: '10px',
                backgroundColor: '#F8FAFC',
                cursor: 'pointer',
              }}
            >
              <option value="all">Semua Program Studi</option>
              {prodiOptions.map((p) => (
                <option key={p} value={p}>
                  {p}
                </option>
              ))}
            </select>
            <Filter size={13} style={{ position: 'absolute', right: '10px', top: '13px', color: '#94A3B8', pointerEvents: 'none' }} />
          </div>

          {/* Search Box */}
          <div style={{ position: 'relative', width: '220px' }}>
            <Search size={14} style={{ position: 'absolute', left: '10px', top: '12px', color: '#94A3B8' }} />
            <input
              type="text"
              value={localSearch}
              onChange={(e) => setLocalSearch(e.target.value)}
              placeholder="Cari mahasiswa / judul..."
              className="input-field"
              style={{
                paddingLeft: '32px',
                paddingRight: '12px',
                height: '38px',
                fontSize: '12px',
                borderRadius: '10px',
                backgroundColor: '#F8FAFC',
              }}
            />
          </div>
        </div>
      </div>

      {/* 4. Portfolio Cards Grid */}
      {filteredRecords.length === 0 ? (
        <div
          className="tm-card"
          style={{
            padding: '48px 24px',
            textAlign: 'center',
            backgroundColor: '#FFFFFF',
            borderRadius: '20px',
            border: '1px dashed #CBD5E1',
          }}
        >
          <ShieldCheck size={44} color="#94A3B8" style={{ margin: '0 auto 12px' }} />
          <h4 style={{ fontSize: '16px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
            Tidak Ada Dokumen Portofolio yang Sesuai
          </h4>
          <p style={{ fontSize: '13px', color: 'var(--color-text-secondary)', marginTop: '4px', maxWidth: '420px', margin: '4px auto 16px' }}>
            {statusFilter !== 'all'
              ? `Belum ada berkas dengan status "${statusFilter}". Ubah tab filter untuk melihat portofolio lainnya.`
              : 'Belum ada mahasiswa yang mengunggah portofolio atau kata kunci pencarian tidak ditemukan.'}
          </p>
          <button
            type="button"
            onClick={() => {
              setStatusFilter('all');
              setSelectedProdi('all');
              setLocalSearch('');
              setGlobalSearch('');
            }}
            className="btn btn-outline btn-sm"
          >
            Reset Semua Filter
          </button>
        </div>
      ) : (
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(360px, 1fr))', gap: '20px' }}>
          {filteredRecords.map(({ student, item }) => {
            const isPending = item.verificationStatus === 'pending';
            const isVerified = item.verificationStatus === 'verified';
            const isRevision = item.verificationStatus === 'revision';

            return (
              <div
                key={`${student.id}-${item.id}`}
                className="tm-card tm-card-interactive"
                style={{
                  backgroundColor: '#FFFFFF',
                  borderRadius: '18px',
                  border: isPending
                    ? '1.5px solid #FCD34D'
                    : isVerified
                    ? '1.5px solid #BBF7D0'
                    : isRevision
                    ? '1.5px solid #FECACA'
                    : '1px solid #E2E8F0',
                  overflow: 'hidden',
                  display: 'flex',
                  flexDirection: 'column',
                  justifyContent: 'space-between',
                  boxShadow: '0 4px 14px rgba(15, 23, 42, 0.04)',
                }}
              >
                <div>
                  {/* Student Header Bar */}
                  <div
                    style={{
                      padding: '14px 16px',
                      backgroundColor: '#F8FAFC',
                      borderBottom: '1px solid #E2E8F0',
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'space-between',
                    }}
                  >
                    <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                      <div style={{ position: 'relative', width: '38px', height: '38px', flexShrink: 0 }}>
                        {student.avatar ? (
                          <img
                            src={student.avatar}
                            alt={student.name}
                            style={{
                              width: '38px',
                              height: '38px',
                              borderRadius: '50%',
                              objectFit: 'cover',
                              border: '1px solid var(--color-border)',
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
                            width: '38px',
                            height: '38px',
                            borderRadius: '50%',
                            backgroundColor: 'var(--color-primary)',
                            color: '#FFFFFF',
                            alignItems: 'center',
                            justifyContent: 'center',
                            fontWeight: 800,
                            fontSize: '14px',
                            flexShrink: 0,
                          }}
                        >
                          {student.name.charAt(0)}
                        </div>
                      </div>
                      <div>
                        <div style={{ fontSize: '13px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                          {student.name}
                        </div>
                        <div style={{ fontSize: '11px', color: 'var(--color-text-secondary)', display: 'flex', alignItems: 'center', gap: '6px' }}>
                          <span>NIM: {student.nim}</span>
                          <span>•</span>
                          <span>{student.prodi}</span>
                        </div>
                      </div>
                    </div>

                    {/* Status Chip */}
                    {isVerified && (
                      <span
                        style={{
                          fontSize: '11px',
                          fontWeight: 800,
                          padding: '3px 9px',
                          borderRadius: '999px',
                          backgroundColor: '#DCFCE7',
                          color: '#15803D',
                          display: 'inline-flex',
                          alignItems: 'center',
                          gap: '4px',
                        }}
                      >
                        <CheckCircle2 size={12} />
                        <span>ACC Dosen</span>
                      </span>
                    )}
                    {isPending && (
                      <span
                        style={{
                          fontSize: '11px',
                          fontWeight: 800,
                          padding: '3px 9px',
                          borderRadius: '999px',
                          backgroundColor: '#FEF3C7',
                          color: '#B45309',
                          display: 'inline-flex',
                          alignItems: 'center',
                          gap: '4px',
                        }}
                      >
                        <Clock size={12} />
                        <span>Menunggu</span>
                      </span>
                    )}
                    {isRevision && (
                      <span
                        style={{
                          fontSize: '11px',
                          fontWeight: 800,
                          padding: '3px 9px',
                          borderRadius: '999px',
                          backgroundColor: '#FEE2E2',
                          color: '#B91C1C',
                          display: 'inline-flex',
                          alignItems: 'center',
                          gap: '4px',
                        }}
                      >
                        <AlertTriangle size={12} />
                        <span>Revisi</span>
                      </span>
                    )}
                  </div>

                  {/* Certificate Thumbnail Banner */}
                  <div
                    style={{
                      height: '160px',
                      backgroundColor: '#0F172A',
                      position: 'relative',
                      overflow: 'hidden',
                      cursor: 'pointer',
                    }}
                    onClick={() => openPortfolioReviewModal(student.id, student.name, item)}
                    title="Klik untuk melihat pratinjau penuh"
                  >
                    {item.imageUrl ? (
                      <img
                        src={item.imageUrl}
                        alt={item.title}
                        style={{ width: '100%', height: '100%', objectFit: 'contain' }}
                      />
                    ) : (
                      <div
                        style={{
                          width: '100%',
                          height: '100%',
                          display: 'flex',
                          flexDirection: 'column',
                          alignItems: 'center',
                          justifyContent: 'center',
                          background: 'linear-gradient(135deg, #1E293B 0%, #0F172A 100%)',
                          color: '#93C5FD',
                          gap: '8px',
                        }}
                      >
                        <Award size={44} />
                        <span style={{ fontSize: '12px', fontWeight: 600, color: '#CBD5E1' }}>
                          Dokumen / Berkas Portofolio (PDF)
                        </span>
                      </div>
                    )}
                    <div
                      style={{
                        position: 'absolute',
                        inset: 0,
                        background: 'linear-gradient(to top, rgba(15, 23, 42, 0.75) 0%, transparent 60%)',
                      }}
                    />
                    <div
                      style={{
                        position: 'absolute',
                        bottom: '8px',
                        left: '12px',
                        right: '12px',
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'space-between',
                        color: '#FFFFFF',
                        fontSize: '11px',
                      }}
                    >
                      <span style={{ display: 'flex', alignItems: 'center', gap: '4px' }}>
                        <Calendar size={12} color="#93C5FD" />
                        <span>{item.date || 'Tahun 2026'}</span>
                      </span>
                      <span
                        style={{
                          backgroundColor: 'rgba(255, 255, 255, 0.25)',
                          backdropFilter: 'blur(4px)',
                          padding: '2px 8px',
                          borderRadius: '6px',
                          fontSize: '10.5px',
                          fontWeight: 600,
                          display: 'flex',
                          alignItems: 'center',
                          gap: '4px',
                        }}
                      >
                        <Eye size={11} />
                        <span>Pratinjau Berkas</span>
                      </span>
                    </div>
                  </div>

                  {/* Content Body */}
                  <div style={{ padding: '16px' }}>
                    <h4 style={{ fontSize: '14.5px', fontWeight: 800, color: 'var(--color-text-primary)', marginBottom: '6px', lineHeight: 1.35 }}>
                      {item.title}
                    </h4>

                    <p style={{ fontSize: '12.5px', color: 'var(--color-text-secondary)', lineHeight: 1.5, margin: 0, marginBottom: '12px' }}>
                      {item.description}
                    </p>

                    {/* External Link or File Link */}
                    {(item.fileUrl || item.link) && (
                      <div style={{ marginBottom: '12px' }}>
                        <a
                          href={item.fileUrl || item.link}
                          target="_blank"
                          rel="noreferrer"
                          style={{
                            fontSize: '12px',
                            color: 'var(--color-primary)',
                            fontWeight: 600,
                            textDecoration: 'none',
                            display: 'inline-flex',
                            alignItems: 'center',
                            gap: '4px',
                            wordBreak: 'break-all',
                          }}
                        >
                          <ExternalLink size={12} />
                          <span>{item.fileUrl ? 'Buka Berkas Sertifikat (PDF) ↗' : (item.link || '')}</span>
                        </a>
                      </div>
                    )}

                    {/* Revision Note Box if revision requested */}
                    {isRevision && item.reviewerNotes && (
                      <div
                        style={{
                          padding: '10px 12px',
                          backgroundColor: '#FFF1F2',
                          borderRadius: '10px',
                          border: '1px solid #FECDD3',
                          marginBottom: '10px',
                        }}
                      >
                        <div style={{ fontSize: '11px', fontWeight: 800, color: '#BE123C', marginBottom: '2px', display: 'flex', alignItems: 'center', gap: '4px' }}>
                          <AlertTriangle size={12} />
                          <span>Catatan Revisi dari Dosen:</span>
                        </div>
                        <p style={{ fontSize: '12px', color: '#9F1239', margin: 0, lineHeight: 1.45 }}>
                          "{item.reviewerNotes}"
                        </p>
                      </div>
                    )}

                    {/* Verified Notice */}
                    {isVerified && (
                      <div
                        style={{
                          padding: '8px 12px',
                          backgroundColor: '#F0FDF4',
                          borderRadius: '10px',
                          border: '1px solid #BBF7D0',
                          marginBottom: '10px',
                          display: 'flex',
                          alignItems: 'center',
                          gap: '6px',
                        }}
                      >
                        <CheckCircle2 size={14} color="#059669" />
                        <span style={{ fontSize: '11.5px', color: '#047857', fontWeight: 600 }}>
                          Disetujui Dosen Pembina PJBL • SAW C5 Max (1.00)
                        </span>
                      </div>
                    )}
                  </div>
                </div>

                {/* Footer Action Buttons */}
                <div
                  style={{
                    padding: '12px 16px',
                    backgroundColor: '#F8FAFC',
                    borderTop: '1px solid #E2E8F0',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'space-between',
                    gap: '10px',
                  }}
                >
                  <button
                    type="button"
                    onClick={() => openPortfolioReviewModal(student.id, student.name, item)}
                    className="btn btn-outline btn-sm"
                    style={{
                      flex: 1,
                      display: 'inline-flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                      gap: '5px',
                      fontSize: '12px',
                      fontWeight: 700,
                    }}
                  >
                    <Eye size={13} />
                    <span>Review Lengkap</span>
                  </button>

                  {isPending && (
                    <button
                      type="button"
                      onClick={() => handleQuickApprove(student.id, item)}
                      className="btn btn-success btn-sm"
                      style={{
                        padding: '6px 14px',
                        fontSize: '12px',
                        fontWeight: 700,
                        display: 'inline-flex',
                        alignItems: 'center',
                        gap: '5px',
                      }}
                    >
                      <CheckCircle2 size={13} />
                      <span>ACC / Setujui</span>
                    </button>
                  )}
                </div>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
};
