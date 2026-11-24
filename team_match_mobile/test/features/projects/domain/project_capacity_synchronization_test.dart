import 'package:flutter_test/flutter_test.dart';
import 'package:team_match_mobile/features/projects/domain/models/project.dart';

void main() {
  group('Project Capacity & Slot Synchronization Tests (Laravel & Flutter)', () {
    test('Skenario 1: Proyek baru (Kapasitas 4, Anggota bergabung 0) -> Belum Penuh', () {
      final apiJson = {
        'id': '101',
        'pembuat_id': '46',
        'nama_proyek': 'Proyek Baru Inovasi AI',
        'deskripsi': 'Pengembangan sistem deteksi objek',
        'status': 'aktif',
        'tanggal_buat': '2026-11-23T10:00:00Z',
        'nama_kategori': 'Teknologi',
        'member_slots': 4,
        'filled_slots': 0,
        'remaining_slots': 4,
        'is_full': false,
        'required_skills': ['Python', 'Computer Vision'],
        'members': [],
      };

      final project = Project.fromApiJson(apiJson);

      expect(project.memberSlots, 4);
      expect(project.filledSlots, 0);
      expect(project.remainingSlots, 4);
      expect(project.isFull, false);
      expect(project.capacityStatusLabel, 'Belum Penuh');
      expect(project.isOpen, true);
      expect(project.availableRoles, isNotEmpty);
    });

    test('Skenario 2: Sebagian anggota bergabung (Kapasitas 4, Anggota bergabung 2) -> Belum Penuh', () {
      final apiJson = {
        'id': '102',
        'pembuat_id': '46',
        'nama_proyek': 'Aplikasi Mobile Kampus',
        'deskripsi': 'Aplikasi absensi dan komunitas',
        'status': 'aktif',
        'tanggal_buat': '2026-11-23T10:00:00Z',
        'nama_kategori': 'Mobile',
        'member_slots': 4,
        'filled_slots': 2,
        'remaining_slots': 2,
        'is_full': false,
        'required_skills': ['Flutter', 'Backend'],
        'members': [
          {
            'student_id': '11',
            'role': 'Flutter',
            'student_name': 'Ahmad',
            'joined_at': '2026-11-23T10:15:00Z',
          },
          {
            'student_id': '12',
            'role': 'Backend',
            'student_name': 'Budi',
            'joined_at': '2026-11-23T10:20:00Z',
          },
        ],
      };

      final project = Project.fromApiJson(apiJson);

      expect(project.memberSlots, 4);
      expect(project.filledSlots, 2);
      expect(project.remainingSlots, 2);
      expect(project.isFull, false);
      expect(project.capacityStatusLabel, 'Belum Penuh');
      expect(project.isOpen, true);
    });

    test('Skenario 3: Kapasitas terpenuhi (Kapasitas 4, Anggota bergabung 4) -> Penuh', () {
      final apiJson = {
        'id': '103',
        'pembuat_id': '46',
        'nama_proyek': 'Game Edukasi 3D',
        'deskripsi': 'Game simulasi pembelajaran',
        'status': 'aktif',
        'tanggal_buat': '2026-11-23T10:00:00Z',
        'nama_kategori': 'Game Dev',
        'member_slots': 4,
        'filled_slots': 4,
        'remaining_slots': 0,
        'is_full': true,
        'required_skills': ['Unity', '3D Modeling'],
        'members': [
          {'student_id': '1', 'role': 'Unity', 'joined_at': '2026-11-23T10:00:00Z'},
          {'student_id': '2', 'role': '3D Modeling', 'joined_at': '2026-11-23T10:00:00Z'},
          {'student_id': '3', 'role': 'Anggota Tim', 'joined_at': '2026-11-23T10:00:00Z'},
          {'student_id': '4', 'role': 'Anggota Tim', 'joined_at': '2026-11-23T10:00:00Z'},
        ],
      };

      final project = Project.fromApiJson(apiJson);

      expect(project.memberSlots, 4);
      expect(project.filledSlots, 4);
      expect(project.remainingSlots, 0);
      expect(project.isFull, true);
      expect(project.capacityStatusLabel, 'Penuh');
    });

    test('Skenario 4: Permintaan bergabung masih menunggu (pending) TIDAK menambah filled_slots', () {
      // Backend hanya menghitung pengajuan dengan status 'diterima'
      // Lamaran dengan status 'menunggu' tidak dimasukkan ke dalam filled_slots
      final apiJson = {
        'id': '104',
        'pembuat_id': '46',
        'nama_proyek': 'Sistem IoT Pertanian',
        'member_slots': 4,
        'filled_slots': 0, // 0 anggota diterima meskipun ada 3 lamaran pending
        'remaining_slots': 4,
        'is_full': false,
        'required_skills': ['IoT', 'Arduino'],
        'members': [],
      };

      final project = Project.fromApiJson(apiJson);

      expect(project.filledSlots, 0);
      expect(project.remainingSlots, 4);
      expect(project.isFull, false);
      expect(project.capacityStatusLabel, 'Belum Penuh');
    });

    test('Skenario 5: Undangan masih menunggu (pending) TIDAK menambah filled_slots', () {
      // Backend hanya menghitung undangan yang sudah 'diterima'
      // Undangan 'menunggu' atau 'ditolak' tidak menambah filled_slots
      final apiJson = {
        'id': '105',
        'pembuat_id': '46',
        'nama_proyek': 'Website Marketplace',
        'member_slots': 4,
        'filled_slots': 1, // 1 anggota diterima, 2 undangan lain masih pending
        'remaining_slots': 3,
        'is_full': false,
        'required_skills': ['React', 'Node.js'],
        'members': [
          {'student_id': '44', 'role': 'React', 'student_name': 'Umar', 'joined_at': '2026-11-23T10:00:00Z'},
        ],
      };

      final project = Project.fromApiJson(apiJson);

      expect(project.filledSlots, 1);
      expect(project.remainingSlots, 3);
      expect(project.isFull, false);
      expect(project.capacityStatusLabel, 'Belum Penuh');
    });

    test('Fallback aman: Proyek baru tanpa keahlian khusus tetap memiliki availableRoles dan TIDAK false Penuh', () {
      final apiJson = {
        'id': '106',
        'pembuat_id': '46',
        'nama_proyek': 'Proyek Bebas Kategori',
        'member_slots': 4,
        'filled_slots': 0,
        'remaining_slots': 4,
        'is_full': false,
        'required_skills': [],
        'members': [],
      };

      final project = Project.fromApiJson(apiJson);

      expect(project.isFull, false);
      expect(project.remainingSlots, 4);
      // availableRoles tidak boleh kosong jika remainingSlots > 0
      expect(project.availableRoles, contains('Anggota Tim'));
      expect(project.remainingRoleSlots['Anggota Tim'], 4);
    });
    test('Skenario 5 User: Proyek belum memiliki anggota tetapi availableRoles kosong -> TIDAK otomatis penuh', () {
      final projectWithoutRoles = Project(
        id: '107',
        ownerId: '46',
        title: 'Proyek Tanpa Role Khusus',
        description: 'Deskripsi proyek',
        category: 'Umum',
        requiredSkills: const [],
        targetPrograms: const [],
        targetCohorts: const [],
        memberSlots: 4,
        filledSlots: 0,
        status: ProjectStatus.open,
        skillSlots: const {}, // Explicitly empty roles
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(projectWithoutRoles.isFull, false);
      expect(projectWithoutRoles.remainingSlots, 4);
      expect(projectWithoutRoles.capacityStatusLabel, 'Belum Penuh');
      expect(projectWithoutRoles.isOpen, true);
    });
  });
}
