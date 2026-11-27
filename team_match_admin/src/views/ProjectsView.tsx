import React, { useState } from 'react';
import { useAdmin } from '../context/AdminContext';
import {
  Eye,
  ImageOff,
  ArrowUpRight,
  Check,
  X,
  UserPlus,
  Trash2,
  FolderSearch,
} from 'lucide-react';
import type { ProjectItem } from '../types';

export const ProjectsView: React.FC = () => {
  const {
    projects,
    globalSearch,
    updateProjectStatus,
    openProjectDetailModal,
    openInterventionModal,
    openDeleteProjectModal,
  } = useAdmin();

  const [statusFilter, setStatusFilter] = useState<'all' | 'pending' | 'open' | 'completed'>('all');

  const filteredProjects = projects.filter((p) => {
    // Status match
    let matchStatus = true;
    if (statusFilter === 'pending') matchStatus = p.status === 'pending';
    else if (statusFilter === 'open') matchStatus = p.status === 'open' || p.status === 'approved';
    else if (statusFilter === 'completed') matchStatus = p.status === 'completed';

    // Search match
    const q = globalSearch.toLowerCase().trim();
    const matchSearch =
      !q ||
      p.title.toLowerCase().includes(q) ||
      p.ownerName.toLowerCase().includes(q) ||
      p.category.toLowerCase().includes(q) ||
      p.prodi.toLowerCase().includes(q);

    return matchStatus && matchSearch;
  });

  const getStatusBadge = (status: ProjectItem['status']) => {
    if (status === 'approved' || status === 'open') {
      return (
        <span className="badge badge-success" style={{ fontSize: '11px' }}>
          <span className="w-1.5 h-1.5 rounded-full bg-emerald-500"></span>
          Aktif
        </span>
      );
    } else if (status === 'pending') {
      return (
        <span className="badge badge-warning" style={{ fontSize: '11px' }}>
          <span className="w-1.5 h-1.5 rounded-full bg-amber-500"></span>
          Menunggu Approval
        </span>
      );
    } else if (status === 'completed') {
      return (
        <span className="badge badge-sky" style={{ fontSize: '11px' }}>
          <span className="w-1.5 h-1.5 rounded-full bg-blue-500"></span>
          Selesai
        </span>
      );
    }
    return (
      <span className="badge badge-danger" style={{ fontSize: '11px' }}>
        Ditutup
      </span>
    );
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {/* Page Header */}
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', flexWrap: 'wrap', gap: '12px' }}>
        <div>
          <h2 style={{ fontSize: '20px', fontWeight: 900, color: 'var(--color-text-primary)', letterSpacing: '-0.3px' }}>
            Manajemen & Moderasi Proyek
          </h2>
          <p style={{ fontSize: '12.5px', color: 'var(--color-text-secondary)', marginTop: '2px' }}>
            Kelola lowongan proyek mahasiswa, validasi pamflet/poster, dan intervensi anggota.
          </p>
        </div>

        {/* Filter Pills */}
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px', flexWrap: 'wrap' }}>
          <button
            onClick={() => setStatusFilter('all')}
            className={`btn btn-sm ${statusFilter === 'all' ? 'btn-primary' : 'btn-outline'}`}
          >
            Semua
          </button>
          <button
            onClick={() => setStatusFilter('pending')}
            className="btn btn-sm"
            style={{
              backgroundColor: statusFilter === 'pending' ? '#D97706' : '#FEF3C7',
              color: statusFilter === 'pending' ? '#FFFFFF' : '#92400E',
              borderColor: '#FDE68A',
            }}
          >
            Menunggu Persetujuan
          </button>
          <button
            onClick={() => setStatusFilter('open')}
            className="btn btn-sm"
            style={{
              backgroundColor: statusFilter === 'open' ? 'var(--color-success)' : 'var(--color-secondary-pale)',
              color: statusFilter === 'open' ? '#FFFFFF' : 'var(--color-success-dark)',
              borderColor: 'var(--color-secondary-light)',
            }}
          >
            Aktif
          </button>
          <button
            onClick={() => setStatusFilter('completed')}
            className="btn btn-sm"
            style={{
              backgroundColor: statusFilter === 'completed' ? 'var(--color-info)' : 'var(--color-info-light)',
              color: statusFilter === 'completed' ? '#FFFFFF' : '#0369A1',
              borderColor: '#BAE6FD',
            }}
          >
            Selesai
          </button>
        </div>
      </div>

      {/* Projects Table Container */}
      <div className="admin-table-container">
        <table className="admin-table">
          <thead>
            <tr>
              <th style={{ width: '64px' }}>Pamflet</th>
              <th>Judul Proyek & Kategori</th>
              <th>Ketua Tim & Prodi</th>
              <th>Kuota Anggota</th>
              <th>Status</th>
              <th style={{ textAlign: 'right' }}>Aksi Tindak Lanjut</th>
            </tr>
          </thead>
          <tbody>
            {filteredProjects.length === 0 ? (
              <tr>
                <td colSpan={6} style={{ textAlign: 'center', padding: '48px', color: 'var(--color-text-muted)' }}>
                  <FolderSearch size={40} style={{ margin: '0 auto 8px', opacity: 0.4 }} />
                  <p style={{ fontSize: '13.5px', fontWeight: 600 }}>Tidak ada data proyek yang cocok.</p>
                </td>
              </tr>
            ) : (
              filteredProjects.map((p) => {
                const missingMembers = p.memberSlots - p.filledSlots;
                return (
                  <tr key={p.id}>
                    {/* Pamflet Thumbnail */}
                    <td>
                      {p.posterUrl ? (
                        <div
                          onClick={() => openProjectDetailModal(p.id)}
                          style={{
                            width: '48px',
                            height: '48px',
                            borderRadius: '10px',
                            overflow: 'hidden',
                            border: '1px solid var(--color-border)',
                            position: 'relative',
                            cursor: 'pointer',
                          }}
                          title="Klik untuk lihat detail lengkap proyek & pamflet"
                        >
                          <img
                            src={p.posterUrl}
                            alt={p.title}
                            style={{ width: '100%', height: '100%', objectFit: 'cover' }}
                          />
                          <div
                            style={{
                              position: 'absolute',
                              inset: 0,
                              backgroundColor: 'rgba(0,0,0,0.3)',
                              display: 'flex',
                              alignItems: 'center',
                              justifyContent: 'center',
                              opacity: 0,
                              transition: 'opacity 0.2s ease',
                            }}
                            onMouseEnter={(e) => ((e.currentTarget as HTMLElement).style.opacity = '1')}
                            onMouseLeave={(e) => ((e.currentTarget as HTMLElement).style.opacity = '0')}
                          >
                            <Eye size={16} color="#FFFFFF" />
                          </div>
                        </div>
                      ) : (
                        <div
                          onClick={() => openProjectDetailModal(p.id)}
                          style={{
                            width: '48px',
                            height: '48px',
                            borderRadius: '10px',
                            backgroundColor: '#F1F5F9',
                            border: '1px solid var(--color-border)',
                            display: 'flex',
                            flexDirection: 'column',
                            alignItems: 'center',
                            justifyContent: 'center',
                            cursor: 'pointer',
                            color: 'var(--color-text-muted)',
                          }}
                          title="Klik untuk lihat detail lengkap proyek"
                        >
                          <ImageOff size={16} />
                          <span style={{ fontSize: '9px', fontWeight: 700, textTransform: 'uppercase' }}>Teks</span>
                        </div>
                      )}
                    </td>

                    {/* Judul Proyek & Kategori */}
                    <td>
                      <div
                        onClick={() => openProjectDetailModal(p.id)}
                        style={{ cursor: 'pointer', maxWidth: '380px' }}
                        title="Buka Detail Proyek untuk Review / ACC"
                      >
                        <div style={{ display: 'flex', alignItems: 'center', gap: '4px' }}>
                          <p style={{ fontSize: '13.5px', fontWeight: 700, color: 'var(--color-text-primary)' }}>
                            {p.title}
                          </p>
                          <ArrowUpRight size={14} color="var(--color-text-muted)" style={{ flexShrink: 0 }} />
                        </div>
                        <p style={{ fontSize: '11.5px', color: 'var(--color-text-secondary)', marginTop: '2px' }}>
                          {p.category} • Deadline: {p.deadline}
                        </p>
                      </div>
                    </td>

                    {/* Ketua Tim & Prodi */}
                    <td>
                      <p style={{ fontSize: '12.5px', fontWeight: 700, color: 'var(--color-text-primary)' }}>
                        {p.ownerName}
                      </p>
                      <p style={{ fontSize: '11px', color: 'var(--color-text-muted)' }}>{p.prodi}</p>
                    </td>

                    {/* Kuota Anggota */}
                    <td>
                      <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                        <div style={{ width: '80px', height: '8px', backgroundColor: '#F1F5F9', borderRadius: '4px', overflow: 'hidden' }}>
                          <div
                            style={{
                              width: `${(p.filledSlots / p.memberSlots) * 100}%`,
                              height: '100%',
                              backgroundColor: 'var(--color-primary)',
                              borderRadius: '4px',
                            }}
                          />
                        </div>
                        <span style={{ fontSize: '12px', fontWeight: 700 }}>
                          {p.filledSlots}/{p.memberSlots}
                        </span>
                      </div>
                      <p style={{ fontSize: '10.5px', color: 'var(--color-text-muted)', marginTop: '2px' }}>
                        {missingMembers === 0 ? 'Lengkap' : `Kurang ${missingMembers} org`}
                      </p>
                    </td>

                    {/* Status */}
                    <td>{getStatusBadge(p.status)}</td>

                    {/* Aksi */}
                    <td style={{ textAlign: 'right' }}>
                      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'flex-end', gap: '6px' }}>
                        <button
                          onClick={() => openProjectDetailModal(p.id)}
                          title="Buka Detail & Moderasi Proyek"
                          className="btn btn-sm btn-outline"
                          style={{ padding: '6px 12px', fontSize: '11.5px' }}
                        >
                          <Eye size={13} />
                          <span>Detail</span>
                        </button>

                        {p.status === 'pending' ? (
                          <>
                            <button
                              onClick={() => updateProjectStatus(p.id, 'approved')}
                              title="Langsung Setujui (ACC)"
                              className="btn btn-icon"
                              style={{ width: '32px', height: '32px', backgroundColor: 'var(--color-secondary-pale)', color: 'var(--color-success)', borderColor: 'var(--color-secondary-light)' }}
                            >
                              <Check size={16} />
                            </button>
                            <button
                              onClick={() => updateProjectStatus(p.id, 'rejected')}
                              title="Tolak Proyek"
                              className="btn btn-icon"
                              style={{ width: '32px', height: '32px', backgroundColor: 'var(--color-error-light)', color: 'var(--color-error)', borderColor: '#FECACA' }}
                            >
                              <X size={16} />
                            </button>
                          </>
                        ) : (
                          <button
                            onClick={() => openInterventionModal(p.id)}
                            title="Intervensi Pasangkan Anggota"
                            className="btn btn-icon"
                            style={{ width: '32px', height: '32px' }}
                          >
                            <UserPlus size={15} />
                          </button>
                        )}

                        <button
                          onClick={() => openDeleteProjectModal(p.id)}
                          title="Take Down / Hapus Proyek (Pelanggaran/Judol/Ilegal)"
                          className="btn btn-icon"
                          style={{ width: '32px', height: '32px', color: 'var(--color-error)' }}
                        >
                          <Trash2 size={15} />
                        </button>
                      </div>
                    </td>
                  </tr>
                );
              })
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
};
