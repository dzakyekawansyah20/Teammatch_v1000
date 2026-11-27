import React from 'react';
import { useAdmin } from '../context/AdminContext';
import { Printer, Download } from 'lucide-react';

export const ReportsView: React.FC = () => {
  const { projects, exportCsvReport } = useAdmin();

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {/* Header */}
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', flexWrap: 'wrap', gap: '12px' }}>
        <div>
          <h2 style={{ fontSize: '20px', fontWeight: 900, color: 'var(--color-text-primary)', letterSpacing: '-0.3px' }}>
            Laporan Rekapitulasi & IKU Kampus
          </h2>
          <p style={{ fontSize: '12.5px', color: 'var(--color-text-secondary)', marginTop: '2px' }}>
            Ekspor rekapitulasi data partisipasi proyek untuk kebutuhan akreditasi dan IKU Perguruan Tinggi.
          </p>
        </div>

        <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
          <button
            onClick={() => window.print()}
            className="btn btn-outline btn-sm"
            style={{ height: '38px', backgroundColor: '#FFFFFF' }}
          >
            <Printer size={15} />
            <span>Cetak / PDF</span>
          </button>
          <button
            onClick={exportCsvReport}
            className="btn btn-success btn-sm"
            style={{ height: '38px' }}
          >
            <Download size={15} />
            <span>Unduh CSV / Excel</span>
          </button>
        </div>
      </div>

      {/* Institutional Report Document Container */}
      <div
        className="tm-card card-print"
        style={{
          padding: '32px',
          backgroundColor: '#FFFFFF',
          borderRadius: '20px',
        }}
      >
        {/* Letterhead Header */}
        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            paddingBottom: '20px',
            marginBottom: '20px',
            borderBottom: '2px solid var(--color-border)',
            flexWrap: 'wrap',
            gap: '16px',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '14px' }}>
            <img
              src="assets/img/logo.png"
              alt="TeamMatch Logo"
              style={{
                width: '48px',
                height: '48px',
                objectFit: 'contain',
                borderRadius: '10px',
                border: '1px solid #E2E8F0',
              }}
              onError={(e) => {
                (e.target as HTMLImageElement).src =
                  "data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='%232563EB'><path d='M12 2L15.09 8.26L22 9.27L17 14.14L18.18 21.02L12 17.77L5.82 21.02L7 14.14L2 9.27L8.91 8.26L12 2Z'/></svg>";
              }}
            />
            <div>
              <h3 style={{ fontSize: '15px', fontWeight: 900, color: 'var(--color-text-primary)', letterSpacing: '-0.2px' }}>
                REKAPITULASI PELAKSANAAN PROYEK BERBASIS PEMBELAJARAN
              </h3>
              <p style={{ fontSize: '12px', color: 'var(--color-text-secondary)', marginTop: '2px' }}>
                Semester Ganjil Tahun Akademik 2026/2027 — Platform TeamMatch
              </p>
            </div>
          </div>

          <div style={{ textAlign: 'right', fontSize: '11.5px', color: 'var(--color-text-muted)' }}>
            <p>Tanggal Cetak: <strong style={{ color: 'var(--color-text-primary)' }}>15 November 2026</strong></p>
            <p>Pengelola: Unit Koordinator</p>
          </div>
        </div>

        {/* Report Table */}
        <div style={{ overflowX: 'auto', marginBottom: '32px' }}>
          <table className="admin-table">
            <thead>
              <tr style={{ backgroundColor: '#F8FAFC' }}>
                <th style={{ width: '40px' }}>No</th>
                <th>Judul Proyek</th>
                <th>Kategori</th>
                <th>Ketua Tim (Prodi)</th>
                <th style={{ textAlign: 'center' }}>Keterisian Kuota</th>
                <th>Status</th>
              </tr>
            </thead>
            <tbody>
              {projects.map((p, idx) => (
                <tr key={p.id}>
                  <td style={{ fontSize: '12px', color: 'var(--color-text-muted)' }}>{idx + 1}</td>
                  <td style={{ fontWeight: 700, color: 'var(--color-text-primary)', fontSize: '13px' }}>{p.title}</td>
                  <td style={{ fontSize: '12px' }}>{p.category}</td>
                  <td style={{ fontSize: '12px' }}>{p.ownerName} ({p.prodi})</td>
                  <td style={{ textAlign: 'center', fontWeight: 800 }}>{p.filledSlots}/{p.memberSlots}</td>
                  <td>
                    <span style={{ fontSize: '11px', fontWeight: 700, textTransform: 'uppercase', color: p.status === 'approved' || p.status === 'open' ? 'var(--color-success)' : p.status === 'pending' ? 'var(--color-warning)' : 'var(--color-text-secondary)' }}>
                      {p.status}
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        {/* Official Signature */}
        <div style={{ display: 'flex', justifyContent: 'flex-end', paddingTop: '20px', borderTop: '1px solid var(--color-border)' }}>
          <div style={{ textAlign: 'center', width: '240px', display: 'flex', flexDirection: 'column', gap: '50px' }}>
            <p style={{ fontSize: '12.5px', color: 'var(--color-text-secondary)' }}>
              Mengetahui,<br />
              <strong style={{ color: 'var(--color-text-primary)' }}>Koordinator Kampus</strong>
            </p>
            <div>
              <p style={{ fontSize: '13.5px', fontWeight: 800, textDecoration: 'underline', color: 'var(--color-text-primary)' }}>
                Dr. Ir. Hendra, M.T.
              </p>
              <p style={{ fontSize: '11px', color: 'var(--color-text-muted)' }}>
                NIP. 19780512 200501 1 002
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
