import React, { createContext, useContext, useState, useEffect } from 'react';
import type {
  AdminTab,
  ProjectItem,
  StudentProfile,
  PortfolioItem,
  CompetitionItem,
  SawWeights,
  ActivityLog,
  SawRankResult,
  ToastItem,
} from '../types';

const API_URL = 'http://127.0.0.1:8000/api';

interface ApiProject {
  id: number;
  pembuat_id: number;
  kategori_id: number | null;
  nama_proyek: string;
  deskripsi: string | null;
  status: string | null;
  tanggal_buat: string | null;
  nama_pembuat: string | null;
  email_pembuat: string | null;
}

const mapApiProject = (project: ApiProject): ProjectItem => ({
  id: String(project.id),
  title: project.nama_proyek,
  description: project.deskripsi || '',
  category: project.kategori_id
    ? String(project.kategori_id)
    : 'Belum ditentukan',
  ownerId: String(project.pembuat_id),
  ownerName: project.nama_pembuat || 'Tidak diketahui',
  prodi: '-',
  posterUrl: null,
  memberSlots: 0,
  filledSlots: 0,
  deadline: '-',
  status: project.status === 'aktif' ? 'open' : 'pending',
  urgency: 'none',
  targetPrograms: [],
  targetCohorts: [],
  criteriaWeights: DEFAULT_SAW_WEIGHTS,
  requiredSkills: [],
  members: [],
});

interface ApiPortfolioRaw {
  id?: string;
  title?: string;
  link?: string;
  file_url?: string;
  imageUrl?: string;
  file_name?: string;
  type?: string;
  description?: string;
  uploaded_at?: string;
  date?: string;
  verification_status?: string;
  status?: string;
  reviewer_notes?: string;
  verified_at?: string;
  verified_by?: string;
}

interface ApiStudent {
  id: number | string;
  user_id?: number;
  nim?: string;
  nama?: string;
  full_name?: string;
  email?: string;
  jurusan?: string;
  study_program?: string;
  angkatan?: number;
  cohort_year?: number;
  foto_profil?: string;
  avatar_url?: string;
  avatar?: string;
  bio?: string;
  ipk?: number | string;
  gpa?: number | string;
  skills?: string[] | string;
  keahlian?: string[] | string;
  interests?: string[] | string;
  minat?: string[] | string;
  ketersediaan?: string;
  availability?: string;
  status_team?: string;
  active_project_id?: string | null;
  active_project_name?: string | null;
  portfolio_items?: ApiPortfolioRaw[];
  portofolio?: string | ApiPortfolioRaw[];
}

const normalizeVerificationStatus = (status?: string): 'unsubmitted' | 'pending' | 'verified' | 'revision' => {
  const s = (status || '').toLowerCase().trim();
  if (s === 'terverifikasi' || s === 'verified') return 'verified';
  if (s === 'revisi' || s === 'revision') return 'revision';
  if (s === 'menunggu' || s === 'pending') return 'pending';
  return 'pending';
};

const mapApiStudent = (student: ApiStudent): StudentProfile => {
  // Parsing skills
  let skillsArr: string[] = [];
  if (Array.isArray(student.skills)) {
    skillsArr = student.skills;
  } else if (typeof student.skills === 'string') {
    skillsArr = student.skills.split(',').map((s) => s.trim()).filter(Boolean);
  } else if (typeof student.keahlian === 'string') {
    skillsArr = student.keahlian.split(',').map((s) => s.trim()).filter(Boolean);
  }

  // Parsing interests
  let interestsArr: string[] = [];
  if (Array.isArray(student.interests)) {
    interestsArr = student.interests;
  } else if (typeof student.interests === 'string') {
    interestsArr = student.interests.split(',').map((s) => s.trim()).filter(Boolean);
  } else if (typeof student.minat === 'string') {
    interestsArr = student.minat.split(',').map((s) => s.trim()).filter(Boolean);
  }

  // Parsing availability
  let avail: 'Tersedia' | 'Sibuk' | 'Terbatas' = 'Tersedia';
  const availStr = (student.availability || student.ketersediaan || '').toLowerCase();
  if (availStr === 'sibuk') avail = 'Sibuk';
  else if (availStr === 'terbatas') avail = 'Terbatas';

  // Parsing GPA
  const gpaVal = Number(student.gpa ?? student.ipk ?? 3.5);

  // Parsing Avatar URL
  let avatarUrl = student.avatar_url || student.foto_profil || student.avatar || '';
  if (avatarUrl && !avatarUrl.startsWith('http')) {
    avatarUrl = `http://127.0.0.1:8000/${avatarUrl.replace(/^\/+/, '')}`;
  }

  // Parsing Portfolios
  let rawPortos: ApiPortfolioRaw[] = [];
  if (Array.isArray(student.portfolio_items)) {
    rawPortos = student.portfolio_items;
  } else if (typeof student.portofolio === 'string' && student.portofolio.startsWith('[')) {
    try {
      rawPortos = JSON.parse(student.portofolio);
    } catch {
      rawPortos = [];
    }
  }

  const portfolioItems: PortfolioItem[] = rawPortos.map((p, idx) => {
    let pLink = p.file_url || p.link || '';
    if (pLink && !pLink.startsWith('http')) {
      pLink = `http://127.0.0.1:8000/${pLink.replace(/^\/+/, '')}`;
    }
    const isImage = /\.(jpeg|jpg|png|webp|gif)$/i.test(pLink);
    return {
      id: p.id || `porto-${student.id}-${idx}`,
      title: p.title || p.file_name || 'Portofolio Mahasiswa',
      imageUrl: isImage ? pLink : p.imageUrl,
      link: pLink,
      description: p.description || '',
      date: p.uploaded_at || p.date || new Date().toISOString(),
      verificationStatus: normalizeVerificationStatus(p.verification_status || p.status),
      reviewerNotes: p.reviewer_notes || '',
      verifiedAt: p.verified_at,
    };
  });

  // Calculate overall portfolio verification status
  let overallVerification: 'unsubmitted' | 'pending' | 'verified' | 'revision' = 'unsubmitted';
  if (portfolioItems.length > 0) {
    if (portfolioItems.some((i) => i.verificationStatus === 'pending')) {
      overallVerification = 'pending';
    } else if (portfolioItems.some((i) => i.verificationStatus === 'revision')) {
      overallVerification = 'revision';
    } else if (portfolioItems.every((i) => i.verificationStatus === 'verified')) {
      overallVerification = 'verified';
    } else {
      overallVerification = 'pending';
    }
  }

  // Status Team
  let statusTeam: 'Ketua Tim' | 'Anggota Tim' | 'Belum Ada Tim' = 'Belum Ada Tim';
  const stStr = (student.status_team || '').trim();
  if (stStr === 'Ketua Tim' || stStr === 'Pembuat Proyek') {
    statusTeam = 'Ketua Tim';
  } else if (stStr === 'Anggota Tim') {
    statusTeam = 'Anggota Tim';
  }

  return {
    id: String(student.id || student.user_id),
    nim: student.nim || '-',
    name: student.nama || student.full_name || 'Mahasiswa',
    prodi: student.jurusan || student.study_program || 'Teknik Informatika',
    cohort: Number(student.angkatan || student.cohort_year || 2024),
    gpa: isNaN(gpaVal) ? 3.5 : gpaVal,
    skills: skillsArr,
    interests: interestsArr,
    availability: avail,
    projectCount: statusTeam === 'Belum Ada Tim' ? 0 : 1,
    statusTeam,
    activeProjectId: student.active_project_id || null,
    activeProjectName: student.active_project_name || null,
    avatar: avatarUrl,
    bio: student.bio || '',
    email: student.email || '',
    portfolioItems,
    portfolioVerificationStatus: overallVerification,
  };
};

interface AdminContextType {
  // Auth
  isAuthenticated: boolean;
  currentUserEmail: string;
  login: (email: string, password?: string) => { success: boolean; role: 'student' | 'admin'; message?: string };
  logout: () => void;

  activeTab: AdminTab;
  setActiveTab: (tab: AdminTab) => void;
  globalSearch: string;
  setGlobalSearch: (q: string) => void;

  projects: ProjectItem[];
  students: StudentProfile[];
  competitions: CompetitionItem[];
  sawWeights: SawWeights;
  activityLogs: ActivityLog[];
  toasts: ToastItem[];

  showToast: (message: string, type?: ToastItem['type']) => void;
  removeToast: (id: string) => void;

  // Actions
  updateProjectStatus: (projectId: string, status: ProjectItem['status']) => void;
  deleteProject: (projectId: string, reason?: string) => void;
  assignStudentToProject: (projectId: string, studentId: string, roleName?: string) => boolean;

  addCompetition: (comp: Omit<CompetitionItem, 'id' | 'registeredTeams' | 'registeredTeamsList'>) => void;
  updateCompetition: (id: string, updated: Partial<CompetitionItem>) => void;
  deleteCompetition: (id: string) => void;

  saveSawWeights: (weights: SawWeights) => void;
  calculateSawRanking: (projectId: string, customWeights?: SawWeights | null) => SawRankResult[];

  simulateSiakadSync: () => void;
  resetData: () => void;
  exportCsvReport: () => void;

  verifyStudentPortfolio: (studentId: string, portfolioId: string) => void;
  requestStudentPortfolioRevision: (studentId: string, portfolioId: string, notes: string) => void;
  portfolioReviewModalData: { studentId: string; studentName: string; item: PortfolioItem } | null;
  openPortfolioReviewModal: (studentId: string, studentName: string, item: PortfolioItem) => void;
  closePortfolioReviewModal: () => void;

  // Modals
  projectDetailModalId: string | null;
  openProjectDetailModal: (id: string) => void;

  deleteProjectModalId: string | null;
  openDeleteProjectModal: (id: string) => void;

  interventionModalProjectId: string | null;
  openInterventionModal: (id: string) => void;

  studentDetailModalId: string | null;
  openStudentDetailModal: (id: string) => void;

  competitionDetailModalId: string | null;
  openCompetitionDetailModal: (id: string) => void;

  editCompetitionModalId: string | null;
  openEditCompetitionModal: (id: string) => void;

  deleteCompetitionModalId: string | null;
  openDeleteCompetitionModal: (id: string) => void;

  isAddCompetitionModalOpen: boolean;
  setIsAddCompetitionModalOpen: (open: boolean) => void;

  posterModalData: { url: string; title: string } | null;
  openPosterModal: (url: string, title: string) => void;

  closeAllModals: () => void;
}

const STORAGE_KEYS = {
  PROJECTS: 'tm_admin_projects_v3',
  STUDENTS: 'tm_admin_students_v3',
  COMPETITIONS: 'tm_admin_competitions_v3',
  SAW_WEIGHTS: 'tm_admin_saw_weights_v3',
  ACTIVITY_LOGS: 'tm_admin_activity_logs_v3',
};

const DEFAULT_SAW_WEIGHTS: SawWeights = {
  skill_match: 0.30,
  interest_match: 0.20,
  study_program_match: 0.15,
  availability: 0.15,
  experience: 0.10,
  gpa: 0.10,
};

const DEFAULT_STUDENTS: StudentProfile[] = [
  {
    id: 'student-1',
    nim: '220101001',
    name: 'Ahmad Fauzan',
    prodi: 'Teknik Informatika',
    cohort: 2022,
    gpa: 3.78,
    skills: ['Flutter', 'Dart', 'UI/UX', 'Git', 'Firebase'],
    interests: ['Mobile App', 'AI & Machine Learning', 'Healthcare'],
    availability: 'Tersedia',
    projectCount: 3,
    statusTeam: 'Ketua Tim',
    activeProjectId: 'proj-1',
    avatar: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
    email: 'ahmad.fauzan@student.ac.id',
    portfolioVerificationStatus: 'verified',
    portfolioItems: [
      {
        id: 'cert-1-1',
        title: 'Sertifikat Juara 1 Gemastik Pemrograman Aplikasi',
        imageUrl: 'https://images.unsplash.com/photo-1589330694653-dad6ef0140be?w=600',
        description: 'Juara 1 Pagelaran Mahasiswa Nasional Bidang TIK (Gemastik) divisi Pengembangan Aplikasi Perangkat Bergerak dengan implementasi Flutter & Clean Architecture.',
        link: 'https://github.com/dummy-fauzan/flutter-showcase',
        date: '2025-11-15',
        verificationStatus: 'verified',
        reviewerNotes: 'Portofolio lengkap dan telah divalidasi resmi oleh Dosen Pembimbing.',
        verifiedAt: '2025-11-20',
      },
      {
        id: 'cert-1-2',
        title: 'Sertifikat Google Associate Android Developer',
        imageUrl: 'https://images.unsplash.com/photo-1546410531-bb4caa6b424d?w=600',
        description: 'Sertifikasi kompetensi resmi tingkat internasional dalam merancang, membangun, dan menguji aplikasi mobile berstandar industri modern.',
        link: 'https://linkedin.com/in/dummy-ahmad-fauzan',
        date: '2025-08-20',
        verificationStatus: 'verified',
        reviewerNotes: 'Sertifikasi kompetensi Google terverifikasi valid.',
        verifiedAt: '2025-08-25',
      },
    ],
  },
  {
    id: 'student-2',
    nim: '220101045',
    name: 'Siti Nurhaliza',
    prodi: 'Sistem Informasi',
    cohort: 2022,
    gpa: 3.85,
    skills: ['System Analysis', 'Project Management', 'Agile', 'SQL', 'Figma'],
    interests: ['EdTech', 'FinTech', 'E-Commerce'],
    availability: 'Tersedia',
    projectCount: 2,
    statusTeam: 'Ketua Tim',
    activeProjectId: 'proj-2',
    avatar: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
    email: 'siti.nurhaliza@student.ac.id',
    portfolioVerificationStatus: 'verified',
    portfolioItems: [
      {
        id: 'cert-2-1',
        title: 'Sertifikat Professional Scrum Master I',
        imageUrl: 'https://images.unsplash.com/photo-1434030216411-0b793f4b4173?w=600',
        description: 'Sertifikasi keahlian dalam memimpin sprint Agile, menyusun product backlog, dan memfasilitasi kolaborasi tim lintas disiplin.',
        link: 'https://notion.so/dummy-siti/system-requirement-sample',
        date: '2025-09-10',
        verificationStatus: 'verified',
        reviewerNotes: 'Sertifikasi Scrum Master valid dan terverifikasi di Scrum.org.',
        verifiedAt: '2025-09-15',
      },
    ],
  },
  {
    id: 'student-3',
    nim: '220102012',
    name: 'Budi Santoso',
    prodi: 'Teknik Komputer',
    cohort: 2022,
    gpa: 3.65,
    skills: ['Node.js', 'Express', 'PostgreSQL', 'Docker', 'REST API'],
    interests: ['Backend Architecture', 'Cloud Infrastructure', 'DevOps'],
    availability: 'Tersedia',
    projectCount: 2,
    statusTeam: 'Belum Ada Tim',
    activeProjectId: null,
    avatar: 'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?w=150',
    email: 'budi.santoso@student.ac.id',
    portfolioVerificationStatus: 'pending',
    portfolioItems: [
      {
        id: 'cert-3-1',
        title: 'Sertifikat Backend Masterclass Laravel & Docker',
        imageUrl: 'https://images.unsplash.com/photo-1589330694653-dad6ef0140be?w=600',
        description: 'Pelatihan intensif arsitektur RESTful API high-performance, Redis caching, dan pipeline kontainerisasi Docker.',
        link: 'https://github.com/dummy-budi/laravel-rest-api',
        date: '2025-10-05',
        verificationStatus: 'pending',
        reviewerNotes: 'Menunggu review dari Dosen Koordinator PJBL.',
      },
    ],
  },
  {
    id: 'student-4',
    nim: '220103008',
    name: 'Dewi Anggraini',
    prodi: 'Desain Komunikasi Visual',
    cohort: 2022,
    gpa: 3.72,
    skills: ['UI/UX', 'Figma', 'Prototyping', 'Design System', 'Adobe Illustrator'],
    interests: ['Design System', 'Interaction Design', 'Product Research'],
    availability: 'Tersedia',
    projectCount: 4,
    statusTeam: 'Anggota Tim',
    activeProjectId: 'proj-2',
    avatar: 'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=150',
    email: 'dewi.anggraini@student.ac.id',
    portfolioVerificationStatus: 'revision',
    portfolioItems: [
      {
        id: 'cert-4-1',
        title: 'Sertifikat Juara 2 UI/UX National Design Challenge',
        imageUrl: 'https://images.unsplash.com/photo-1523240795612-9a054b0db644?w=600',
        description: 'Penghargaan perancangan antarmuka aplikasi edukasi ramah disabilitas berbasis pedoman aksesibilitas WCAG 2.1 level AA.',
        link: 'https://behance.net/dummy-dewi-ux',
        date: '2025-12-01',
        verificationStatus: 'revision',
        reviewerNotes: 'Tautan Figma memerlukan izin akses (permission denied). Mohon ubah pengaturan share link menjadi Anyone with the link can view.',
      },
    ],
  },
  {
    id: 'student-5',
    nim: '220101089',
    name: 'Reza Pratama',
    prodi: 'Teknik Informatika',
    cohort: 2022,
    gpa: 3.55,
    skills: ['Backend', 'Python', 'FastAPI', 'MongoDB', 'IoT'],
    interests: ['Smart City', 'Cyber Security', 'Robotics'],
    availability: 'Tersedia',
    projectCount: 2,
    statusTeam: 'Anggota Tim',
    activeProjectId: 'proj-1',
    avatar: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
    email: 'reza.pratama@student.ac.id',
    portfolioVerificationStatus: 'pending',
    portfolioItems: [
      {
        id: 'cert-5-1',
        title: 'Sertifikat Deep Learning & Computer Vision',
        imageUrl: 'https://images.unsplash.com/photo-1546410531-bb4caa6b424d?w=600',
        description: 'Sertifikasi perancangan model CNN dan transfer learning untuk klasifikasi citra real-time dengan TensorFlow.',
        link: 'https://github.com/dummy-reza/ai-waste-classifier',
        date: '2025-07-18',
        verificationStatus: 'pending',
        reviewerNotes: 'Menunggu review dokumen sertifikat oleh Dosen.',
      },
    ],
  },
  {
    id: 'student-6',
    nim: '220104015',
    name: 'Nabila Putri',
    prodi: 'Teknik Komputer',
    cohort: 2023,
    gpa: 3.42,
    skills: ['IoT', 'Arduino', 'ESP32', 'Embedded C', 'MQTT'],
    interests: ['Hardware Automation', 'Smart City', 'Green Tech'],
    availability: 'Tersedia',
    projectCount: 1,
    statusTeam: 'Belum Ada Tim',
    activeProjectId: null,
    avatar: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
    email: 'nabila.putri@student.ac.id',
    portfolioVerificationStatus: 'verified',
    portfolioItems: [
      {
        id: 'cert-6-1',
        title: 'Sertifikat Embedded Systems & IoT Engineering',
        imageUrl: 'https://images.unsplash.com/photo-1589330694653-dad6ef0140be?w=600',
        description: 'Sertifikasi perancangan modul sensor ESP32, komunikasi data MQTT/HTTP, dan integrasi dashboard telemetri.',
        link: 'https://github.com/dummy-nabila/esp32-sensors',
        date: '2025-08-30',
        verificationStatus: 'verified',
        reviewerNotes: 'Purwarupa IoT dan implementasi sensor ESP32 telah divalidasi.',
        verifiedAt: '2025-09-05',
      },
    ],
  },
  {
    id: 'student-7',
    nim: '220101099',
    name: 'Fajar Nugraha',
    prodi: 'Teknik Informatika',
    cohort: 2023,
    gpa: 3.60,
    skills: ['Machine Learning', 'Python', 'TensorFlow', 'Data Analyst'],
    interests: ['AI & Machine Learning', 'Computer Vision'],
    availability: 'Tersedia',
    projectCount: 1,
    statusTeam: 'Belum Ada Tim',
    activeProjectId: null,
    avatar: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
    email: 'fajar.nugraha@student.ac.id',
  },
  {
    id: 'student-8',
    nim: '220102044',
    name: 'Kevin Ardiansyah',
    prodi: 'Teknik Elektronika',
    cohort: 2022,
    gpa: 3.50,
    skills: ['Robotics', 'Computer Vision', 'PLC', 'Circuit Design'],
    interests: ['AgriTech', 'Drones', 'Robotics'],
    availability: 'Tersedia',
    projectCount: 2,
    statusTeam: 'Ketua Tim',
    activeProjectId: 'proj-5',
    avatar: 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=150',
    email: 'kevin.ardiansyah@student.ac.id',
  },
];

const DEFAULT_PROJECTS: ProjectItem[] = [
  {
    id: 'proj-1',
    title: 'Sistem Cerdas Pemilahan Sampah Berbasis IoT & Mobile',
    description: 'Mengembangkan perangkat pemilah sampah otomatis berbasis computer vision yang terhubung ke aplikasi mobile untuk monitoring volume tempat sampah kampus.',
    category: 'IoT & Lingkungan',
    ownerId: 'student-1',
    ownerName: 'Ahmad Fauzan',
    prodi: 'Teknik Informatika',
    posterUrl: null,
    memberSlots: 4,
    filledSlots: 2,
    deadline: '2026-11-30',
    status: 'open',
    urgency: 'high',
    targetPrograms: ['Teknik Komputer', 'Teknik Informatika', 'Desain Komunikasi Visual'],
    targetCohorts: [2022, 2023],
    criteriaWeights: DEFAULT_SAW_WEIGHTS,
    requiredSkills: ['IoT', 'Machine Learning', 'Computer Vision', 'Figma'],
    members: [
      { id: 'student-1', name: 'Ahmad Fauzan', role: 'Leader & Mobile' },
      { id: 'student-5', name: 'Reza Pratama', role: 'IoT & Embedded' },
    ],
  },
  {
    id: 'proj-2',
    title: 'Aplikasi Manajemen PJBL & Matching Tim Kampus',
    description: 'Solusi mobile terpadu bagi mahasiswa untuk membentuk tim proyek mata kuliah berbasis kecocokan kriteria kompetensi dan minat studi.',
    category: 'EdTech',
    ownerId: 'student-2',
    ownerName: 'Siti Nurhaliza',
    prodi: 'Sistem Informasi',
    posterUrl: 'https://images.unsplash.com/photo-1522071820081-009f0129c71c?w=800',
    memberSlots: 3,
    filledSlots: 3,
    deadline: '2026-12-15',
    status: 'approved',
    urgency: 'low',
    targetPrograms: ['Teknik Informatika', 'Sistem Informasi'],
    targetCohorts: [2022, 2023],
    criteriaWeights: DEFAULT_SAW_WEIGHTS,
    requiredSkills: ['UI/UX', 'Frontend', 'Backend'],
    members: [
      { id: 'student-2', name: 'Siti Nurhaliza', role: 'Product Manager' },
      { id: 'student-4', name: 'Dewi Anggraini', role: 'Frontend & UI/UX' },
      { id: 'student-5', name: 'Reza Pratama', role: 'Backend API' },
    ],
  },
  {
    id: 'proj-3',
    title: 'Platform Konseling & Kesehatan Mental Mahasiswa',
    description: 'Portal komunikasi privat dan asesmen awal stres akademik mahasiswa dengan panduan psikolog kampus serta tips mindfulness berkala.',
    category: 'Healthcare',
    ownerId: 'student-4',
    ownerName: 'Dewi Anggraini',
    prodi: 'Desain Komunikasi Visual',
    posterUrl: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=800',
    memberSlots: 3,
    filledSlots: 2,
    deadline: '2026-11-20',
    status: 'approved',
    urgency: 'medium',
    targetPrograms: ['Teknik Informatika', 'Sistem Informasi', 'Desain Komunikasi Visual'],
    targetCohorts: [2022, 2023],
    criteriaWeights: {
      skill_match: 0.25,
      interest_match: 0.20,
      study_program_match: 0.15,
      availability: 0.15,
      experience: 0.15,
      gpa: 0.10,
    },
    requiredSkills: ['Flutter', 'System Analysis', 'UI/UX'],
    members: [
      { id: 'student-4', name: 'Dewi Anggraini', role: 'UI/UX Lead' },
      { id: 'student-6', name: 'Nabila Putri', role: 'System Analyst' },
    ],
  },
  {
    id: 'proj-4',
    title: 'Marketplace Produk Inovasi Vokasi Kampus',
    description: 'Platform etalase digital terintegrasi untuk hilirisasi karya terapan dan inovasi produk mahasiswa vokasi ke UMKM mitra daerah.',
    category: 'E-Commerce',
    ownerId: 'student-3',
    ownerName: 'Budi Santoso',
    prodi: 'Teknik Komputer',
    posterUrl: null,
    memberSlots: 4,
    filledSlots: 4,
    deadline: '2026-10-25',
    status: 'completed',
    urgency: 'none',
    targetPrograms: ['Teknik Komputer', 'Teknik Informatika'],
    targetCohorts: [2022, 2023],
    criteriaWeights: DEFAULT_SAW_WEIGHTS,
    requiredSkills: ['Fullstack Web', 'Payment Gateway', 'SEO Marketing'],
    members: [
      { id: 'student-3', name: 'Budi Santoso', role: 'Lead Architect' },
    ],
  },
  {
    id: 'proj-5',
    title: 'AI Agritech: Deteksi Penyakit Daun Padi Drone Vision',
    description: 'Pengolahan citra multispektral udara dari drone untuk klasifikasi otomatis tingkat keparahan hawar daun padi pada lahan pertanian sawah.',
    category: 'AI & Robotics',
    ownerId: 'student-8',
    ownerName: 'Kevin Ardiansyah',
    prodi: 'Teknik Elektronika',
    posterUrl: 'https://images.unsplash.com/photo-1586771107445-d3ca888129ff?w=800',
    memberSlots: 4,
    filledSlots: 1,
    deadline: '2026-12-30',
    status: 'pending',
    urgency: 'high',
    targetPrograms: ['Teknik Elektronika', 'Teknik Informatika', 'Teknik Komputer'],
    targetCohorts: [2022, 2023],
    criteriaWeights: {
      skill_match: 0.35,
      interest_match: 0.20,
      study_program_match: 0.15,
      availability: 0.15,
      experience: 0.10,
      gpa: 0.05,
    },
    requiredSkills: ['Computer Vision', 'Drone Piloting', 'PyTorch', 'Circuit Design'],
    members: [
      { id: 'student-8', name: 'Kevin Ardiansyah', role: 'Hardware & Drone' },
    ],
  },
];

const DEFAULT_COMPETITIONS: CompetitionItem[] = [
  {
    id: 'comp-1',
    title: 'Gemastik XIX 2026',
    category: 'Software Development',
    organizer: 'Kemendikbudristek & Puspresnas',
    deadline: '2026-12-01',
    status: 'Aktif',
    targetTeams: 5,
    registeredTeams: 3,
    posterUrl: 'https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?w=800',
    guidebookUrl: 'https://puspresnas.kemdikbud.go.id/juknis-gemastik-2026.pdf',
    description: 'Pagelaran Mahasiswa Nasional Bidang TIK divisi Pengembangan Aplikasi Perangkat Bergerak dan Smart City.',
    registeredTeamsList: [
      { name: 'Tim IoT Vokasi (Proj-1)', leader: 'Ahmad Fauzan', prodi: 'Teknik Informatika' },
      { name: 'Tim EdTech Match (Proj-2)', leader: 'Siti Nurhaliza', prodi: 'Sistem Informasi' },
      { name: 'Tim AgriDrone (Proj-5)', leader: 'Kevin Ardiansyah', prodi: 'Teknik Elektronika' },
    ],
  },
  {
    id: 'comp-2',
    title: 'Hackathon Maritim Smart Harbor 2026',
    category: 'IoT & Smart City',
    organizer: 'Kemenhub & Pelindo Regional',
    deadline: '2026-11-28',
    status: 'Mendesak',
    targetTeams: 3,
    registeredTeams: 1,
    posterUrl: 'https://images.unsplash.com/photo-1518770660439-4636190af475?w=800',
    guidebookUrl: '#',
    description: 'Kompetisi perancangan sensor IoT telemetri kapal dan manajemen logistik pelabuhan berbasis cloud.',
    registeredTeamsList: [
      { name: 'Tim Telemetri Harbor', leader: 'Nabila Putri', prodi: 'Teknik Komputer' },
    ],
  },
  {
    id: 'comp-3',
    title: 'UX National Design Challenge 2026',
    category: 'UI/UX Design',
    organizer: 'Asosiasi Desainer Interaksi Indonesia (ADII)',
    deadline: '2026-12-20',
    status: 'Aktif',
    targetTeams: 4,
    registeredTeams: 2,
    posterUrl: 'https://images.unsplash.com/photo-1542744094-3a31f272c490?w=800',
    guidebookUrl: '#',
    description: 'Tantangan merancang antarmuka produk digital inklusif bagi penyandang disabilitas di sektor perbankan.',
    registeredTeamsList: [
      { name: 'Tim MindCare (Proj-3)', leader: 'Dewi Anggraini', prodi: 'Desain Komunikasi Visual' },
      { name: 'Tim Inklusif Design', leader: 'Siti Nurhaliza', prodi: 'Sistem Informasi' },
    ],
  },
  {
    id: 'comp-4',
    title: 'AI Innovation Summit Vokasi 2026',
    category: 'AI & Data Science',
    organizer: 'Forum Direktur Politeknik Se-Indonesia',
    deadline: '2027-01-15',
    status: 'Mendatang',
    targetTeams: 2,
    registeredTeams: 0,
    posterUrl: 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=800',
    guidebookUrl: '#',
    description: 'Ajang unjuk kebolehan aplikasi berbasis model LLM & kecerdasan buatan terapan untuk memajukan industri lokal.',
    registeredTeamsList: [],
  },
];

const DEFAULT_ACTIVITY_LOGS: ActivityLog[] = [
  { id: 'log-1', action: 'Proyek Baru', detail: 'Kevin Ardiansyah mendaftarkan "AI Agritech"', time: '10 menit yang lalu', type: 'info' },
  { id: 'log-2', action: 'Kandidat Bergabung', detail: 'Nabila Putri bergabung ke "Platform Konseling"', time: '1 jam yang lalu', type: 'success' },
  { id: 'log-3', action: 'Peringatan Tim', detail: 'Proyek "Sistem Cerdas Pemilahan Sampah" kekurangan 2 anggota menjelang deadline', time: '3 jam yang lalu', type: 'warning' },
  { id: 'log-4', action: 'Sinkronisasi SIAKAD', detail: 'Pembaruan data 8 mahasiswa aktif semester ganjil', time: 'Kemarin', type: 'info' },
];

const AdminContext = createContext<AdminContextType | undefined>(undefined);

export const AdminProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  // Auth state
  const [isAuthenticated, setIsAuthenticated] = useState<boolean>(() => {
    return sessionStorage.getItem('tm_auth_admin') === 'true';
  });
  const [currentUserEmail, setCurrentUserEmail] = useState<string>(() => {
    return sessionStorage.getItem('tm_admin_email') || 'admin.pjbl@kampus.ac.id';
  });

  // Ensure legacy localStorage persistent logins are cleaned up if no active session
  useEffect(() => {
    if (sessionStorage.getItem('tm_auth_admin') !== 'true') {
      localStorage.removeItem('tm_auth_admin');
      localStorage.removeItem('tm_admin_email');
    }
  }, []);

  const [activeTab, setActiveTab] = useState<AdminTab>('dashboard');
  const [globalSearch, setGlobalSearch] = useState('');
  const [toasts, setToasts] = useState<ToastItem[]>([]);

  // Modals state
  const [projectDetailModalId, setProjectDetailModalId] = useState<string | null>(null);
  const [deleteProjectModalId, setDeleteProjectModalId] = useState<string | null>(null);
  const [interventionModalProjectId, setInterventionModalProjectId] = useState<string | null>(null);
  const [studentDetailModalId, setStudentDetailModalId] = useState<string | null>(null);
  const [competitionDetailModalId, setCompetitionDetailModalId] = useState<string | null>(null);
  const [editCompetitionModalId, setEditCompetitionModalId] = useState<string | null>(null);
  const [deleteCompetitionModalId, setDeleteCompetitionModalId] = useState<string | null>(null);
  const [isAddCompetitionModalOpen, setIsAddCompetitionModalOpen] = useState(false);
  const [posterModalData, setPosterModalData] = useState<{ url: string; title: string } | null>(null);
  const [portfolioReviewModalData, setPortfolioReviewModalData] = useState<{
    studentId: string;
    studentName: string;
    item: PortfolioItem;
  } | null>(null);


  const [projects, setProjects] = useState<ProjectItem[]>([]);

  const [students, setStudents] = useState<StudentProfile[]>([]);

  // Mengambil data mahasiswa dari Laravel API
  useEffect(() => {
    const fetchStudents = async () => {
      try {
        const response = await fetch(`${API_URL}/mahasiswa`);

        if (!response.ok) {
          throw new Error('Gagal mengambil data mahasiswa');
        }

        const result = await response.json();

        if (result.success && Array.isArray(result.data)) {
          setStudents(result.data.map(mapApiStudent));
        }
      } catch (error) {
        console.error('Error mengambil data mahasiswa:', error);
      }
    };

    fetchStudents();
  }, []);

  // Mengambil data proyek dari Laravel API
  useEffect(() => {
    const fetchProjects = async () => {
      try {
        const response = await fetch(`${API_URL}/proyek`);

        if (!response.ok) {
          throw new Error('Gagal mengambil data proyek');
        }

        const result = await response.json();

        if (result.success && Array.isArray(result.data)) {
          setProjects(result.data.map(mapApiProject));
        }
      } catch (error) {
        console.error('Error mengambil data proyek:', error);
      }
    };

    fetchProjects();
  }, []);



  const [competitions, setCompetitions] = useState<CompetitionItem[]>(() => {
    const saved = localStorage.getItem(STORAGE_KEYS.COMPETITIONS);
    return saved ? JSON.parse(saved) : DEFAULT_COMPETITIONS;
  });

  const [sawWeights, setSawWeights] = useState<SawWeights>(() => {
    const saved = localStorage.getItem(STORAGE_KEYS.SAW_WEIGHTS);
    return saved ? JSON.parse(saved) : DEFAULT_SAW_WEIGHTS;
  });

  const [activityLogs, setActivityLogs] = useState<ActivityLog[]>(() => {
    const saved = localStorage.getItem(STORAGE_KEYS.ACTIVITY_LOGS);
    return saved ? JSON.parse(saved) : DEFAULT_ACTIVITY_LOGS;
  });

  useEffect(() => {
    localStorage.setItem(STORAGE_KEYS.PROJECTS, JSON.stringify(projects));
  }, [projects]);



  useEffect(() => {
    localStorage.setItem(STORAGE_KEYS.COMPETITIONS, JSON.stringify(competitions));
  }, [competitions]);

  useEffect(() => {
    localStorage.setItem(STORAGE_KEYS.SAW_WEIGHTS, JSON.stringify(sawWeights));
  }, [sawWeights]);

  useEffect(() => {
    localStorage.setItem(STORAGE_KEYS.ACTIVITY_LOGS, JSON.stringify(activityLogs));
  }, [activityLogs]);

  const showToast = (message: string, type: ToastItem['type'] = 'success') => {
    const id = Date.now().toString() + Math.random().toString(36).substring(2, 5);
    setToasts((prev) => [...prev, { id, message, type }]);
    setTimeout(() => {
      removeToast(id);
    }, 4000);
  };

  const removeToast = (id: string) => {
    setToasts((prev) => prev.filter((t) => t.id !== id));
  };

  const login = (email: string, _password?: string) => {
    const trimmed = email.trim().toLowerCase();
    const isStudent =
      trimmed.endsWith('@student.ac.id') ||
      trimmed.includes('@student') ||
      trimmed.startsWith('2201') ||
      trimmed.startsWith('2301');

    if (isStudent) {
      return {
        success: false,
        role: 'student' as const,
        message: 'Akun terdeteksi sebagai Akun Mahasiswa. Silakan masuk melalui Portal Mahasiswa (Port 5173).',
      };
    }

    setIsAuthenticated(true);
    setCurrentUserEmail(trimmed);
    sessionStorage.setItem('tm_auth_admin', 'true');
    sessionStorage.setItem('tm_admin_email', trimmed);
    localStorage.removeItem('tm_auth_admin');
    localStorage.removeItem('tm_admin_email');

    showToast('Selamat datang di Portal Tata Kelola PJBL Kampus!', 'success');
    return { success: true, role: 'admin' as const };
  };

  const logout = () => {
    setIsAuthenticated(false);
    sessionStorage.removeItem('tm_auth_admin');
    sessionStorage.removeItem('tm_admin_email');
    localStorage.removeItem('tm_auth_admin');
    localStorage.removeItem('tm_admin_email');
    showToast('Anda telah keluar dari Portal Admin.', 'info');
  };

  const addLog = (action: string, detail: string, type: ActivityLog['type'] = 'info') => {
    const newLog: ActivityLog = {
      id: 'log-' + Date.now(),
      action,
      detail,
      time: 'Baru saja',
      type,
    };
    setActivityLogs((prev) => [newLog, ...prev.slice(0, 19)]);
  };

  const updateProjectStatus = (projectId: string, newStatus: ProjectItem['status']) => {
    setProjects((prev) =>
      prev.map((p) => {
        if (p.id === projectId) {
          addLog('Status Proyek Diperbarui', `Proyek "${p.title}" diubah menjadi ${newStatus.toUpperCase()}`, 'success');
          return { ...p, status: newStatus };
        }
        return p;
      })
    );
    showToast(
      newStatus === 'approved'
        ? 'Proyek berhasil disetujui & dipublikasikan ke aplikasi mahasiswa'
        : `Status proyek diubah menjadi ${newStatus}`,
      newStatus === 'approved' ? 'success' : 'warning'
    );
  };

  const deleteProject = (projectId: string, reason = 'Pelanggaran Ketentuan Kampus') => {
    const projToDelete = projects.find((p) => p.id === projectId);
    if (!projToDelete) return;

    // Reset students who were in this project back to 'Belum Ada Tim'
    setStudents((prev) =>
      prev.map((s) => {
        if (s.activeProjectId === projectId) {
          return { ...s, activeProjectId: null, statusTeam: 'Belum Ada Tim' };
        }
        return s;
      })
    );

    setProjects((prev) => prev.filter((p) => p.id !== projectId));
    addLog('Proyek Di-Take Down', `Proyek "${projToDelete.title}" dihapus permanen. Alasan: ${reason}`, 'warning');
    showToast(`Proyek "${projToDelete.title}" berhasil di-take down permanen karena ${reason}`, 'warning');
  };

  const assignStudentToProject = (projectId: string, studentId: string, roleName?: string) => {
    const proj = projects.find((p) => p.id === projectId);
    const stud = students.find((s) => s.id === studentId);

    if (!proj || !stud) return false;

    if (!proj.members.some((m) => m.id === studentId)) {
      const assignedRole = roleName || (proj.requiredSkills.length > 0 ? proj.requiredSkills[0] : 'Anggota Tim');

      setProjects((prev) =>
        prev.map((p) => {
          if (p.id === projectId) {
            const updatedMembers = [...p.members, { id: stud.id, name: stud.name, role: assignedRole }];
            const updatedFilled = updatedMembers.length;
            return {
              ...p,
              members: updatedMembers,
              filledSlots: updatedFilled,
              urgency: updatedFilled >= p.memberSlots ? 'none' : p.urgency,
            };
          }
          return p;
        })
      );

      setStudents((prev) =>
        prev.map((s) => {
          if (s.id === studentId) {
            return { ...s, statusTeam: 'Anggota Tim', activeProjectId: projectId };
          }
          return s;
        })
      );

      addLog('Intervensi Tim Sukses', `Dosen memasangkan ${stud.name} (${assignedRole}) ke proyek "${proj.title}"`, 'success');
      showToast(`Mahasiswa ${stud.name} berhasil dipasangkan ke dalam proyek!`, 'success');
      return true;
    }
    return false;
  };

  const addCompetition = (compData: Omit<CompetitionItem, 'id' | 'registeredTeams' | 'registeredTeamsList'>) => {
    const newComp: CompetitionItem = {
      ...compData,
      id: 'comp-' + Date.now(),
      registeredTeams: 0,
      registeredTeamsList: [],
    };
    setCompetitions((prev) => [newComp, ...prev]);
    addLog('Katalog Lomba Ditambah', `Lomba "${compData.title}" berhasil dipublikasikan ke mahasiswa`, 'success');
    showToast('Kompetisi baru berhasil dipublikasikan!', 'success');
  };

  const updateCompetition = (id: string, updated: Partial<CompetitionItem>) => {
    setCompetitions((prev) =>
      prev.map((c) => {
        if (c.id === id) {
          const res = { ...c, ...updated };
          addLog('Lomba Diperbarui', `Informasi kompetisi "${res.title}" berhasil diperbarui`, 'info');
          return res;
        }
        return c;
      })
    );
    showToast('Kompetisi berhasil diperbarui!', 'success');
  };

  const deleteCompetition = (id: string) => {
    const compToDelete = competitions.find((c) => c.id === id);
    setCompetitions((prev) => prev.filter((c) => c.id !== id));
    if (compToDelete) {
      addLog('Lomba Dihapus', `Kompetisi "${compToDelete.title}" telah dihapus dari katalog`, 'warning');
    }
    showToast('Kompetisi berhasil dihapus dari katalog', 'warning');
  };

  const saveSawWeights = (newWeights: SawWeights) => {
    setSawWeights(newWeights);
    addLog('Bobot SPK SAW Diperbarui', 'Konfigurasi 6 kriteria algoritma pencocokan disimpan', 'info');
    showToast('Konfigurasi bobot SAW berhasil disimpan!', 'success');
  };

  // Exact SAW Calculation Engine replicate
  const calculateSawRanking = (projectId: string, customWeights: SawWeights | null = null): SawRankResult[] => {
    const weights = customWeights || sawWeights;
    const targetProject = projects.find((p) => p.id === projectId) || projects[0];
    if (!targetProject) return [];

    // 1. Build Decision Matrix for Candidates
    const candidates = students.map((student) => {
      // C1: Skill Match (0 - 1)
      const matchedSkills = student.skills.filter((s) => targetProject.requiredSkills.includes(s)).length;
      const c1 = targetProject.requiredSkills.length > 0 ? matchedSkills / targetProject.requiredSkills.length : 0.5;

      // C2: Interest Match (0 - 1)
      const c2 = student.interests.some(
        (i) =>
          i.toLowerCase().includes(targetProject.category.toLowerCase()) ||
          targetProject.category.toLowerCase().includes(i.toLowerCase())
      )
        ? 1.0
        : 0.4;

      // C3: Study Program Match (0 - 1)
      const c3 = student.prodi === targetProject.prodi ? 1.0 : 0.7;

      // C4: Availability (0 - 1)
      const c4 = student.statusTeam === 'Belum Ada Tim' ? 1.0 : student.availability === 'Tersedia' ? 0.6 : 0.2;

      // C5: Experience / Portfolio Verification
      let c5Bonus = 0;
      if (student.portfolioVerificationStatus === 'verified') c5Bonus = 0.35;
      else if (student.portfolioVerificationStatus === 'pending') c5Bonus = 0.15;
      const c5 = Math.min(1.0, (Math.min(student.projectCount, 5) / 5) * 0.7 + c5Bonus);

      // C6: GPA (Normalized to 4.0)
      const c6 = student.gpa / 4.0;

      return {
        student,
        raw: { c1, c2, c3, c4, c5, c6 },
      };
    });

    // 2. Normalization Step (All 6 are Benefit Criteria: r_ij = x_ij / max(x_j))
    const maxVals = {
      c1: Math.max(...candidates.map((c) => c.raw.c1), 0.01),
      c2: Math.max(...candidates.map((c) => c.raw.c2), 0.01),
      c3: Math.max(...candidates.map((c) => c.raw.c3), 0.01),
      c4: Math.max(...candidates.map((c) => c.raw.c4), 0.01),
      c5: Math.max(...candidates.map((c) => c.raw.c5), 0.01),
      c6: Math.max(...candidates.map((c) => c.raw.c6), 0.01),
    };

    // 3. Weight Multiplication & Ranking (V_i = sum(w_j * r_ij))
    const rankedResults: SawRankResult[] = candidates.map((item) => {
      const r = {
        c1: item.raw.c1 / maxVals.c1,
        c2: item.raw.c2 / maxVals.c2,
        c3: item.raw.c3 / maxVals.c3,
        c4: item.raw.c4 / maxVals.c4,
        c5: item.raw.c5 / maxVals.c5,
        c6: item.raw.c6 / maxVals.c6,
      };

      const finalScore =
        r.c1 * weights.skill_match +
        r.c2 * weights.interest_match +
        r.c3 * weights.study_program_match +
        r.c4 * weights.availability +
        r.c5 * weights.experience +
        r.c6 * weights.gpa;

      return {
        student: item.student,
        normalized: r,
        score: Math.round(finalScore * 1000) / 1000,
        scorePercent: Math.round(finalScore * 100),
      };
    });

    rankedResults.sort((a, b) => b.score - a.score);
    return rankedResults;
  };

  const simulateSiakadSync = () => {
    showToast('Menghubungkan ke API SIAKAD Kampus...', 'info');
    setTimeout(() => {
      showToast('Sinkronisasi Berhasil: 8 Mahasiswa & Riwayat KRS Terkini Diperbarui!', 'success');
      addLog('Sinkronisasi SIAKAD', 'Pembaruan data 8 mahasiswa aktif semester ganjil', 'info');
    }, 1200);
  };

  const resetData = () => {
    localStorage.removeItem(STORAGE_KEYS.PROJECTS);

    localStorage.removeItem(STORAGE_KEYS.COMPETITIONS);
    localStorage.removeItem(STORAGE_KEYS.SAW_WEIGHTS);
    localStorage.removeItem(STORAGE_KEYS.ACTIVITY_LOGS);

    setProjects(DEFAULT_PROJECTS);

    setCompetitions(DEFAULT_COMPETITIONS);
    setSawWeights(DEFAULT_SAW_WEIGHTS);
    setActivityLogs(DEFAULT_ACTIVITY_LOGS);

    showToast('Seluruh data mock berhasil di-reset ke nilai default!', 'info');
  };

  const exportCsvReport = () => {
    let csv = 'No,Judul Proyek,Kategori,Ketua Tim,Program Studi,Kuota Terisi,Kapasitas,Status,Batas Waktu\n';
    projects.forEach((p, i) => {
      csv += `"${i + 1}","${p.title.replace(/"/g, '""')}","${p.category}","${p.ownerName}","${p.prodi}","${p.filledSlots}","${p.memberSlots}","${p.status}","${p.deadline}"\n`;
    });

    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.setAttribute('href', url);
    link.setAttribute('download', `Laporan_PJBL_TeamMatch_${new Date().toISOString().slice(0, 10)}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);

    showToast('Laporan CSV berhasil diunduh!', 'success');
  };

  const openPortfolioReviewModal = (studentId: string, studentName: string, item: PortfolioItem) => {
    setPortfolioReviewModalData({ studentId, studentName, item });
  };

  const closePortfolioReviewModal = () => {
    setPortfolioReviewModalData(null);
  };

  const verifyStudentPortfolio = async (studentId: string, portfolioId: string) => {
    try {
      const response = await fetch(`${API_URL}/admin/portofolio/verify`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: JSON.stringify({
          student_id: studentId,
          portfolio_id: portfolioId,
          status: 'terverifikasi',
          reviewer_notes: 'Portofolio telah disetujui (ACC) dan divalidasi resmi oleh Administrator PJBL.',
        }),
      });

      if (!response.ok) {
        const errJson = await response.json().catch(() => ({}));
        throw new Error(errJson.message || 'Gagal memverifikasi portofolio ke backend');
      }

      setStudents((prev) =>
        prev.map((student) => {
          if (student.id !== studentId) return student;
          const currentItems = student.portfolioItems || [];
          const updatedItems = currentItems.map((p) =>
            p.id === portfolioId
              ? {
                ...p,
                verificationStatus: 'verified' as const,
                reviewerNotes: 'Portofolio telah disetujui (ACC) dan divalidasi resmi oleh Administrator PJBL.',
                verifiedAt: new Date().toISOString(),
              }
              : p
          );
          const hasOtherPending = updatedItems.some((i) => i.verificationStatus === 'pending');
          const hasRevision = updatedItems.some((i) => i.verificationStatus === 'revision');
          return {
            ...student,
            portfolioItems: updatedItems,
            portfolioVerificationStatus: hasOtherPending
              ? ('pending' as const)
              : hasRevision
              ? ('revision' as const)
              : ('verified' as const),
          };
        })
      );
      addLog('Verifikasi Portofolio', `Menyetujui portofolio karya mahasiswa (${studentId})`, 'success');
      showToast('Portofolio mahasiswa berhasil diverifikasi (ACC)!', 'success');
      closePortfolioReviewModal();
    } catch (err: any) {
      console.error('Error verifying portfolio:', err);
      showToast(err.message || 'Gagal menyimpan verifikasi portofolio ke server.', 'error');
    }
  };

  const requestStudentPortfolioRevision = async (studentId: string, portfolioId: string, notes: string) => {
    if (!notes || !notes.trim()) {
      showToast('Alasan revisi wajib diisi oleh Admin.', 'error');
      return;
    }

    try {
      const response = await fetch(`${API_URL}/admin/portofolio/verify`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: JSON.stringify({
          student_id: studentId,
          portfolio_id: portfolioId,
          status: 'revisi',
          reviewer_notes: notes.trim(),
        }),
      });

      if (!response.ok) {
        const errJson = await response.json().catch(() => ({}));
        throw new Error(errJson.message || 'Gagal mengirim revisi portofolio ke backend');
      }

      setStudents((prev) =>
        prev.map((student) => {
          if (student.id !== studentId) return student;
          const currentItems = student.portfolioItems || [];
          const updatedItems = currentItems.map((p) =>
            p.id === portfolioId
              ? {
                ...p,
                verificationStatus: 'revision' as const,
                reviewerNotes: notes.trim(),
                verifiedAt: new Date().toISOString(),
              }
              : p
          );
          return {
            ...student,
            portfolioItems: updatedItems,
            portfolioVerificationStatus: 'revision' as const,
          };
        })
      );
      addLog('Revisi Portofolio', `Meminta revisi portofolio mahasiswa (${studentId}): ${notes}`, 'warning');
      showToast('Permintaan revisi portofolio telah dikirimkan ke mahasiswa.', 'info');
      closePortfolioReviewModal();
    } catch (err: any) {
      console.error('Error requesting portfolio revision:', err);
      showToast(err.message || 'Gagal menyimpan permintaan revisi ke server.', 'error');
    }
  };

  const closeAllModals = () => {
    setProjectDetailModalId(null);
    setDeleteProjectModalId(null);
    setInterventionModalProjectId(null);
    setStudentDetailModalId(null);
    setCompetitionDetailModalId(null);
    setEditCompetitionModalId(null);
    setDeleteCompetitionModalId(null);
    setIsAddCompetitionModalOpen(false);
    setPosterModalData(null);
    setPortfolioReviewModalData(null);
  };

  return (
    <AdminContext.Provider
      value={{
        isAuthenticated,
        currentUserEmail,
        login,
        logout,
        activeTab,
        setActiveTab,
        globalSearch,
        setGlobalSearch,
        projects,
        students,
        competitions,
        sawWeights,
        activityLogs,
        toasts,
        showToast,
        removeToast,
        updateProjectStatus,
        deleteProject,
        assignStudentToProject,
        addCompetition,
        updateCompetition,
        deleteCompetition,
        saveSawWeights,
        calculateSawRanking,
        simulateSiakadSync,
        resetData,
        exportCsvReport,
        projectDetailModalId,
        openProjectDetailModal: (id: string) => setProjectDetailModalId(id),
        deleteProjectModalId,
        openDeleteProjectModal: (id: string) => setDeleteProjectModalId(id),
        interventionModalProjectId,
        openInterventionModal: (id: string) => setInterventionModalProjectId(id),
        studentDetailModalId,
        openStudentDetailModal: (id: string) => setStudentDetailModalId(id),
        competitionDetailModalId,
        openCompetitionDetailModal: (id: string) => setCompetitionDetailModalId(id),
        editCompetitionModalId,
        openEditCompetitionModal: (id: string) => setEditCompetitionModalId(id),
        deleteCompetitionModalId,
        openDeleteCompetitionModal: (id: string) => setDeleteCompetitionModalId(id),
        isAddCompetitionModalOpen,
        setIsAddCompetitionModalOpen,
        posterModalData,
        openPosterModal: (url: string, title: string) => setPosterModalData({ url, title }),
        portfolioReviewModalData,
        openPortfolioReviewModal,
        closePortfolioReviewModal,
        verifyStudentPortfolio,
        requestStudentPortfolioRevision,
        closeAllModals,
      }}
    >
      {children}
    </AdminContext.Provider>
  );
};

export const useAdmin = () => {
  const context = useContext(AdminContext);
  if (!context) {
    throw new Error('useAdmin must be used within an AdminProvider');
  }
  return context;
};
