import React from 'react';
import { useApp } from '../context/AppContext';
import { ProjectCard } from '../components/ProjectCard';
import {
  Trophy,
  PlusCircle,
  FolderKanban,
  Mail,
  UserPlus,
  Sparkles,
  ChevronRight,
  Clock,
} from 'lucide-react';

export const HomeView: React.FC = () => {
  const {
    projects,
    competitions,
    setActiveTab,
    setIsProjectFormOpen,
    setEditingProject,
    setSelectedCompetitionId,
    urgentCompCount,
    incomingJoinRequestCount,
    pendingInvitationCount,
  } = useApp();

  // Find urgent competitions (< 7 days)
  const urgentCompetitions = competitions.filter((c) => {
    const diff = Math.ceil((new Date(c.registrationDeadline).getTime() - Date.now()) / (1000 * 60 * 60 * 24));
    return diff > 0 && diff <= 7;
  });

  const recommendedProjects = projects.slice(0, 4);

  return (
    <div style={{ padding: '24px 0 60px' }}>
      {/* 1. Header Greeting (Identik Gambar 2 Mobile) */}
      <div style={{ marginBottom: '20px' }}>
        <h1
          style={{
            fontSize: '26px',
            fontWeight: 800,
            color: 'var(--color-text-primary)',
            letterSpacing: '-0.5px',
            lineHeight: 1.25,
          }}
        >
          Selamat Datang,<br />
          Temukan <span style={{ color: 'var(--color-primary)' }}>Tim Terbaikmu</span>
        </h1>
      </div>

      {/* 2. Pusat Informasi Lomba Banner (Bentuk & Gradasi Memanjang Identik Gambar 2 Mobile) */}
      <div
        className="tm-card tm-card-blue-stroke"
        style={{
          padding: '20px 24px',
          background: 'linear-gradient(135deg, #EFF6FF 0%, #DBEAFE 50%, #EFF6FF 100%)',
          borderRadius: '24px',
          border: '1.5px solid #BFDBFE',
          boxShadow: '0 4px 20px -2px rgba(37, 99, 235, 0.08)',
          marginBottom: '22px',
        }}
      >
        {/* Top Row: Trophy Icon + Title + Subtitle + Badge */}
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '16px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <div
              style={{
                width: '42px',
                height: '42px',
                borderRadius: '50%',
                backgroundColor: 'var(--color-primary)',
                color: '#FFFFFF',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                boxShadow: '0 4px 12px rgba(37, 99, 235, 0.25)',
                flexShrink: 0,
              }}
            >
              <Trophy size={20} />
            </div>
            <div>
              <h3 style={{ fontSize: '16.5px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                Pusat Informasi Lomba
              </h3>
              <p style={{ fontSize: '12px', color: 'var(--color-text-secondary)', marginTop: '1px' }}>
                Katalog lomba terpusat & pengingat deadline
              </p>
            </div>
          </div>

          <span
            style={{
              padding: '4px 12px',
              backgroundColor: '#2563EB',
              color: '#FFFFFF',
              borderRadius: '9999px',
              fontSize: '12px',
              fontWeight: 700,
            }}
          >
            {urgentCompCount} Mendesak
          </span>
        </div>

        {/* Middle Row: Urgent Competition Inner Card */}
        {urgentCompetitions.length > 0 && (
          <div
            onClick={() => setSelectedCompetitionId(urgentCompetitions[0].id)}
            style={{
              backgroundColor: '#FFFFFF',
              borderRadius: '16px',
              padding: '12px 16px',
              border: '1px solid #BFDBFE',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              cursor: 'pointer',
              marginBottom: '16px',
              boxShadow: '0 2px 8px rgba(15, 23, 42, 0.04)',
              transition: 'transform 0.15s ease',
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px', minWidth: 0 }}>
              <div
                style={{
                  width: '36px',
                  height: '36px',
                  borderRadius: '10px',
                  backgroundColor: '#FEE2E2',
                  color: '#DC2626',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  flexShrink: 0,
                }}
              >
                <Clock size={18} />
              </div>
              <div style={{ minWidth: 0 }}>
                <div
                  style={{
                    fontSize: '13.5px',
                    fontWeight: 700,
                    color: 'var(--color-text-primary)',
                    whiteSpace: 'nowrap',
                    overflow: 'hidden',
                    textOverflow: 'ellipsis',
                  }}
                >
                  {urgentCompetitions[0].title}
                </div>
                <div style={{ fontSize: '11.5px', color: 'var(--color-text-secondary)', marginTop: '2px' }}>
                  Sisa 2 hari lagi • {urgentCompetitions[0].category}
                </div>
              </div>
            </div>
            <ChevronRight size={18} color="var(--color-text-muted)" style={{ flexShrink: 0, marginLeft: '8px' }} />
          </div>
        )}

        {/* Bottom Row: Pill Lomba Tersedia & Link Buka Katalog */}
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <div
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              gap: '6px',
              padding: '4px 12px',
              backgroundColor: '#FFFFFF',
              borderRadius: '9999px',
              border: '1px solid #BFDBFE',
              fontSize: '12px',
              fontWeight: 700,
              color: 'var(--color-primary)',
            }}
          >
            <Sparkles size={13} />
            <span>{competitions.length} Lomba Tersedia</span>
          </div>

          <div
            onClick={() => setActiveTab('competitions')}
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '4px',
              fontSize: '13px',
              fontWeight: 700,
              color: 'var(--color-primary)',
              cursor: 'pointer',
            }}
          >
            <span>Buka Katalog</span>
            <ChevronRight size={16} />
          </div>
        </div>
      </div>

      {/* 3. Quick Action Stadium Pills (Sinkron 1:1 Gambar Mobile: Seragam Putih-Biru Elegan) */}
      <div style={{ marginBottom: '32px' }}>
        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            gap: '12px',
            flexWrap: 'wrap',
            paddingBottom: '6px',
          }}
        >
          {/* 1. Buat Proyek */}
          <div
            onClick={() => {
              setEditingProject(null);
              setIsProjectFormOpen(true);
            }}
            style={{
              padding: '8px 18px',
              backgroundColor: '#FFFFFF',
              border: '1.5px solid #BFDBFE',
              borderRadius: '9999px',
              display: 'inline-flex',
              alignItems: 'center',
              gap: '8px',
              cursor: 'pointer',
              boxShadow: '0 2px 8px rgba(37, 99, 235, 0.05)',
              transition: 'all 0.18s ease',
              flexShrink: 0,
            }}
          >
            <div
              style={{
                color: 'var(--color-primary)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <PlusCircle size={18} />
            </div>
            <span style={{ fontSize: '13px', fontWeight: 700, color: '#1E3A8A' }}>
              Buat Proyek
            </span>
          </div>

          {/* 2. Proyek Saya */}
          <div
            onClick={() => setActiveTab('my-projects')}
            style={{
              padding: '8px 18px',
              backgroundColor: '#FFFFFF',
              border: '1.5px solid #BFDBFE',
              borderRadius: '9999px',
              display: 'inline-flex',
              alignItems: 'center',
              gap: '8px',
              cursor: 'pointer',
              boxShadow: '0 2px 8px rgba(37, 99, 235, 0.05)',
              transition: 'all 0.18s ease',
              flexShrink: 0,
            }}
          >
            <div
              style={{
                color: 'var(--color-primary)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <FolderKanban size={18} />
            </div>
            <span style={{ fontSize: '13px', fontWeight: 700, color: '#1E3A8A' }}>
              Proyek Saya
            </span>
          </div>

          {/* 3. Undangan Bergabung */}
          <div
            onClick={() => setActiveTab('invitations')}
            style={{
              padding: '8px 18px',
              backgroundColor: '#FFFFFF',
              border: '1.5px solid #BFDBFE',
              borderRadius: '9999px',
              display: 'inline-flex',
              alignItems: 'center',
              gap: '8px',
              cursor: 'pointer',
              boxShadow: '0 2px 8px rgba(37, 99, 235, 0.05)',
              transition: 'all 0.18s ease',
              flexShrink: 0,
            }}
          >
            <div
              style={{
                color: 'var(--color-primary)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <Mail size={18} />
            </div>
            <span style={{ fontSize: '13px', fontWeight: 700, color: '#1E3A8A' }}>
              Undangan Bergabung
            </span>
            {pendingInvitationCount > 0 && (
              <span
                style={{
                  backgroundColor: '#DC2626',
                  color: '#FFFFFF',
                  borderRadius: '50%',
                  width: '20px',
                  height: '20px',
                  display: 'inline-flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  fontSize: '11px',
                  fontWeight: 800,
                  marginLeft: '4px',
                }}
              >
                {pendingInvitationCount}
              </span>
            )}
          </div>

          {/* 4. Permintaan Bergabung */}
          <div
            onClick={() => setActiveTab('join-requests')}
            style={{
              padding: '8px 18px',
              backgroundColor: '#FFFFFF',
              border: '1.5px solid #BFDBFE',
              borderRadius: '9999px',
              display: 'inline-flex',
              alignItems: 'center',
              gap: '8px',
              cursor: 'pointer',
              boxShadow: '0 2px 8px rgba(37, 99, 235, 0.05)',
              transition: 'all 0.18s ease',
              flexShrink: 0,
            }}
          >
            <div
              style={{
                color: 'var(--color-primary)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <UserPlus size={18} />
            </div>
            <span style={{ fontSize: '13px', fontWeight: 700, color: '#1E3A8A' }}>
              Permintaan Bergabung
            </span>
            {incomingJoinRequestCount > 0 && (
              <span
                style={{
                  backgroundColor: '#DC2626',
                  color: '#FFFFFF',
                  borderRadius: '50%',
                  width: '20px',
                  height: '20px',
                  display: 'inline-flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  fontSize: '11px',
                  fontWeight: 800,
                  marginLeft: '4px',
                }}
              >
                {incomingJoinRequestCount}
              </span>
            )}
          </div>
        </div>
      </div>

      {/* 4. Rekomendasi Proyek Section (Sinkron 1:1 Gambar Mobile) */}
      <div>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '16px' }}>
          <div>
            <h2 style={{ fontSize: '20px', fontWeight: 800, color: 'var(--color-text-primary)' }}>Rekomendasi Proyek</h2>
            <p style={{ fontSize: '13px', color: 'var(--color-text-secondary)', marginTop: '2px' }}>
              Disesuaikan dengan keahlian & profilmu
            </p>
          </div>

          <span
            onClick={() => setActiveTab('discovery')}
            style={{
              fontSize: '13.5px',
              fontWeight: 700,
              color: 'var(--color-primary)',
              cursor: 'pointer',
            }}
          >
            Lihat Semua
          </span>
        </div>

        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(320px, 1fr))', gap: '18px' }}>
          {recommendedProjects.map((p) => (
            <ProjectCard key={p.id} project={p} />
          ))}
        </div>
      </div>
    </div>
  );
};
