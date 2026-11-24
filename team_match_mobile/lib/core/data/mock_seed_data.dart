import '../../features/auth/domain/models/user_account.dart';
import '../../features/chat/domain/models/conversation.dart';
import '../../features/chat/domain/models/message.dart';
import '../../features/profile/domain/models/student_profile.dart';
import '../../features/projects/domain/models/join_request.dart';
import '../../features/projects/domain/models/project.dart';
import '../../features/settings/domain/models/notification_mock.dart';

class MockSeedData {
  MockSeedData._();

  static List<UserAccount> get seedUsers => [
    UserAccount(
      id: 'user-1',
      email: 'ahmad.fauzan@student.ac.id',
      studentProfileId: 'student-1',
      role: 'student',
      createdAt: DateTime(2026, 1, 10),
    ),
    UserAccount(
      id: 'user-2',
      email: 'siti.nurhaliza@student.ac.id',
      studentProfileId: 'student-2',
      role: 'student',
      createdAt: DateTime(2026, 1, 11),
    ),
    UserAccount(
      id: 'user-3',
      email: 'budi.santoso@student.ac.id',
      studentProfileId: 'student-3',
      role: 'student',
      createdAt: DateTime(2026, 1, 12),
    ),
    UserAccount(
      id: 'user-4',
      email: 'dewi.anggraini@student.ac.id',
      studentProfileId: 'student-4',
      role: 'student',
      createdAt: DateTime(2026, 1, 15),
    ),
    UserAccount(
      id: 'user-5',
      email: 'reza.pratama@student.ac.id',
      studentProfileId: 'student-5',
      role: 'student',
      createdAt: DateTime(2026, 1, 18),
    ),
    UserAccount(
      id: 'user-6',
      email: 'nabila.putri@student.ac.id',
      studentProfileId: 'student-6',
      role: 'student',
      createdAt: DateTime(2026, 1, 20),
    ),
  ];

  static List<StudentProfile> get seedProfiles => [
    StudentProfile(
      id: 'student-1',
      fullName: 'Ahmad Fauzan',
      studentNumberMock: '220101001',
      studyProgram: 'Teknik Informatika',
      cohortYear: 2022,
      bio:
          'Tertarik pada pengembangan aplikasi mobile Flutter, integrasi algoritma SPK, dan arsitektur clean code. Senang bekerja dalam tim dinamis.',
      skills: ['Flutter', 'Dart', 'UI/UX', 'Git', 'Firebase'],
      interests: ['Mobile App', 'AI & Machine Learning', 'Healthcare'],
      portfolioLinks: [
        'https://github.com/dummy-fauzan/flutter-showcase',
        'https://linkedin.com/in/dummy-ahmad-fauzan',
      ],
      portfolioItems: const [],
      availability: 'Tersedia',
      projectCount: 3,
      gpa: 3.78,
      createdAt: DateTime(2026, 1, 10),
      updatedAt: DateTime(2026, 1, 10),
    ),
    StudentProfile(
      id: 'student-2',
      fullName: 'Siti Nurhaliza',
      studentNumberMock: '220101045',
      studyProgram: 'Sistem Informasi',
      cohortYear: 2022,
      bio:
          'Spesialis analisis kebutuhan sistem, pemodelan proses bisnis, Scrum/Agile, dan product management untuk PJBL kampus.',
      skills: [
        'System Analysis',
        'Project Management',
        'Agile',
        'SQL',
        'Figma',
      ],
      interests: ['EdTech', 'FinTech', 'E-Commerce'],
      portfolioLinks: [
        'https://notion.so/dummy-siti/system-requirement-sample',
      ],
      portfolioItems: const [],
      availability: 'Tersedia',
      projectCount: 2,
      gpa: 3.92,
      createdAt: DateTime(2026, 1, 11),
      updatedAt: DateTime(2026, 1, 11),
    ),
    StudentProfile(
      id: 'student-3',
      fullName: 'Budi Santoso',
      studentNumberMock: '220102012',
      studyProgram: 'Teknik Informatika',
      cohortYear: 2022,
      bio:
          'Fokus backend engineering dengan Laravel, MySQL, REST API, Docker, dan optimasi query database. Berpengalaman menghubungkan API ke mobile.',
      skills: ['Laravel', 'PHP', 'MySQL', 'REST API', 'Docker'],
      interests: ['Backend Development', 'IoT Platform', 'Cloud Computing'],
      portfolioLinks: ['https://github.com/dummy-budi/laravel-rest-api'],
      portfolioItems: const [],
      availability: 'Tersedia',
      projectCount: 4,
      gpa: 3.65,
      createdAt: DateTime(2026, 1, 12),
      updatedAt: DateTime(2026, 1, 12),
    ),
    StudentProfile(
      id: 'student-4',
      fullName: 'Dewi Anggraini',
      studentNumberMock: '220103008',
      studyProgram: 'Desain Komunikasi Visual',
      cohortYear: 2023,
      bio:
          'Desainer UI/UX berorientasi pengguna, handal membuat design system, wireframe, micro-interaction, dan visual asset modern.',
      skills: [
        'Figma',
        'UI/UX',
        'Adobe Illustrator',
        'Prototyping',
        'Design System',
      ],
      interests: ['Design System', 'EdTech', 'Creative Branding'],
      portfolioLinks: ['https://behance.net/dummy-dewi-ux'],
      portfolioItems: const [],
      availability: 'Tersedia',
      projectCount: 2,
      gpa: 3.84,
      createdAt: DateTime(2026, 1, 15),
      updatedAt: DateTime(2026, 1, 15),
    ),
    StudentProfile(
      id: 'student-5',
      fullName: 'Reza Pratama',
      studentNumberMock: '220101089',
      studyProgram: 'Teknik Informatika',
      cohortYear: 2022,
      bio:
          'Pengembang AI & Computer Vision dengan Python dan TensorFlow. Sedang mengeksplorasi edge computing dan klasifikasi gambar.',
      skills: ['Python', 'Machine Learning', 'TensorFlow', 'Computer Vision'],
      interests: ['Artificial Intelligence', 'Smart City', 'Robotics'],
      portfolioLinks: ['https://github.com/dummy-reza/ai-waste-classifier'],
      portfolioItems: const [],
      availability: 'Sibuk',
      projectCount: 3,
      gpa: 3.50,
      createdAt: DateTime(2026, 1, 18),
      updatedAt: DateTime(2026, 1, 18),
    ),
    StudentProfile(
      id: 'student-6',
      fullName: 'Nabila Putri',
      studentNumberMock: '220104015',
      studyProgram: 'Teknik Komputer',
      cohortYear: 2023,
      bio:
          'Antusias teknologi mikrokontroler, ESP32, integrasi sensor IoT, dan protokol MQTT. Berpengalaman merakit purwarupa perangkat keras cerdas.',
      skills: ['IoT', 'Arduino', 'ESP32', 'Embedded C', 'MQTT'],
      interests: ['Hardware Automation', 'Smart City', 'Green Tech'],
      portfolioLinks: ['https://github.com/dummy-nabila/esp32-sensors'],
      portfolioItems: const [],
      availability: 'Tersedia',
      projectCount: 1,
      gpa: 3.42,
      createdAt: DateTime(2026, 1, 20),
      updatedAt: DateTime(2026, 1, 20),
    ),
  ];

  static List<Project> get seedProjects => [
    Project(
      id: 'proj-1',
      ownerId: 'student-1',
      title: 'Sistem Cerdas Pemilahan Sampah Berbasis IoT & Mobile',
      description:
          'Mengembangkan perangkat pemilah sampah otomatis berbasis computer vision yang terhubung ke aplikasi mobile untuk monitoring volume tempat sampah kampus.',
      category: 'IoT & Lingkungan',
      requiredSkills: ['IoT', 'Machine Learning', 'Computer Vision', 'Figma'],
      targetPrograms: [
        'Teknik Komputer',
        'Teknik Informatika',
        'Desain Komunikasi Visual',
      ],
      targetCohorts: [2022, 2023],
      memberSlots: 4,
      filledSlots: 1,
      deadline: DateTime(2026, 11, 30),
      status: ProjectStatus.open,
      criteriaWeights: const {
        'skill_match': 0.30,
        'interest_match': 0.20,
        'study_program_match': 0.15,
        'availability': 0.15,
        'experience': 0.10,
        'gpa': 0.10,
      },
      skillSlots: const {
        'IoT': 1,
        'Machine Learning': 1,
        'Computer Vision': 1,
        'Figma': 1,
      },
      members: [
        ProjectMember(
          studentId: 'student-5',
          role: 'IoT',
          studentName: 'Reza Pratama',
          joinedAt: DateTime(2026, 2, 2),
        ),
      ],
      createdAt: DateTime(2026, 2, 1),
      updatedAt: DateTime(2026, 2, 1),
    ),
    Project(
      id: 'proj-2',
      ownerId: 'student-2',
      title: 'Aplikasi Manajemen PJBL & Matching Tim Kampus',
      description:
          'Solusi mobile terpadu bagi mahasiswa untuk membentuk tim proyek mata kuliah berbasis kecocokan kriteria kompetensi dan minat studi.',
      category: 'EdTech',
      posterUrl:
          'https://images.unsplash.com/photo-1522071820081-009f0129c71c?w=800',
      requiredSkills: ['UI/UX', 'Frontend', 'Backend'],
      targetPrograms: ['Teknik Informatika', 'Sistem Informasi'],
      targetCohorts: [2022, 2023],
      memberSlots: 3,
      filledSlots: 2,
      deadline: DateTime(2026, 12, 15),
      status: ProjectStatus.open,
      criteriaWeights: const {
        'skill_match': 0.30,
        'interest_match': 0.20,
        'study_program_match': 0.15,
        'availability': 0.15,
        'experience': 0.10,
        'gpa': 0.10,
      },
      skillSlots: const {'UI/UX': 1, 'Frontend': 1, 'Backend': 1},
      members: [
        ProjectMember(
          studentId: 'student-4',
          role: 'Frontend',
          studentName: 'Dewi Anggraini',
          joinedAt: DateTime(2026, 2, 6),
        ),
        ProjectMember(
          studentId: 'student-5',
          role: 'Backend',
          studentName: 'Reza Pratama',
          joinedAt: DateTime(2026, 2, 7),
        ),
      ],
      createdAt: DateTime(2026, 2, 5),
      updatedAt: DateTime(2026, 2, 5),
    ),
    Project(
      id: 'proj-3',
      ownerId: 'student-4',
      title: 'Platform Konseling & Kesehatan Mental Mahasiswa',
      description:
          'Portal komunikasi privat dan asesmen awal stres akademik mahasiswa dengan panduan psikolog kampus serta tips mindfulness berkala.',
      category: 'Healthcare',
      posterUrl:
          'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=800',
      requiredSkills: ['Flutter', 'System Analysis', 'UI/UX'],
      targetPrograms: [
        'Teknik Informatika',
        'Sistem Informasi',
        'Desain Komunikasi Visual',
      ],
      targetCohorts: [2022, 2023],
      memberSlots: 3,
      filledSlots: 2,
      deadline: DateTime(2026, 11, 20),
      status: ProjectStatus.open,
      criteriaWeights: const {
        'skill_match': 0.25,
        'interest_match': 0.20,
        'study_program_match': 0.15,
        'availability': 0.15,
        'experience': 0.15,
        'gpa': 0.10,
      },
      skillSlots: const {'Flutter': 1, 'System Analysis': 1, 'UI/UX': 1},
      members: [
        ProjectMember(
          studentId: 'student-6',
          role: 'System Analysis',
          studentName: 'Nabila Putri',
          joinedAt: DateTime(2026, 2, 10),
        ),
        ProjectMember(
          studentId: 'student-1',
          role: 'Flutter',
          studentName: 'Ahmad Fauzan',
          joinedAt: DateTime(2026, 2, 12),
        ),
      ],
      createdAt: DateTime(2026, 2, 8),
      updatedAt: DateTime(2026, 2, 8),
    ),
    Project(
      id: 'proj-4',
      ownerId: 'student-3',
      title: 'Lomba KTI GEMASTIK: Analisis Presensi AI Kampus',
      description:
          'Pencarian tim lomba karya tulis ilmiah dan prototipe AI presensi wajah cerdas. Mengutamakan rekam jejak akademik/IPK tinggi dan riset terstruktur.',
      category: 'Artificial Intelligence',
      requiredSkills: [
        'Python',
        'Machine Learning',
        'Laravel',
        'Computer Vision',
      ],
      targetPrograms: ['Teknik Informatika'],
      targetCohorts: [2022],
      memberSlots: 2,
      filledSlots: 1,
      deadline: DateTime(2026, 10, 31),
      status: ProjectStatus.open,
      // Prioritas Fokus Akademik / IPK sesuai kebutuhan lomba!
      criteriaWeights: const {
        'gpa': 0.35,
        'skill_match': 0.25,
        'interest_match': 0.15,
        'study_program_match': 0.10,
        'experience': 0.10,
        'availability': 0.05,
      },
      createdAt: DateTime(2026, 2, 10),
      updatedAt: DateTime(2026, 2, 10),
    ),
  ];

  static List<JoinRequest> get seedJoinRequests => [
    JoinRequest(
      id: 'req-1',
      projectId: 'proj-1',
      studentId: 'student-3',
      roleApplied: 'Backend & IoT Engineer',
      message:
          'Halo Fauzan, saya tertarik membantu integrasi API dan komunikasi data MQTT dari sensor IoT ke server backend.',
      status: JoinRequestStatus.pending,
      createdAt: DateTime(2026, 2, 12, 10, 30),
    ),
    JoinRequest(
      id: 'req-2',
      projectId: 'proj-2',
      studentId: 'student-1',
      roleApplied: 'Flutter Mobile Developer',
      message:
          'Halo Siti, saya siap berkontribusi pada pengembangan aplikasi frontend Flutter dan implementasi SPK.',
      status: JoinRequestStatus.accepted,
      createdAt: DateTime(2026, 2, 13, 14, 15),
    ),
    JoinRequest(
      id: 'req-3',
      projectId: 'proj-1',
      studentId: 'student-6',
      roleApplied: 'Embedded System Specialist',
      message:
          'Saya memiliki pengalaman langsung pemrograman ESP32 dan modul sensor ultrasonik untuk pemilah sampah.',
      status: JoinRequestStatus.pending,
      createdAt: DateTime(2026, 2, 14, 09, 00),
    ),
    JoinRequest(
      id: 'req-4',
      projectId: 'proj-3',
      studentId: 'student-1',
      roleApplied: 'Mobile UI/UX Designer',
      message:
          'Halo Budi, saya ingin berkontribusi merancang wireframe dan prototyping UI untuk platform riset ini.',
      status: JoinRequestStatus.rejected,
      responseNote:
          'Mohon maaf kuota posisi UI/UX Designer sudah terpenuhi oleh mahasiswa lain.',
      createdAt: DateTime(2026, 2, 10, 11, 20),
    ),
  ];

  static List<Conversation> get seedConversations => [
    Conversation(
      id: 'conv-group-1',
      participantIds: ['student-1', 'student-2', 'student-3'],
      isGroup: true,
      groupName: 'Tim - Sistem Cerdas Pemilahan Sampah',
      lastMessage: Message(
        id: 'msg-group-1',
        conversationId: 'conv-group-1',
        senderId: 'student-2',
        body:
            'Halo rekan tim, progres modul IoT dan API Flutter sudah siap kita uji bersama sore ini.',
        sentAt: DateTime(2026, 2, 14, 17, 30),
        localStatus: MessageStatus.sent,
      ),
      updatedAt: DateTime(2026, 2, 14, 17, 30),
      unreadCount: 1,
    ),
    Conversation(
      id: 'conv-1',
      participantIds: ['student-1', 'student-2'],
      lastMessage: Message(
        id: 'msg-2',
        conversationId: 'conv-1',
        senderId: 'student-2',
        body:
            'Bagus sekali! Nanti sore kita bahas jadwal pembagian modul proyek PJBL ya.',
        sentAt: DateTime(2026, 2, 14, 16, 20),
        localStatus: MessageStatus.read,
      ),
      updatedAt: DateTime(2026, 2, 14, 16, 20),
    ),
    Conversation(
      id: 'conv-2',
      participantIds: ['student-1', 'student-3'],
      lastMessage: Message(
        id: 'msg-4',
        conversationId: 'conv-2',
        senderId: 'student-3',
        body:
            'Halo Ahmad, untuk arsitektur repository mock di Flutter sudah sangat cocok dengan skema Laravel nanti.',
        sentAt: DateTime(2026, 2, 14, 11, 45),
        localStatus: MessageStatus.read,
      ),
      updatedAt: DateTime(2026, 2, 14, 11, 45),
    ),
  ];

  static List<Message> get seedMessages => [
    Message(
      id: 'msg-1',
      conversationId: 'conv-1',
      senderId: 'student-1',
      body:
          'Halo Siti, join request kamu di proyek aplikasi sudah saya konfirmasi.',
      sentAt: DateTime(2026, 2, 14, 16, 15),
      localStatus: MessageStatus.read,
    ),
    Message(
      id: 'msg-2',
      conversationId: 'conv-1',
      senderId: 'student-2',
      body:
          'Bagus sekali! Nanti sore kita bahas jadwal pembagian modul proyek PJBL ya.',
      sentAt: DateTime(2026, 2, 14, 16, 20),
      localStatus: MessageStatus.read,
    ),
    Message(
      id: 'msg-3',
      conversationId: 'conv-2',
      senderId: 'student-1',
      body:
          'Hai Budi, bagaimana menurutmu struktur model data kita untuk fase mobile ini?',
      sentAt: DateTime(2026, 2, 14, 11, 30),
      localStatus: MessageStatus.read,
    ),
    Message(
      id: 'msg-4',
      conversationId: 'conv-2',
      senderId: 'student-3',
      body:
          'Halo Ahmad, untuk arsitektur repository mock di Flutter sudah sangat cocok dengan skema Laravel nanti.',
      sentAt: DateTime(2026, 2, 14, 11, 45),
      localStatus: MessageStatus.read,
    ),
  ];

  static List<NotificationMock> get seedNotifications => [
    NotificationMock(
      id: 'notif-1',
      title: 'Permintaan Bergabung Baru',
      body:
          'Budi Santoso mengajukan permintaan bergabung pada proyek "Sistem Cerdas Pemilahan Sampah".',
      type: 'join_request',
      isRead: false,
      createdAt: DateTime(2026, 2, 12, 10, 31),
    ),
    NotificationMock(
      id: 'notif-2',
      title: 'Rekomendasi Anggota Tim Tersedia',
      body:
          'Engine SPK SAW mendeteksi 3 kandidat potensial dengan kecocokan skill di atas 80%.',
      type: 'recommendation',
      isRead: false,
      createdAt: DateTime(2026, 2, 13, 08, 00),
    ),
    NotificationMock(
      id: 'notif-3',
      title: 'Pesan Baru Diterima',
      body: 'Siti Nurhaliza: "Bagus sekali! Nanti sore kita bahas..."',
      type: 'message',
      isRead: true,
      createdAt: DateTime(2026, 2, 14, 16, 20),
    ),
  ];
}
