import React from 'react';
import { useAdmin } from '../context/AdminContext';
import type { AdminTab } from '../types';
import {
  LayoutDashboard,
  FolderKanban,
  Users,
  Trophy,
  Sliders,
  FileText,
  RotateCcw,
  X,
  ExternalLink,
  LogOut,
  ShieldCheck,
} from 'lucide-react';

interface SidebarProps {
  isOpen: boolean;
  onClose: () => void;
}

export const AdminSidebar: React.FC<SidebarProps> = ({ isOpen, onClose }) => {
  const { activeTab, setActiveTab, resetData, logout, projects, students } = useAdmin();

  const pendingCount = projects.filter((p) => p.status === 'pending').length;
  const unassignedCount = students.filter((s) => s.statusTeam === 'Belum Ada Tim').length;
  const pendingPortfoliosCount = students
    .flatMap((s) => s.portfolioItems || [])
    .filter((item) => item.verificationStatus === 'pending').length;

  const handleNav = (tab: AdminTab) => {
    setActiveTab(tab);
    onClose();
  };

  return (
    <>
      {isOpen && (
        <div
          onClick={onClose}
          style={{
            position: 'fixed',
            inset: 0,
            backgroundColor: 'rgba(15, 23, 42, 0.4)',
            backdropFilter: 'blur(3px)',
            zIndex: 35,
          }}
        />
      )}

      <aside className={`app-sidebar ${isOpen ? 'open' : ''}`}>
        {/* Brand Header */}
        <div
          style={{
            height: '64px',
            padding: '0 20px',
            borderBottom: '1px solid var(--color-border)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <img
              src="/logo.png"
              alt="TeamMatch Logo"
              style={{
                width: '36px',
                height: '36px',
                objectFit: 'contain',
                borderRadius: '10px',
                border: '1.5px solid #BFDBFE',
                background: '#FFFFFF',
                padding: '2px',
                boxShadow: '0 4px 12px rgba(37, 99, 235, 0.15)',
              }}
            />
            <div>
              <h1 style={{ fontSize: '15px', fontWeight: 800, color: 'var(--color-text-primary)', lineHeight: 1 }}>
                TeamMatch
              </h1>
              <span
                style={{
                  fontSize: '9.5px',
                  fontWeight: 700,
                  textTransform: 'uppercase',
                  letterSpacing: '0.06em',
                  color: 'var(--color-primary)',
                  backgroundColor: 'var(--color-primary-pale)',
                  padding: '2px 6px',
                  borderRadius: '4px',
                  display: 'inline-block',
                  marginTop: '3px',
                }}
              >
                Portal Admin
              </span>
            </div>
          </div>

          <button
            onClick={onClose}
            className="btn-icon"
            style={{ display: 'none', width: '32px', height: '32px' }}
            id="mobile-sidebar-close"
          >
            <X size={18} />
          </button>
        </div>

        {/* Navigation List */}
        <nav style={{ padding: '16px 12px', flex: 1, overflowY: 'auto', display: 'flex', flexDirection: 'column', gap: '4px' }}>
          <div style={{ padding: '4px 12px', fontSize: '10px', fontWeight: 700, textTransform: 'uppercase', letterSpacing: '0.08em', color: 'var(--color-text-muted)' }}>
            Utama
          </div>

          <button
            onClick={() => handleNav('dashboard')}
            className={`btn-nav ${activeTab === 'dashboard' ? 'active' : ''}`}
            style={{
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              padding: '10px 14px',
              borderRadius: '12px',
              border: activeTab === 'dashboard' ? '1px solid var(--color-primary-light)' : '1px solid transparent',
              backgroundColor: activeTab === 'dashboard' ? 'var(--color-primary-pale)' : 'transparent',
              color: activeTab === 'dashboard' ? 'var(--color-primary)' : 'var(--color-text-secondary)',
              fontWeight: activeTab === 'dashboard' ? 700 : 500,
              fontSize: '13px',
              cursor: 'pointer',
              textAlign: 'left',
              transition: 'all 0.15s ease',
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
              <LayoutDashboard size={18} />
              <span>Dashboard Ringkasan</span>
            </div>
          </button>

          {/* Dedicated Verifikasi Portofolio Menu */}
          <button
            onClick={() => handleNav('portfolio-verification')}
            className={`btn-nav ${activeTab === 'portfolio-verification' ? 'active' : ''}`}
            style={{
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              padding: '10px 14px',
              borderRadius: '12px',
              border: activeTab === 'portfolio-verification' ? '1px solid var(--color-primary-light)' : '1px solid transparent',
              backgroundColor: activeTab === 'portfolio-verification' ? 'var(--color-primary-pale)' : 'transparent',
              color: activeTab === 'portfolio-verification' ? 'var(--color-primary)' : 'var(--color-text-secondary)',
              fontWeight: activeTab === 'portfolio-verification' ? 700 : 500,
              fontSize: '13px',
              cursor: 'pointer',
              textAlign: 'left',
              transition: 'all 0.15s ease',
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
              <ShieldCheck size={18} />
              <span>Verifikasi Portofolio</span>
            </div>
            {pendingPortfoliosCount > 0 && (
              <span
                style={{
                  fontSize: '10.5px',
                  fontWeight: 800,
                  padding: '2px 7px',
                  borderRadius: '999px',
                  backgroundColor: '#FEF3C7',
                  color: '#D97706',
                  border: '1px solid #FDE68A',
                }}
              >
                {pendingPortfoliosCount} Menunggu
              </span>
            )}
          </button>

          <button
            onClick={() => handleNav('projects')}
            className={`btn-nav ${activeTab === 'projects' ? 'active' : ''}`}
            style={{
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              padding: '10px 14px',
              borderRadius: '12px',
              border: activeTab === 'projects' ? '1px solid var(--color-primary-light)' : '1px solid transparent',
              backgroundColor: activeTab === 'projects' ? 'var(--color-primary-pale)' : 'transparent',
              color: activeTab === 'projects' ? 'var(--color-primary)' : 'var(--color-text-secondary)',
              fontWeight: activeTab === 'projects' ? 700 : 500,
              fontSize: '13px',
              cursor: 'pointer',
              textAlign: 'left',
              transition: 'all 0.15s ease',
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
              <FolderKanban size={18} />
              <span>Proyek PJBL & Moderasi</span>
            </div>
            {pendingCount > 0 && (
              <span className="badge badge-warning" style={{ fontSize: '10.5px', padding: '2px 7px' }}>
                {pendingCount}
              </span>
            )}
          </button>

          <button
            onClick={() => handleNav('students')}
            className={`btn-nav ${activeTab === 'students' ? 'active' : ''}`}
            style={{
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              padding: '10px 14px',
              borderRadius: '12px',
              border: activeTab === 'students' ? '1px solid var(--color-primary-light)' : '1px solid transparent',
              backgroundColor: activeTab === 'students' ? 'var(--color-primary-pale)' : 'transparent',
              color: activeTab === 'students' ? 'var(--color-primary)' : 'var(--color-text-secondary)',
              fontWeight: activeTab === 'students' ? 700 : 500,
              fontSize: '13px',
              cursor: 'pointer',
              textAlign: 'left',
              transition: 'all 0.15s ease',
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
              <Users size={18} />
              <span>Data Mahasiswa</span>
            </div>
            {unassignedCount > 0 && (
              <span className="badge badge-sky" style={{ fontSize: '10.5px', padding: '2px 7px' }}>
                {unassignedCount}
              </span>
            )}
          </button>

          <div style={{ padding: '16px 12px 4px', fontSize: '10px', fontWeight: 700, textTransform: 'uppercase', letterSpacing: '0.08em', color: 'var(--color-text-muted)' }}>
            Kemahasiswaan
          </div>

          <button
            onClick={() => handleNav('competitions')}
            className={`btn-nav ${activeTab === 'competitions' ? 'active' : ''}`}
            style={{
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              padding: '10px 14px',
              borderRadius: '12px',
              border: activeTab === 'competitions' ? '1px solid var(--color-primary-light)' : '1px solid transparent',
              backgroundColor: activeTab === 'competitions' ? 'var(--color-primary-pale)' : 'transparent',
              color: activeTab === 'competitions' ? 'var(--color-primary)' : 'var(--color-text-secondary)',
              fontWeight: activeTab === 'competitions' ? 700 : 500,
              fontSize: '13px',
              cursor: 'pointer',
              textAlign: 'left',
              transition: 'all 0.15s ease',
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
              <Trophy size={18} />
              <span>Katalog Lomba</span>
            </div>
          </button>

          <button
            onClick={() => handleNav('saw')}
            className={`btn-nav ${activeTab === 'saw' ? 'active' : ''}`}
            style={{
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              padding: '10px 14px',
              borderRadius: '12px',
              border: activeTab === 'saw' ? '1px solid var(--color-primary-light)' : '1px solid transparent',
              backgroundColor: activeTab === 'saw' ? 'var(--color-primary-pale)' : 'transparent',
              color: activeTab === 'saw' ? 'var(--color-primary)' : 'var(--color-text-secondary)',
              fontWeight: activeTab === 'saw' ? 700 : 500,
              fontSize: '13px',
              cursor: 'pointer',
              textAlign: 'left',
              transition: 'all 0.15s ease',
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
              <Sliders size={18} />
              <span>Konfigurasi SPK SAW</span>
            </div>
          </button>

          <button
            onClick={() => handleNav('reports')}
            className={`btn-nav ${activeTab === 'reports' ? 'active' : ''}`}
            style={{
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              padding: '10px 14px',
              borderRadius: '12px',
              border: activeTab === 'reports' ? '1px solid var(--color-primary-light)' : '1px solid transparent',
              backgroundColor: activeTab === 'reports' ? 'var(--color-primary-pale)' : 'transparent',
              color: activeTab === 'reports' ? 'var(--color-primary)' : 'var(--color-text-secondary)',
              fontWeight: activeTab === 'reports' ? 700 : 500,
              fontSize: '13px',
              cursor: 'pointer',
              textAlign: 'left',
              transition: 'all 0.15s ease',
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
              <FileText size={18} />
              <span>Laporan & Ekspor IKU</span>
            </div>
          </button>
        </nav>

        {/* User Profile & Reset Data Footer */}
        <div
          style={{
            padding: '14px',
            borderTop: '1px solid var(--color-border)',
            backgroundColor: '#F8FAFC',
          }}
        >
          <div
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '10px',
              padding: '8px 10px',
              borderRadius: '12px',
              backgroundColor: '#FFFFFF',
              border: '1px solid var(--color-border)',
              marginBottom: '10px',
            }}
          >
            <div
              style={{
                width: '32px',
                height: '32px',
                borderRadius: '50%',
                backgroundColor: 'var(--color-primary)',
                color: '#FFFFFF',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                fontWeight: 700,
                fontSize: '11px',
                flexShrink: 0,
              }}
            >
              DH
            </div>
            <div style={{ minWidth: 0, flex: 1 }}>
              <div style={{ fontSize: '12px', fontWeight: 700, color: 'var(--color-text-primary)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                Dr. Hendra, M.T.
              </div>
              <div style={{ fontSize: '10px', color: 'var(--color-text-secondary)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                Koordinator PJBL Kampus
              </div>
            </div>

            <button
              onClick={logout}
              style={{
                background: 'none',
                border: 'none',
                cursor: 'pointer',
                color: 'var(--color-text-muted)',
                padding: '4px',
                borderRadius: '6px',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
              title="Keluar dari sesi Admin"
              onMouseEnter={(e) => ((e.currentTarget.style.color = '#DC2626'))}
              onMouseLeave={(e) => ((e.currentTarget.style.color = 'var(--color-text-muted)'))}
            >
              <LogOut size={15} />
            </button>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', fontSize: '11px', color: 'var(--color-text-muted)', padding: '0 4px' }}>
            <button
              onClick={resetData}
              style={{
                background: 'none',
                border: 'none',
                cursor: 'pointer',
                color: 'var(--color-text-muted)',
                display: 'flex',
                alignItems: 'center',
                gap: '4px',
                fontSize: '11px',
                transition: 'color 0.15s ease',
              }}
              onMouseEnter={(e) => ((e.target as HTMLElement).style.color = 'var(--color-error)')}
              onMouseLeave={(e) => ((e.target as HTMLElement).style.color = 'var(--color-text-muted)')}
            >
              <RotateCcw size={12} />
              <span>Reset Data</span>
            </button>

            <button
              onClick={logout}
              style={{
                background: 'none',
                border: 'none',
                cursor: 'pointer',
                color: '#DC2626',
                display: 'flex',
                alignItems: 'center',
                gap: '4px',
                fontSize: '11px',
                fontWeight: 600,
                transition: 'opacity 0.15s ease',
              }}
              title="Keluar dari sesi Admin"
            >
              <LogOut size={12} />
              <span>Keluar</span>
            </button>

            <span>v1.0.4 Web</span>
          </div>
        </div>
      </aside>
    </>
  );
};
