import 'package:flutter_test/flutter_test.dart';
import 'package:team_match_mobile/features/auth/domain/models/user_account.dart';
import 'package:team_match_mobile/features/chat/domain/models/conversation.dart';
import 'package:team_match_mobile/features/chat/domain/models/message.dart';
import 'package:team_match_mobile/features/profile/domain/models/student_profile.dart';
import 'package:team_match_mobile/features/projects/domain/models/join_request.dart';
import 'package:team_match_mobile/features/projects/domain/models/project.dart';
import 'package:team_match_mobile/features/recommendations/domain/models/recommendation.dart';
import 'package:team_match_mobile/features/settings/domain/models/notification_mock.dart';

void main() {
  group('Models JSON Serialization Tests', () {
    test('StudentProfile serialization with GPA', () {
      final now = DateTime.now();
      final profile = StudentProfile(
        id: 's-1',
        fullName: 'Test Mahasiswa',
        studentNumberMock: '220101001',
        studyProgram: 'Teknik Informatika',
        cohortYear: 2022,
        bio: 'Bio pengembang',
        skills: ['Flutter', 'Dart'],
        interests: ['Mobile'],
        availability: 'Tersedia',
        gpa: 3.82,
        avatarUrl: 'https://example.com/avatar.jpg',
        createdAt: now,
        updatedAt: now,
      );

      final json = profile.toJson();
      final fromJson = StudentProfile.fromJson(json);

      expect(fromJson.id, 's-1');
      expect(fromJson.fullName, 'Test Mahasiswa');
      expect(fromJson.skills, ['Flutter', 'Dart']);
      expect(fromJson.availability, 'Tersedia');
      expect(fromJson.gpa, 3.82);
      expect(fromJson.avatarUrl, 'https://example.com/avatar.jpg');
    });

    test('Project serialization with custom criteria weights', () {
      final now = DateTime.now();
      final customWeights = {
        'skill_match': 0.25,
        'interest_match': 0.15,
        'study_program_match': 0.10,
        'availability': 0.05,
        'experience': 0.10,
        'gpa': 0.35,
      };
      final project = Project(
        id: 'p-1',
        ownerId: 's-1',
        title: 'Proyek PJBL Mobile',
        description: 'Deskripsi proyek',
        category: 'Mobile',
        requiredSkills: ['Flutter'],
        targetPrograms: ['Teknik Informatika'],
        targetCohorts: [2022],
        memberSlots: 3,
        posterUrl: 'https://example.com/poster.jpg',
        status: ProjectStatus.open,
        criteriaWeights: customWeights,
        createdAt: now,
        updatedAt: now,
      );

      final json = project.toJson();
      final fromJson = Project.fromJson(json);

      expect(fromJson.id, 'p-1');
      expect(fromJson.title, 'Proyek PJBL Mobile');
      expect(fromJson.status, ProjectStatus.open);
      expect(fromJson.remainingSlots, 3);
      expect(fromJson.posterUrl, 'https://example.com/poster.jpg');
      expect(fromJson.criteriaWeights, isNotNull);
      expect(fromJson.criteriaWeights!['gpa'], 0.35);
      expect(fromJson.criteriaWeights!['skill_match'], 0.25);
    });

    test('JoinRequest serialization', () {
      final now = DateTime.now();
      final request = JoinRequest(
        id: 'r-1',
        projectId: 'p-1',
        studentId: 's-2',
        message: 'Tertarik bergabung',
        status: JoinRequestStatus.accepted,
        responseNote: 'Selamat bergabung dengan tim!',
        createdAt: now,
      );

      final json = request.toJson();
      final fromJson = JoinRequest.fromJson(json);

      expect(fromJson.id, 'r-1');
      expect(fromJson.status, JoinRequestStatus.accepted);
      expect(fromJson.responseNote, 'Selamat bergabung dengan tim!');
      expect(fromJson.isPending, isFalse);
    });

    test('Conversation exactly 2 participants assertion', () {
      final now = DateTime.now();
      final conv = Conversation(
        id: 'c-1',
        participantIds: ['s-1', 's-2'],
        updatedAt: now,
      );

      expect(conv.participantIds.length, 2);
      expect(conv.getOtherParticipantId('s-1'), 's-2');

      // Memastikan assert melempar AssertionError jika partisipan bukan 2
      expect(
        () => Conversation(
          id: 'c-invalid',
          participantIds: ['s-1'],
          updatedAt: now,
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('Message serialization', () {
      final now = DateTime.now();
      final message = Message(
        id: 'm-1',
        conversationId: 'c-1',
        senderId: 's-1',
        body: 'Halo rekan tim',
        sentAt: now,
        localStatus: MessageStatus.sent,
      );

      final json = message.toJson();
      final fromJson = Message.fromJson(json);

      expect(fromJson.id, 'm-1');
      expect(fromJson.body, 'Halo rekan tim');
      expect(fromJson.localStatus, MessageStatus.sent);
    });

    test('Recommendation serialization', () {
      final now = DateTime.now();
      final rec = Recommendation(
        candidateId: 's-2',
        projectId: 'p-1',
        criterionScores: {'skill': 0.8},
        normalizedScores: {'skill': 1.0},
        weightedContributions: {'skill': 0.35},
        totalScore: 0.85,
        explanation: 'Kecocokan skill tinggi',
        generatedAt: now,
      );

      final json = rec.toJson();
      final fromJson = Recommendation.fromJson(json);

      expect(fromJson.candidateId, 's-2');
      expect(fromJson.totalScore, 0.85);
      expect(fromJson.weightedContributions['skill'], 0.35);
    });

    test('NotificationMock serialization', () {
      final now = DateTime.now();
      final notif = NotificationMock(
        id: 'n-1',
        title: 'Notifikasi Baru',
        body: 'Ada pesan baru',
        type: 'message',
        isRead: false,
        createdAt: now,
      );

      final json = notif.toJson();
      final fromJson = NotificationMock.fromJson(json);

      expect(fromJson.id, 'n-1');
      expect(fromJson.isRead, isFalse);
    });

    test('UserAccount serialization', () {
      final now = DateTime.now();
      final user = UserAccount(
        id: 'u-1',
        email: 'test@student.ac.id',
        studentProfileId: 's-1',
        createdAt: now,
      );

      final json = user.toJson();
      final fromJson = UserAccount.fromJson(json);

      expect(fromJson.id, 'u-1');
      expect(fromJson.email, 'test@student.ac.id');
    });

    test('PortfolioItem status normalization and API parsing', () {
      final apiData = {
        'id': '10',
        'nama': 'Ahmad Fauzi',
        'nim': '220101001',
        'jurusan': 'Teknik Informatika',
        'ipk': '3.75',
        'foto_profil': 'uploads/avatars/avatar_1.jpg',
        'portofolio': [
          {
            'id': 'p-1',
            'title': 'Sertifikat Flutter',
            'file_url': 'uploads/portfolio/cert.pdf',
            'verification_status': 'terverifikasi',
          },
          {
            'id': 'p-2',
            'title': 'UI Design Figma',
            'link': 'https://figma.com/design',
            'verification_status': 'revisi',
            'reviewer_notes': 'Harap lampirkan bukti PDF resmi',
          },
          {
            'id': 'p-3',
            'title': 'REST API Golang',
            'file_url': 'uploads/portfolio/api.zip',
            'verification_status': 'menunggu',
          }
        ]
      };

      final profile = StudentProfile.fromApiJson(apiData);

      expect(profile.fullName, 'Ahmad Fauzi');
      expect(profile.gpa, 3.75);
      expect(profile.avatarUrl, 'uploads/avatars/avatar_1.jpg');
      expect(profile.portfolioItems.length, 3);

      final item1 = profile.portfolioItems[0];
      expect(item1.verificationStatus, 'verified');
      expect(item1.link, 'uploads/portfolio/cert.pdf');

      final item2 = profile.portfolioItems[1];
      expect(item2.verificationStatus, 'revision');
      expect(item2.reviewerNotes, 'Harap lampirkan bukti PDF resmi');

      final item3 = profile.portfolioItems[2];
      expect(item3.verificationStatus, 'pending');

      expect(profile.portfolioVerificationStatus, 'revision');
    });
  });
}
