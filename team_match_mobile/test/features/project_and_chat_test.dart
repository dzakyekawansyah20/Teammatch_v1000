import 'package:flutter_test/flutter_test.dart';
import 'package:team_match_mobile/features/projects/domain/models/project.dart';
import 'package:team_match_mobile/features/chat/domain/models/conversation.dart';
import 'package:team_match_mobile/features/profile/domain/models/student_profile.dart';

void main() {
  group('Project and Chat Integration Model Tests', () {
    test('Project.fromApiJson constructs ownerProfile getter accurately', () {
      final projectJson = {
        'id': 10,
        'pembuat_id': 38,
        'nama_proyek': 'Aplikasi Mobile PJBL',
        'deskripsi': 'Proyek kolaborasi mahasiswa',
        'kategori_id': 1,
        'nama_kategori': 'Pengembangan Perangkat Lunak',
        'tanggal_buat': '2026-11-20T10:00:00Z',
        'status': 'aktif',
        'nama_pembuat': 'Dzaky',
        'email_pembuat': 'dzaky@upnvj.ac.id',
        'foto_pembuat': 'https://example.com/dzaky.png',
        'nim_pembuat': '2210511038',
        'jurusan_pembuat': 'Informatika',
        'angkatan_pembuat': 2022,
        'bio_pembuat': 'Flutter & Laravel enthusiast',
        'keahlian_pembuat': 'Flutter, Laravel, Dart',
      };

      final project = Project.fromApiJson(projectJson);

      expect(project.id, '10');
      expect(project.ownerId, '38');
      expect(project.ownerName, 'Dzaky');
      expect(project.category, 'Pengembangan Perangkat Lunak');

      // Test ownerProfile getter
      final owner = project.ownerProfile;
      expect(owner.id, '38');
      expect(owner.fullName, 'Dzaky');
      expect(owner.email, 'dzaky@upnvj.ac.id');
      expect(owner.studentNumberMock, '2210511038');
      expect(owner.studyProgram, 'Informatika');
      expect(owner.cohortYear, 2022);
      expect(owner.avatarUrl, 'https://example.com/dzaky.png');
      expect(owner.bio, 'Flutter & Laravel enthusiast');
    });

    test('Conversation.fromJson correctly parses partner map and StudentProfile.fromApiJson', () {
      final convJson = {
        'id': '1-38',
        'participant_ids': ['1', '38'],
        'partner': {
          'id': '38',
          'name': 'Dzaky',
          'email': 'dzaky@upnvj.ac.id',
          'nim': '2210511038',
          'jurusan': 'Informatika',
          'angkatan': 2022,
          'foto_profil': 'https://example.com/avatar.jpg',
        },
        'updated_at': '2026-11-20T11:00:00Z',
        'is_group': false,
        'group_name': 'Dzaky',
        'group_avatar': 'https://example.com/avatar.jpg',
        'is_pinned': false,
        'unread_count': 2,
      };

      final conv = Conversation.fromJson(convJson);

      expect(conv.id, '1-38');
      expect(conv.partner, isNotNull);
      expect(conv.partner!['name'], 'Dzaky');

      final partnerProfile = StudentProfile.fromApiJson(conv.partner!);
      expect(partnerProfile.id, '38');
      expect(partnerProfile.fullName, 'Dzaky');
      expect(partnerProfile.studentNumberMock, '2210511038');
      expect(partnerProfile.studyProgram, 'Informatika');
      expect(partnerProfile.cohortYear, 2022);
      expect(partnerProfile.email, 'dzaky@upnvj.ac.id');
    });
  });
}
