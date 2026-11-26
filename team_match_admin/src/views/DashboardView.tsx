import React, { useMemo } from 'react';
import { useAdmin } from '../context/AdminContext';
import {
  FolderKanban,
  Users,
  PieChart,
  UserX,
  AlertTriangle,
  Clock,
  Sparkles,
  ChevronRight,
  RefreshCw,
  Trophy,
  Download,
  ArrowUpRight,
  Activity,
  CheckCircle2,
  FolderGit2,
  GraduationCap,
  Layers,
  FileSearch,
  UserPlus,
  Image as ImageIcon,
  Calendar,
  ExternalLink,
  Award,
} from 'lucide-react';

export const DashboardView: React.FC = () => {
  const {
    projects,
    students,
    competitions,
    activityLogs,
    setActiveTab,
    openProjectDetailModal,
    openInterventionModal,
    openStudentDetailModal,
    openCompetitionDetailModal,
    simulateSiakadSync,
    exportCsvReport,
  } = useAdmin();

  // Metrics
  const totalProjects = projects.length;
  const activeProjects = projects.filter((p) => p.status === 'approved' || p.status === 'open').length;
  const pendingProjects = projects.filter((p) => p.status === 'pending');
  const studentsWithTeam = students.filter((s) => s.statusTeam !== 'Belum Ada Tim').length;
  const unassignedStudents = students.filter((s) => s.statusTeam === 'Belum Ada Tim');
  const assignedRatio = students.length > 0 ? Math.round((studentsWithTeam / students.length) * 100) : 0;
  const pendingPortfoliosCount = students.filter((s) => s.portfolioVerificationStatus === 'pending').length;

  // Urgent projects that need coordinator review or members
  const urgentProjs = useMemo(() => {
    return projects.filter((p) => p.status === 'pending' || p.urgency === 'high' || p.filledSlots < p.memberSlots);
  }, [projects]);

  // Urgent competitions (deadline within 14 days)
  const urgentCompetitions = useMemo(() => {
    return competitions.filter((c) => {
      const diff = Math.ceil((new Date(c.deadline).getTime() - Date.now()) / (1000 * 60 * 60 * 24));
      return diff > 0 && diff <= 14;
    });
  }, [competitions]);

  // Prodi distribution
  const prodiStats = [
    { label: 'Teknik Informatika', count: 4, pct: 40, color: '#2563EB' },
    { label: 'Sistem Informasi', count: 2, pct: 25, color: '#0284C7' },
    { label: 'Teknik Komputer', count: 3, pct: 25, color: '#6366F1' },
    { label: 'Desain Komunikasi Visual', count: 1, pct: 10, color: '#A855F7' },
  ];

  // Top skill demands
  const skillDemands = [
    { skill: 'Flutter / Mobile Dev', count: 8, pct: 85 },
    { skill: 'IoT & Microcontroller', count: 6, pct: 65 },
    { skill: 'UI/UX & Figma', count: 5, pct: 55 },
    { skill: 'Machine Learning / AI', count: 4, pct: 45 },
    { skill: 'Backend API & Docker', count: 4, pct: 45 },
  ];

  const getCategoryBadgeClass = (category: string) => {
    switch (category) {
      case 'IoT & Lingkungan':
        return 'badge-success';
      case 'EdTech':
        return 'badge-sky';
      case 'Healthcare':
        return 'badge-warning';
      case 'Artificial Intelligence':
        return 'badge-purple';
      case 'Mobile App':
        return 'badge-primary';
      default:
        return 'badge-primary';
    }
  };

  const getInitials = (name: string) => {
    return name
      .split(' ')
      .map((n) => n[0])
      .slice(0, 2)
      .join('')
      .toUpperCase();
  };

  return (
    <div style={{ paddingBottom: '60px', display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {/* 0. Pending Portfolio Verification Banner */}
      {pendingPortfoliosCount > 0 && (
        <div
          style={{
            padding: '14px 20px',
            backgroundColor: '#FFFBEB',
            borderRadius: '16px',
            border: '1.5px solid #FDE68A',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            flexWrap: 'wrap',
            gap: '12px',
            boxShadow: '0 2px 8px rgba(245, 158, 11, 0.1)',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <div
              style={{
                width: '38px',
                height: '38px',
                borderRadius: '10px',
                backgroundColor: '#F59E0B',
                color: '#FFFFFF',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                fontWeight: 900,
                fontSize: '16px',
                boxShadow: '0 2px 6px rgba(245, 158, 11, 0.3)',
              }}
            >
              {pendingPortfoliosCount}
            </div>
            <div>
              <h4 style={{ fontSize: '14px', fontWeight: 800, color: '#92400E', margin: 0 }}>
                {pendingPortfoliosCount} Portofolio Mahasiswa Menunggu Verifikasi Dosen
              </h4>
              <p style={{ fontSize: '12px', color: '#B45309', margin: '2px 0 0' }}>
                Mahasiswa telah mengunggah sertifikat/karya baru yang memerlukan validasi resmi untuk skor SPK SAW.
              </p>
            </div>
          </div>
          <button
            onClick={() => setActiveTab('portfolio-verification')}
            className="btn btn-sm"
            style={{
              backgroundColor: '#D97706',
              color: '#FFFFFF',
              border: 'none',
              fontWeight: 700,
              fontSize: '12.5px',
              padding: '7px 16px',
              borderRadius: '8px',
              cursor: 'pointer',
            }}
          >
            Moderasi Sekarang &rarr;
          </button>
        </div>
      )}

      {/* 1. Header Greeting (Identik Web Mahasiswa HomeView) */}
      <div style={{ marginBottom: '4px' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px', color: 'var(--color-primary)', fontWeight: 700, fontSize: '13px', marginBottom: '4px' }}>
          <Sparkles size={16} />
          <span>Portal Tata Kelola & SPK Rekomendasi Ekosistem PJBL</span>
        </div>
        <h1
          style={{
            fontSize: '26px',
            fontWeight: 800,
            color: 'var(--color-text-primary)',
            letterSpacing: '-0.5px',
            lineHeight: 1.25,
          }}
        >
          Selamat Datang, Koordinator PJBL<br />
          Kelola <span style={{ color: 'var(--color-primary)' }}>Ekosistem Tim & Validasi Proyek</span>
        </h1>
        <p style={{ fontSize: '13px', color: 'var(--color-text-secondary)', marginTop: '4px' }}>
          Semester Ganjil 2026/2027 • Pemantauan Kolaborasi Mahasiswa, Moderasi Proposal & Rekomendasi SPK SAW
        </p>
      </div>

      {/* 2. Hero Feature Banner (Pusat Kendali Moderasi & Rekomendasi - Identik Pusat Informasi Lomba) */}
      <div
        className="tm-card tm-card-blue-stroke"
        style={{
          padding: '22px 26px',
          background: 'linear-gradient(135deg, #EFF6FF 0%, #DBEAFE 50%, #EFF6FF 100%)',
          borderRadius: '24px',
          border: '1.5px solid #BFDBFE',
          boxShadow: '0 4px 20px -2px rgba(37, 99, 235, 0.08)',
          marginBottom: '24px',
        }}
      >
        {/* Top Row: Icon + Title + Urgent Counter Badge */}
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '16px', flexWrap: 'wrap', gap: '10px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <div
              style={{
                width: '44px',
                height: '44px',
                borderRadius: '50%',
                backgroundColor: 'var(--color-primary)',
                color: '#FFFFFF',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                boxShadow: '0 4px 12px rgba(37, 99, 235, 0.28)',
                flexShrink: 0,
              }}
            >
              <FolderKanban size={22} />
            </div>
            <div>
              <h3 style={{ fontSize: '17px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                Pusat Kendali Moderasi & Rekomendasi
              </h3>
              <p style={{ fontSize: '12px', color: 'var(--color-text-secondary)', marginTop: '1px' }}>
                Verifikasi cepat pengajuan proyek dan distribusi anggota tim mahasiswa
              </p>
            </div>
          </div>

          <span
            style={{
              padding: '5px 14px',
              backgroundColor: urgentProjs.length > 0 ? '#2563EB' : 'var(--color-success)',
              color: '#FFFFFF',
              borderRadius: '9999px',
              fontSize: '12px',
              fontWeight: 700,
              boxShadow: '0 2px 8px rgba(37, 99, 235, 0.2)',
            }}
          >
            {urgentProjs.length} Proyek Butuh Tindak Lanjut
          </span>
        </div>

        {/* Middle Row: Urgent Project Highlight Card (Identik Card Lomba Mendesak di Web Mahasiswa) */}
        {urgentProjs.length > 0 && (
          <div
            onClick={() => openProjectDetailModal(urgentProjs[0].id)}
            style={{
              backgroundColor: '#FFFFFF',
              borderRadius: '16px',
              padding: '14px 18px',
              border: '1px solid #BFDBFE',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              cursor: 'pointer',
              marginBottom: '16px',
              boxShadow: '0 2px 8px rgba(15, 23, 42, 0.04)',
              transition: 'all 0.2s cubic-bezier(0.16, 1, 0.3, 1)',
            }}
            className="tm-card-interactive"
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '14px', minWidth: 0 }}>
              <div
                style={{
                  width: '40px',
                  height: '40px',
                  borderRadius: '12px',
                  backgroundColor: urgentProjs[0].status === 'pending' ? '#FEF3C7' : '#FEE2E2',
                  color: urgentProjs[0].status === 'pending' ? '#D97706' : '#DC2626',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  flexShrink: 0,
                }}
              >
                {urgentProjs[0].status === 'pending' ? <Clock size={20} /> : <AlertTriangle size={20} />}
              </div>
              <div style={{ minWidth: 0 }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: '8px', flexWrap: 'wrap' }}>
                  <span
                    style={{
                      fontSize: '14px',
                      fontWeight: 800,
                      color: 'var(--color-text-primary)',
                      whiteSpace: 'nowrap',
                      overflow: 'hidden',
                      textOverflow: 'ellipsis',
                    }}
                  >
                    {urgentProjs[0].title}
                  </span>
                  <span
                    className={`badge ${urgentProjs[0].status === 'pending' ? 'badge-warning' : 'badge-danger'}`}
                    style={{ fontSize: '10.5px' }}
                  >
                    {urgentProjs[0].status === 'pending' ? 'Menunggu Approval Dosen' : 'Kekurangan Anggota'}
                  </span>
                </div>
                <div style={{ fontSize: '12px', color: 'var(--color-text-secondary)', marginTop: '2px' }}>
                  Inisiator: <strong>{urgentProjs[0].ownerName}</strong> ({urgentProjs[0].prodi}) • Kuota: {urgentProjs[0].filledSlots}/{urgentProjs[0].memberSlots} Anggota
                </div>
              </div>
            </div>

            <div style={{ display: 'flex', alignItems: 'center', gap: '8px', flexShrink: 0 }}>
              <span style={{ fontSize: '12.5px', fontWeight: 700, color: 'var(--color-primary)' }}>
                Review & ACC
              </span>
              <ChevronRight size={18} color="var(--color-primary)" />
            </div>
          </div>
        )}

        {/* Bottom Row: Pill Stats & Quick Link */}
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', flexWrap: 'wrap', gap: '10px' }}>
          <div
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              gap: '6px',
              padding: '5px 14px',
              backgroundColor: '#FFFFFF',
              borderRadius: '9999px',
              border: '1px solid #BFDBFE',
              fontSize: '12px',
              fontWeight: 700,
              color: 'var(--color-primary)',
            }}
          >
            <Sparkles size={14} />
            <span>{activeProjects} Proyek Aktif Terverifikasi</span>
          </div>

          <div
            onClick={() => setActiveTab('projects')}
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
            <span>Buka Seluruh Proyek</span>
            <ChevronRight size={16} />
          </div>
        </div>
      </div>

      {/* 3. Quick Action Stadium Pills (Identik 1:1 Web Mahasiswa: Elegan & Seragam) */}
      <div style={{ marginBottom: '28px' }}>
        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            gap: '12px',
            flexWrap: 'wrap',
          }}
        >
          {/* Pill 1: Moderasi Proyek */}
          <div
            onClick={() => setActiveTab('projects')}
            style={{
              padding: '9px 20px',
              backgroundColor: '#FFFFFF',
              border: '1.5px solid #BFDBFE',
              borderRadius: '9999px',
              display: 'inline-flex',
              alignItems: 'center',
              gap: '8px',
              cursor: 'pointer',
              boxShadow: '0 2px 8px rgba(37, 99, 235, 0.05)',
              transition: 'all 0.18s ease',
            }}
            className="tm-card-interactive"
          >
            <FolderKanban size={17} color="var(--color-primary)" />
            <span style={{ fontSize: '13px', fontWeight: 700, color: '#1E3A8A' }}>
              Moderasi Proyek
            </span>
            {pendingProjects.length > 0 && (
              <span
                style={{
                  backgroundColor: '#D97706',
                  color: '#FFFFFF',
                  borderRadius: '50%',
                  width: '20px',
                  height: '20px',
                  display: 'inline-flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  fontSize: '10.5px',
                  fontWeight: 800,
                }}
              >
                {pendingProjects.length}
              </span>
            )}
          </div>

          {/* Pill 2: Sinkron SIAKAD */}
          <div
            onClick={simulateSiakadSync}
            style={{
              padding: '9px 20px',
              backgroundColor: '#FFFFFF',
              border: '1.5px solid #BFDBFE',
              borderRadius: '9999px',
              display: 'inline-flex',
              alignItems: 'center',
              gap: '8px',
              cursor: 'pointer',
              boxShadow: '0 2px 8px rgba(37, 99, 235, 0.05)',
              transition: 'all 0.18s ease',
            }}
            className="tm-card-interactive"
          >
            <RefreshCw size={17} color="var(--color-primary)" />
            <span style={{ fontSize: '13px', fontWeight: 700, color: '#1E3A8A' }}>
              Sinkron SIAKAD
            </span>
          </div>

          {/* Pill 4: Katalog Lomba */}
          <div
            onClick={() => setActiveTab('competitions')}
            style={{
              padding: '9px 20px',
              backgroundColor: '#FFFFFF',
              border: '1.5px solid #BFDBFE',
              borderRadius: '9999px',
              display: 'inline-flex',
              alignItems: 'center',
              gap: '8px',
              cursor: 'pointer',
              boxShadow: '0 2px 8px rgba(37, 99, 235, 0.05)',
              transition: 'all 0.18s ease',
            }}
            className="tm-card-interactive"
          >
            <Trophy size={17} color="var(--color-primary)" />
            <span style={{ fontSize: '13px', fontWeight: 700, color: '#1E3A8A' }}>
              Katalog Lomba ({competitions.length})
            </span>
          </div>

          {/* Pill 5: Unduh Laporan IKU */}
          <div
            onClick={exportCsvReport}
            style={{
              padding: '9px 20px',
              backgroundColor: '#FFFFFF',
              border: '1.5px solid #BFDBFE',
              borderRadius: '9999px',
              display: 'inline-flex',
              alignItems: 'center',
              gap: '8px',
              cursor: 'pointer',
              boxShadow: '0 2px 8px rgba(37, 99, 235, 0.05)',
              transition: 'all 0.18s ease',
            }}
            className="tm-card-interactive"
          >
            <Download size={17} color="var(--color-primary)" />
            <span style={{ fontSize: '13px', fontWeight: 700, color: '#1E3A8A' }}>
              Ekspor Laporan CSV
            </span>
          </div>
        </div>
      </div>

      {/* 4. KPI Cards Grid (Modern SaaS Metric Cards) */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(240px, 1fr))', gap: '16px', marginBottom: '32px' }}>
        {/* Card 1: Total Proyek */}
        <div className="tm-card tm-card-interactive tm-card-blue-stroke" style={{ padding: '20px 22px' }}>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '14px' }}>
            <span style={{ fontSize: '11px', fontWeight: 800, textTransform: 'uppercase', letterSpacing: '0.06em', color: 'var(--color-text-secondary)' }}>
              Total Proyek PJBL
            </span>
            <div
              style={{
                width: '40px',
                height: '40px',
                borderRadius: '12px',
                backgroundColor: 'var(--color-primary-pale)',
                color: 'var(--color-primary)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <FolderGit2 size={20} />
            </div>
          </div>
          <div style={{ display: 'flex', alignItems: 'baseline', gap: '8px' }}>
            <span style={{ fontSize: '28px', fontWeight: 900, color: 'var(--color-text-primary)', letterSpacing: '-0.5px' }}>
              {totalProjects}
            </span>
            <span className="badge badge-success" style={{ fontSize: '11px' }}>
              {activeProjects} Aktif
            </span>
          </div>
          <p style={{ fontSize: '11.5px', color: 'var(--color-text-muted)', marginTop: '6px' }}>
            Terdaftar di platform semester ini
          </p>
        </div>

        {/* Card 2: Mahasiswa Terdaftar */}
        <div className="tm-card tm-card-interactive tm-card-blue-stroke" style={{ padding: '20px 22px' }}>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '14px' }}>
            <span style={{ fontSize: '11px', fontWeight: 800, textTransform: 'uppercase', letterSpacing: '0.06em', color: 'var(--color-text-secondary)' }}>
              Mahasiswa Terdaftar
            </span>
            <div
              style={{
                width: '40px',
                height: '40px',
                borderRadius: '12px',
                backgroundColor: '#EEF2FF',
                color: '#4F46E5',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <GraduationCap size={20} />
            </div>
          </div>
          <div style={{ display: 'flex', alignItems: 'baseline', gap: '8px' }}>
            <span style={{ fontSize: '28px', fontWeight: 900, color: 'var(--color-text-primary)', letterSpacing: '-0.5px' }}>
              {students.length}
            </span>
            <span className="badge badge-primary" style={{ fontSize: '11px' }}>
              4 Program Studi
            </span>
          </div>
          <p style={{ fontSize: '11.5px', color: 'var(--color-text-muted)', marginTop: '6px' }}>
            Data sinkron otomatis dari SIAKAD
          </p>
        </div>

        {/* Card 3: Tingkat Keterisian */}
        <div className="tm-card tm-card-interactive tm-card-blue-stroke" style={{ padding: '20px 22px' }}>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '14px' }}>
            <span style={{ fontSize: '11px', fontWeight: 800, textTransform: 'uppercase', letterSpacing: '0.06em', color: 'var(--color-text-secondary)' }}>
              Tingkat Keterisian Tim
            </span>
            <div
              style={{
                width: '40px',
                height: '40px',
                borderRadius: '12px',
                backgroundColor: 'var(--color-secondary-pale)',
                color: 'var(--color-success)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <PieChart size={20} />
            </div>
          </div>
          <div style={{ display: 'flex', alignItems: 'baseline', gap: '8px' }}>
            <span style={{ fontSize: '28px', fontWeight: 900, color: 'var(--color-text-primary)', letterSpacing: '-0.5px' }}>
              {assignedRatio}%
            </span>
            <span className="badge badge-success" style={{ fontSize: '11px' }}>
              +14% minggu ini
            </span>
          </div>
          <div style={{ marginTop: '6px', display: 'flex', alignItems: 'center', gap: '8px' }}>
            <div style={{ flex: 1, height: '6px', backgroundColor: '#F1F5F9', borderRadius: '3px', overflow: 'hidden' }}>
              <div style={{ width: `${assignedRatio}%`, height: '100%', backgroundColor: 'var(--color-success)', borderRadius: '3px' }} />
            </div>
            <span style={{ fontSize: '11px', fontWeight: 700, color: 'var(--color-text-secondary)' }}>
              {studentsWithTeam}/{students.length}
            </span>
          </div>
        </div>

        {/* Card 4: Mahasiswa Tanpa Tim */}
        <div className="tm-card tm-card-interactive" style={{ padding: '20px 22px', border: unassignedStudents.length > 0 ? '1.5px solid #FCD34D' : '1px solid var(--color-border)', backgroundColor: unassignedStudents.length > 0 ? '#FFFDF5' : '#FFFFFF' }}>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '14px' }}>
            <span style={{ fontSize: '11px', fontWeight: 800, textTransform: 'uppercase', letterSpacing: '0.06em', color: 'var(--color-text-secondary)' }}>
              Mahasiswa Tanpa Tim
            </span>
            <div
              style={{
                width: '40px',
                height: '40px',
                borderRadius: '12px',
                backgroundColor: '#FEF3C7',
                color: '#D97706',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <UserX size={20} />
            </div>
          </div>
          <div style={{ display: 'flex', alignItems: 'baseline', gap: '8px' }}>
            <span style={{ fontSize: '28px', fontWeight: 900, color: '#D97706', letterSpacing: '-0.5px' }}>
              {unassignedStudents.length}
            </span>
            <span className="badge badge-warning" style={{ fontSize: '11px' }}>
              Perlu Intervensi
            </span>
          </div>
          <p style={{ fontSize: '11.5px', color: 'var(--color-text-muted)', marginTop: '6px' }}>
            Gunakan fitur intervensi koordinator
          </p>
        </div>
      </div>

      {/* 5. Section: Proyek Butuh Validasi Proposal & Intervensi Anggota (Identik Style ProjectCard Web Mahasiswa) */}
      <div style={{ marginBottom: '36px' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '18px', flexWrap: 'wrap', gap: '10px' }}>
          <div>
            <h2 style={{ fontSize: '20px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
              Proyek Butuh Validasi Proposal & Intervensi
            </h2>
            <p style={{ fontSize: '13px', color: 'var(--color-text-secondary)', marginTop: '2px' }}>
              Tinjau proposal tertunda dan pasangkan anggota tim untuk lowongan yang belum terpenuhi
            </p>
          </div>

          <div
            onClick={() => setActiveTab('projects')}
            style={{
              fontSize: '13.5px',
              fontWeight: 700,
              color: 'var(--color-primary)',
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              gap: '4px',
            }}
          >
            <span>Kelola Semua Proyek ({projects.length})</span>
            <ChevronRight size={16} />
          </div>
        </div>

        {/* Project Card Grid (Sesuai Gaya Kartu Proyek Web Mahasiswa) */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(340px, 1fr))', gap: '20px' }}>
          {urgentProjs.slice(0, 3).map((project) => {
            const remainingSlots = Math.max(0, project.memberSlots - project.filledSlots);
            const isPending = project.status === 'pending';

            return (
              <div
                key={project.id}
                className="tm-card tm-card-interactive tm-card-blue-stroke"
                style={{
                  borderRadius: '20px',
                  backgroundColor: '#FFFFFF',
                  overflow: 'hidden',
                  display: 'flex',
                  flexDirection: 'column',
                  justifyContent: 'space-between',
                  boxShadow: 'var(--shadow-card)',
                  transition: 'all 0.2s cubic-bezier(0.16, 1, 0.3, 1)',
                }}
              >
                <div>
                  {/* Poster Pamflet Proyek */}
                  {project.posterUrl ? (
                    <div
                      style={{
                        position: 'relative',
                        height: '140px',
                        overflow: 'hidden',
                        backgroundColor: '#F1F5F9',
                        cursor: 'pointer',
                      }}
                      onClick={() => openProjectDetailModal(project.id)}
                    >
                      <img
                        src={project.posterUrl}
                        alt={project.title}
                        style={{
                          width: '100%',
                          height: '100%',
                          objectFit: 'cover',
                          display: 'block',
                        }}
                      />
                      <div
                        style={{
                          position: 'absolute',
                          inset: 0,
                          background: 'linear-gradient(to top, rgba(15, 23, 42, 0.45) 0%, transparent 60%)',
                        }}
                      />
                      <div
                        style={{
                          position: 'absolute',
                          top: '10px',
                          right: '10px',
                          backgroundColor: 'rgba(15, 23, 42, 0.7)',
                          backdropFilter: 'blur(4px)',
                          color: '#FFFFFF',
                          fontSize: '11px',
                          fontWeight: 700,
                          padding: '3px 8px',
                          borderRadius: '9999px',
                          display: 'flex',
                          alignItems: 'center',
                          gap: '4px',
                        }}
                      >
                        <ImageIcon size={11} />
                        <span>Pamflet Proyek</span>
                      </div>
                    </div>
                  ) : (
                    <div
                      style={{
                        height: '100px',
                        background: 'linear-gradient(135deg, #EFF6FF 0%, #DBEAFE 100%)',
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'space-between',
                        padding: '16px 20px',
                        borderBottom: '1px solid #BFDBFE',
                      }}
                    >
                      <div style={{ display: 'flex', alignItems: 'center', gap: '8px', color: 'var(--color-primary)' }}>
                        <FolderKanban size={24} />
                        <span style={{ fontSize: '13px', fontWeight: 800 }}>Proposal Proyek PJBL</span>
                      </div>
                      <span className={`badge ${isPending ? 'badge-warning' : 'badge-danger'}`} style={{ fontSize: '11px' }}>
                        {isPending ? 'Menunggu Approval' : 'Kekurangan Anggota'}
                      </span>
                    </div>
                  )}

                  {/* Body Content */}
                  <div style={{ padding: '18px 20px' }}>
                    {/* Badges Row */}
                    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: '8px', marginBottom: '10px' }}>
                      <span className={`badge ${getCategoryBadgeClass(project.category)}`}>
                        {project.category}
                      </span>

                      <span
                        className="badge"
                        style={{
                          backgroundColor: isPending ? '#FEF3C7' : remainingSlots > 0 ? 'var(--color-primary-pale)' : '#F1F5F9',
                          color: isPending ? '#D97706' : remainingSlots > 0 ? 'var(--color-primary)' : 'var(--color-text-muted)',
                          border: `1px solid ${isPending ? '#FDE68A' : remainingSlots > 0 ? 'var(--color-primary-light)' : '#E2E8F0'}`,
                        }}
                      >
                        <Users size={12} />
                        <span>
                          {isPending ? 'Status: Pending' : `Sisa ${remainingSlots} dari ${project.memberSlots} Slot`}
                        </span>
                      </span>
                    </div>

                    {/* Project Title */}
                    <h3
                      onClick={() => openProjectDetailModal(project.id)}
                      style={{
                        fontSize: '16.5px',
                        fontWeight: 800,
                        color: 'var(--color-text-primary)',
                        lineHeight: 1.35,
                        marginBottom: '6px',
                        cursor: 'pointer',
                      }}
                    >
                      {project.title}
                    </h3>

                    {/* Description */}
                    <p
                      style={{
                        fontSize: '12.5px',
                        color: 'var(--color-text-secondary)',
                        lineHeight: 1.45,
                        marginBottom: '14px',
                        display: '-webkit-box',
                        WebkitLineClamp: 2,
                        WebkitBoxOrient: 'vertical',
                        overflow: 'hidden',
                      }}
                    >
                      {project.description}
                    </p>

                    {/* Required Skills Chips */}
                    <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px', marginBottom: '14px' }}>
                      {project.requiredSkills.slice(0, 3).map((skill, idx) => (
                        <span
                          key={idx}
                          style={{
                            fontSize: '11px',
                            fontWeight: 600,
                            color: 'var(--color-text-primary)',
                            backgroundColor: 'var(--color-surface-variant)',
                            padding: '3px 8px',
                            borderRadius: '8px',
                            border: '1px solid #E2E8F0',
                          }}
                        >
                          {skill}
                        </span>
                      ))}
                      {project.requiredSkills.length > 3 && (
                        <span style={{ fontSize: '11px', fontWeight: 600, color: 'var(--color-text-muted)', padding: '3px 4px' }}>
                          +{project.requiredSkills.length - 3} lainnya
                        </span>
                      )}
                    </div>

                    {/* Creator Row */}
                    <div style={{ display: 'flex', alignItems: 'center', gap: '10px', paddingTop: '10px', borderTop: '1px solid var(--color-border-subtle)' }}>
                      <div
                        style={{
                          width: '32px',
                          height: '32px',
                          borderRadius: '50%',
                          background: 'linear-gradient(135deg, #2563EB 0%, #1D4ED8 100%)',
                          color: '#FFFFFF',
                          display: 'flex',
                          alignItems: 'center',
                          justifyContent: 'center',
                          fontSize: '12px',
                          fontWeight: 800,
                          flexShrink: 0,
                        }}
                      >
                        {getInitials(project.ownerName)}
                      </div>
                      <div style={{ minWidth: 0, flex: 1 }}>
                        <div style={{ fontSize: '12.5px', fontWeight: 700, color: 'var(--color-text-primary)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                          {project.ownerName}
                        </div>
                        <div style={{ fontSize: '11px', color: 'var(--color-text-muted)' }}>
                          {project.prodi} • {project.filledSlots}/{project.memberSlots} Anggota
                        </div>
                      </div>
                    </div>
                  </div>
                </div>

                {/* Card Action Footer */}
                <div
                  style={{
                    padding: '12px 20px',
                    backgroundColor: '#F8FAFC',
                    borderTop: '1px solid var(--color-border-subtle)',
                    display: 'flex',
                    alignItems: 'center',
                    gap: '8px',
                  }}
                >
                  <button
                    onClick={() => openProjectDetailModal(project.id)}
                    className="btn btn-sm btn-primary"
                    style={{ flex: 1, justifyContent: 'center' }}
                  >
                    <FileSearch size={14} />
                    <span>{isPending ? 'Tinjau & Validasi' : 'Lihat Detail'}</span>
                  </button>

                  <button
                    onClick={() => openInterventionModal(project.id)}
                    className="btn btn-sm btn-outline"
                    title="Intervensi Anggota (Pasangkan Mahasiswa)"
                    style={{ padding: '6px 12px' }}
                  >
                    <UserPlus size={15} />
                    <span>Intervensi</span>
                  </button>
                </div>
              </div>
            );
          })}
        </div>
      </div>

      {/* 6. Section: Mahasiswa Siap Ditempatkan (Belum Memiliki Tim) */}
      <div style={{ marginBottom: '36px' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '18px', flexWrap: 'wrap', gap: '10px' }}>
          <div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <h2 style={{ fontSize: '20px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                Mahasiswa Butuh Penempatan Tim
              </h2>
              <span className="badge badge-warning" style={{ fontSize: '11px' }}>
                {unassignedStudents.length} Mahasiswa
              </span>
            </div>
            <p style={{ fontSize: '13px', color: 'var(--color-text-secondary)', marginTop: '2px' }}>
              Daftar mahasiswa yang belum memiliki kelompok PJBL dan siap diintervensi oleh koordinator
            </p>
          </div>

          <div
            onClick={() => setActiveTab('students')}
            style={{
              fontSize: '13.5px',
              fontWeight: 700,
              color: 'var(--color-primary)',
              cursor: 'pointer',
              display: 'flex',
              alignItems: 'center',
              gap: '4px',
            }}
          >
            <span>Buka Seluruh Mahasiswa</span>
            <ChevronRight size={16} />
          </div>
        </div>

        {unassignedStudents.length === 0 ? (
          <div className="tm-card" style={{ padding: '32px', textAlign: 'center', backgroundColor: '#FFFFFF', borderRadius: '18px' }}>
            <div style={{ width: '48px', height: '48px', borderRadius: '50%', backgroundColor: 'var(--color-secondary-pale)', color: 'var(--color-success)', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', marginBottom: '10px' }}>
              <CheckCircle2 size={24} />
            </div>
            <h4 style={{ fontSize: '15.5px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
              Semua Mahasiswa Telah Terdistribusi
            </h4>
            <p style={{ fontSize: '12.5px', color: 'var(--color-text-secondary)', marginTop: '4px' }}>
              Seluruh mahasiswa aktif telah tergabung dalam kelompok proyek PJBL semester ini.
            </p>
          </div>
        ) : (
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(320px, 1fr))', gap: '16px' }}>
            {unassignedStudents.slice(0, 3).map((stu) => (
              <div
                key={stu.id}
                className="tm-card tm-card-interactive tm-card-blue-stroke"
                style={{
                  padding: '18px 20px',
                  borderRadius: '18px',
                  backgroundColor: '#FFFFFF',
                  display: 'flex',
                  flexDirection: 'column',
                  justifyContent: 'space-between',
                  gap: '14px',
                }}
              >
                <div>
                  <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '12px' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                      <div
                        style={{
                          width: '42px',
                          height: '42px',
                          borderRadius: '14px',
                          background: 'linear-gradient(135deg, #4F46E5 0%, #3B82F6 100%)',
                          color: '#FFFFFF',
                          display: 'flex',
                          alignItems: 'center',
                          justifyContent: 'center',
                          fontSize: '15px',
                          fontWeight: 800,
                          flexShrink: 0,
                          boxShadow: '0 3px 10px rgba(79, 70, 229, 0.25)',
                        }}
                      >
                        {getInitials(stu.name)}
                      </div>
                      <div>
                        <h4
                          onClick={() => openStudentDetailModal(stu.id)}
                          style={{ fontSize: '15px', fontWeight: 800, color: 'var(--color-text-primary)', cursor: 'pointer' }}
                        >
                          {stu.name}
                        </h4>
                        <div style={{ fontSize: '12px', color: 'var(--color-text-secondary)', marginTop: '1px' }}>
                          NIM: {stu.nim} • {stu.prodi}
                        </div>
                      </div>
                    </div>

                    <span className="badge badge-success" style={{ fontSize: '11px', fontWeight: 800 }}>
                      IPK {stu.gpa.toFixed(2)}
                    </span>
                  </div>

                  {/* Skills tags */}
                  <div style={{ display: 'flex', flexWrap: 'wrap', gap: '5px', marginBottom: '10px' }}>
                    {stu.skills.slice(0, 3).map((sk, idx) => (
                      <span
                        key={idx}
                        style={{
                          fontSize: '11px',
                          fontWeight: 600,
                          color: 'var(--color-primary-dark)',
                          backgroundColor: 'var(--color-primary-pale)',
                          padding: '2px 8px',
                          borderRadius: '6px',
                          border: '1px solid var(--color-primary-light)',
                        }}
                      >
                        {sk}
                      </span>
                    ))}
                    {stu.skills.length > 3 && (
                      <span style={{ fontSize: '11px', color: 'var(--color-text-muted)', padding: '2px 4px' }}>
                        +{stu.skills.length - 3}
                      </span>
                    )}
                  </div>
                </div>

                <div style={{ display: 'flex', alignItems: 'center', gap: '8px', paddingTop: '10px', borderTop: '1px solid var(--color-border-subtle)' }}>
                  <button
                    onClick={() => {
                      if (urgentProjs.length > 0) {
                        openInterventionModal(urgentProjs[0].id);
                      } else if (projects.length > 0) {
                        openInterventionModal(projects[0].id);
                      }
                    }}
                    className="btn btn-sm btn-primary"
                    style={{ flex: 1, justifyContent: 'center' }}
                  >
                    <UserPlus size={14} />
                    <span>Pasangkan ke Tim</span>
                  </button>

                  <button
                    onClick={() => openStudentDetailModal(stu.id)}
                    className="btn btn-sm btn-outline"
                    title="Lihat Profil Lengkap"
                  >
                    <span>Profil</span>
                  </button>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>

      {/* 7. Section: Lomba Mendekati Batas Registrasi & Delegasi Kampus */}
      {urgentCompetitions.length > 0 && (
        <div style={{ marginBottom: '36px' }}>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '18px', flexWrap: 'wrap', gap: '10px' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <div
                style={{
                  width: '32px',
                  height: '32px',
                  borderRadius: '10px',
                  backgroundColor: '#FEF3C7',
                  color: '#D97706',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                }}
              >
                <Trophy size={18} />
              </div>
              <div>
                <h2 style={{ fontSize: '18px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                  Batas Pendaftaran Lomba Mendekat
                </h2>
                <p style={{ fontSize: '12px', color: 'var(--color-text-secondary)' }}>
                  Pengingat delegasi tim mahasiswa untuk kompetisi berskala nasional & internasional
                </p>
              </div>
            </div>

            <div
              onClick={() => setActiveTab('competitions')}
              style={{
                fontSize: '13px',
                fontWeight: 700,
                color: 'var(--color-primary)',
                cursor: 'pointer',
                display: 'flex',
                alignItems: 'center',
                gap: '4px',
              }}
            >
              <span>Katalog Lengkap ({competitions.length})</span>
              <ChevronRight size={16} />
            </div>
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(320px, 1fr))', gap: '16px' }}>
            {urgentCompetitions.map((comp) => {
              const diffDays = Math.ceil((new Date(comp.deadline).getTime() - Date.now()) / (1000 * 60 * 60 * 24));
              return (
                <div
                  key={comp.id}
                  onClick={() => openCompetitionDetailModal(comp.id)}
                  className="tm-card tm-card-interactive tm-card-blue-stroke"
                  style={{
                    padding: '16px 18px',
                    borderRadius: '18px',
                    backgroundColor: '#FFFFFF',
                    cursor: 'pointer',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'space-between',
                    gap: '14px',
                  }}
                >
                  <div style={{ display: 'flex', alignItems: 'center', gap: '14px', minWidth: 0 }}>
                    {comp.posterUrl ? (
                      <img
                        src={comp.posterUrl}
                        alt={comp.title}
                        style={{
                          width: '52px',
                          height: '52px',
                          borderRadius: '12px',
                          objectFit: 'cover',
                          flexShrink: 0,
                          border: '1px solid #BFDBFE',
                        }}
                      />
                    ) : (
                      <div
                        style={{
                          width: '52px',
                          height: '52px',
                          borderRadius: '12px',
                          backgroundColor: '#EFF6FF',
                          color: 'var(--color-primary)',
                          display: 'flex',
                          alignItems: 'center',
                          justifyContent: 'center',
                          flexShrink: 0,
                          border: '1px solid #BFDBFE',
                        }}
                      >
                        <Trophy size={24} />
                      </div>
                    )}

                    <div style={{ minWidth: 0 }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                        <span className="badge badge-sky" style={{ fontSize: '10px' }}>
                          {comp.category}
                        </span>
                        <span className="badge badge-danger" style={{ fontSize: '10px' }}>
                          Sisa {diffDays} Hari
                        </span>
                      </div>
                      <h4 style={{ fontSize: '14px', fontWeight: 800, color: 'var(--color-text-primary)', marginTop: '4px', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                        {comp.title}
                      </h4>
                      <p style={{ fontSize: '11.5px', color: 'var(--color-text-muted)', marginTop: '1px' }}>
                        {comp.organizer} • {comp.registeredTeams} Tim Terdaftar
                      </p>
                    </div>
                  </div>

                  <ChevronRight size={18} color="var(--color-primary)" style={{ flexShrink: 0 }} />
                </div>
              );
            })}
          </div>
        </div>
      )}

      {/* 8. Visual Analytics Grid (Sebaran Prodi & Top Demand Skills) */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(360px, 1fr))', gap: '20px', marginBottom: '32px' }}>
        {/* Sebaran Prodi */}
        <div className="tm-card tm-card-blue-stroke" style={{ padding: '24px', borderRadius: '20px' }}>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '20px' }}>
            <div>
              <h3 style={{ fontSize: '16px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                Distribusi Tim per Program Studi
              </h3>
              <p style={{ fontSize: '12px', color: 'var(--color-text-muted)', marginTop: '2px' }}>
                Persentase sebaran inisiasi proyek PJBL
              </p>
            </div>
            <div style={{ width: '38px', height: '38px', borderRadius: '12px', backgroundColor: 'var(--color-primary-pale)', color: 'var(--color-primary)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <Layers size={18} />
            </div>
          </div>

          <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
            {prodiStats.map((item) => (
              <div key={item.label}>
                <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '12.5px', marginBottom: '6px' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                    <span style={{ width: '10px', height: '10px', borderRadius: '50%', backgroundColor: item.color }} />
                    <span style={{ fontWeight: 700, color: 'var(--color-text-primary)' }}>{item.label}</span>
                  </div>
                  <span style={{ fontWeight: 800, color: item.color }}>{item.count} Proyek ({item.pct}%)</span>
                </div>
                <div style={{ width: '100%', height: '8px', backgroundColor: '#F1F5F9', borderRadius: '4px', overflow: 'hidden' }}>
                  <div
                    style={{
                      width: `${item.pct}%`,
                      height: '100%',
                      backgroundColor: item.color,
                      borderRadius: '4px',
                      transition: 'width 0.6s cubic-bezier(0.16, 1, 0.3, 1)',
                    }}
                  />
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Top Skill Demands */}
        <div className="tm-card tm-card-blue-stroke" style={{ padding: '24px', borderRadius: '20px' }}>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '20px' }}>
            <div>
              <h3 style={{ fontSize: '16px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                Keahlian Paling Banyak Dicari
              </h3>
              <p style={{ fontSize: '12px', color: 'var(--color-text-muted)', marginTop: '2px' }}>
                Posisi terbuka yang dibutuhkan oleh tim mahasiswa
              </p>
            </div>
            <span className="badge badge-primary" style={{ fontSize: '11px', padding: '4px 10px' }}>
              SPK SAW Radar
            </span>
          </div>

          <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
            {skillDemands.map((item) => (
              <div key={item.skill}>
                <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '12.5px', marginBottom: '6px' }}>
                  <span style={{ fontWeight: 700, color: 'var(--color-text-primary)' }}>{item.skill}</span>
                  <span style={{ fontWeight: 800, color: 'var(--color-primary)' }}>{item.count} Posisi Terbuka</span>
                </div>
                <div style={{ width: '100%', height: '8px', backgroundColor: '#F1F5F9', borderRadius: '4px', overflow: 'hidden' }}>
                  <div
                    style={{
                      width: `${item.pct}%`,
                      height: '100%',
                      background: 'linear-gradient(90deg, #2563EB 0%, #60A5FA 100%)',
                      borderRadius: '4px',
                      transition: 'width 0.6s cubic-bezier(0.16, 1, 0.3, 1)',
                    }}
                  />
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* 9. Log Aktivitas Sistem Terkini (Clean Modern Timeline) */}
      <div className="tm-card tm-card-blue-stroke" style={{ padding: '24px', borderRadius: '20px' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '18px', paddingBottom: '14px', borderBottom: '1px solid var(--color-border)' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
            <div
              style={{
                width: '36px',
                height: '36px',
                borderRadius: '10px',
                backgroundColor: 'var(--color-primary-pale)',
                color: 'var(--color-primary)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <Activity size={18} />
            </div>
            <div>
              <h3 style={{ fontSize: '16px', fontWeight: 800, color: 'var(--color-text-primary)' }}>
                Log Aktivitas Sistem Terkini
              </h3>
              <p style={{ fontSize: '12px', color: 'var(--color-text-muted)', marginTop: '1px' }}>
                Pembaruan dari aplikasi mobile dan portal admin
              </p>
            </div>
          </div>
          <span className="badge badge-success" style={{ fontSize: '11px' }}>
            <CheckCircle2 size={12} />
            Real-time
          </span>
        </div>

        <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
          {activityLogs.map((log) => {
            const isSuccess = log.type === 'success';
            const isWarning = log.type === 'warning';
            return (
              <div
                key={log.id}
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'space-between',
                  padding: '12px 16px',
                  borderRadius: '14px',
                  backgroundColor: 'var(--color-surface-variant)',
                  border: '1px solid var(--color-border-subtle)',
                  transition: 'background-color 0.15s ease',
                }}
              >
                <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                  <div
                    style={{
                      width: '32px',
                      height: '32px',
                      borderRadius: '50%',
                      backgroundColor: isSuccess ? 'var(--color-secondary-pale)' : isWarning ? '#FEF3C7' : 'var(--color-primary-pale)',
                      color: isSuccess ? 'var(--color-success)' : isWarning ? '#D97706' : 'var(--color-primary)',
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                      flexShrink: 0,
                    }}
                  >
                    {isSuccess ? <CheckCircle2 size={16} /> : isWarning ? <AlertTriangle size={16} /> : <Activity size={16} />}
                  </div>
                  <div>
                    <h5 style={{ fontSize: '13px', fontWeight: 700, color: 'var(--color-text-primary)' }}>
                      {log.action}
                    </h5>
                    <p style={{ fontSize: '12px', color: 'var(--color-text-secondary)', marginTop: '2px' }}>
                      {log.detail}
                    </p>
                  </div>
                </div>
                <span style={{ fontSize: '11.5px', color: 'var(--color-text-muted)', whiteSpace: 'nowrap' }}>
                  {log.time}
                </span>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
};
