export type AdminTab =
  | 'dashboard'
  | 'portfolio-verification'
  | 'projects'
  | 'students'
  | 'competitions'
  | 'saw'
  | 'reports';

export interface ProjectMember {
  id: string;
  name: string;
  role: string;
}

export interface PortfolioItem {
  id: string;
  title: string;
  imageUrl?: string;
  fileUrl?: string;
  description: string;
  link?: string;
  date?: string;
  verificationStatus?: 'unsubmitted' | 'pending' | 'verified' | 'revision';
  reviewerNotes?: string;
  verifiedAt?: string;
}

export interface StudentProfile {
  id: string;
  nim: string;
  name: string;
  prodi: string;
  cohort: number;
  gpa: number;
  skills: string[];
  interests: string[];
  availability: 'Tersedia' | 'Sibuk' | 'Terbatas';
  projectCount: number;
  statusTeam: 'Ketua Tim' | 'Anggota Tim' | 'Belum Ada Tim';
  activeProjectId: string | null;
  activeProjectName?: string | null;
  avatar: string;
  bio?: string;
  email: string;
  portfolioItems?: PortfolioItem[];
  portfolioVerificationStatus?: 'unsubmitted' | 'pending' | 'verified' | 'revision';
}

export interface SawWeights {
  skill_match: number;
  interest_match: number;
  study_program_match: number;
  availability: number;
  experience: number;
  gpa: number;
}

export interface ProjectItem {
  id: string;
  title: string;
  description: string;
  category: string;
  ownerId: string;
  ownerName: string;
  prodi: string;
  posterUrl: string | null;
  memberSlots: number;
  filledSlots: number;
  deadline: string;
  status: 'open' | 'pending' | 'approved' | 'rejected' | 'completed';
  urgency: 'high' | 'medium' | 'low' | 'none';
  targetPrograms: string[];
  targetCohorts: number[];
  criteriaWeights: SawWeights;
  requiredSkills: string[];
  members: ProjectMember[];
}

export interface CompetitionTeam {
  name: string;
  leader: string;
  prodi: string;
}

export interface CompetitionItem {
  id: string;
  title: string;
  category: string;
  organizer: string;
  deadline: string;
  status: 'Aktif' | 'Mendesak' | 'Mendatang';
  targetTeams: number;
  registeredTeams: number;
  posterUrl: string;
  guidebookUrl: string;
  description: string;
  registeredTeamsList: CompetitionTeam[];
}

export interface ActivityLog {
  id: string;
  action: string;
  detail: string;
  time: string;
  type: 'info' | 'success' | 'warning';
}

export interface SawRankResult {
  student: StudentProfile;
  normalized: {
    c1: number;
    c2: number;
    c3: number;
    c4: number;
    c5: number;
    c6: number;
  };
  score: number;
  scorePercent: number;
}

export interface ToastItem {
  id: string;
  message: string;
  type: 'success' | 'warning' | 'error' | 'info';
}
