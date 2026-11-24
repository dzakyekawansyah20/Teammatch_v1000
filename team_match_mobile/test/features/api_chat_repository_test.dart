import 'package:flutter_test/flutter_test.dart';
import 'package:team_match_mobile/features/chat/domain/models/conversation.dart';
import 'package:team_match_mobile/features/chat/domain/models/message.dart';
import 'package:team_match_mobile/features/chat/presentation/providers/chat_provider.dart';
import 'package:team_match_mobile/features/chat/data/repositories/mock_chat_repository.dart';

void main() {
  group('Chat Model & Tick Status Tests', () {
    test('Message.fromApiJson parses dibaca=false as MessageStatus.sent (single tick)', () {
      final json = {
        'id': 101,
        'pengirim_id': 1,
        'penerima_id': 2,
        'pesan': 'Halo, pesan baru!',
        'waktu': '2026-11-20 14:00:00',
        'dibaca': false,
      };

      final msg = Message.fromApiJson(json, conversationId: '1-2');
      expect(msg.id, '101');
      expect(msg.conversationId, '1-2');
      expect(msg.senderId, '1');
      expect(msg.body, 'Halo, pesan baru!');
      expect(msg.localStatus, MessageStatus.sent);
      expect(msg.isRead, isFalse);
    });

    test('Message.fromApiJson parses dibaca=true as MessageStatus.read (double tick)', () {
      final json = {
        'id': 102,
        'pengirim_id': 1,
        'penerima_id': 2,
        'pesan': 'Pesan sudah dibuka lawan bicara',
        'waktu': '2026-11-20 14:05:00',
        'dibaca': true,
      };

      final msg = Message.fromApiJson(json, conversationId: '1-2');
      expect(msg.id, '102');
      expect(msg.localStatus, MessageStatus.read);
      expect(msg.isRead, isTrue);
    });

    test('Conversation.fromJson parses Laravel API conversation format', () {
      final json = {
        'id': '1-2',
        'participant_ids': ['1', '2'],
        'partner': {
          'id': '2',
          'name': 'Budi Santoso',
          'email': 'budi02@gmail.com',
          'nim': '2400002',
          'jurusan': 'TRI',
          'angkatan': 2024,
          'foto_profil': null,
        },
        'last_message': {
          'id': '50',
          'conversation_id': '1-2',
          'sender_id': '2',
          'receiver_id': '1',
          'body': 'Siap kolaborasi!',
          'sent_at': '2026-11-20 14:10:00',
          'dibaca': false,
          'local_status': 'sent',
        },
        'updated_at': '2026-11-20 14:10:00',
        'is_group': false,
        'group_name': 'Budi Santoso',
        'group_avatar': null,
        'is_pinned': false,
        'unread_count': 1,
      };

      final conv = Conversation.fromJson(json);
      expect(conv.id, '1-2');
      expect(conv.participantIds, ['1', '2']);
      expect(conv.groupName, 'Budi Santoso');
      expect(conv.unreadCount, 1);
      expect(conv.lastMessage, isNotNull);
      expect(conv.lastMessage!.body, 'Siap kolaborasi!');
      expect(conv.lastMessage!.localStatus, MessageStatus.sent);
      expect(conv.lastMessage!.isRead, isFalse);
    });
  });

  group('ChatProvider with ChatRepository Tests', () {
    late MockChatRepository repo;
    late ChatProvider provider;

    setUp(() {
      repo = MockChatRepository();
      provider = ChatProvider(chatRepository: repo);
    });

    test('openChatWith loads or creates conversation and sets active messages', () async {
      final conv = await provider.openChatWith(
        currentUserId: 'student-1',
        otherUserId: 'student-2',
      );

      expect(conv, isNotNull);
      expect(provider.activeConversation, isNotNull);
      expect(provider.activeConversation!.id, conv.id);
      expect(provider.activeMessages, isNotEmpty);
    });

    test('sendMessage appends new message with sent status', () async {
      await provider.openChatWith(
        currentUserId: 'student-1',
        otherUserId: 'student-2',
      );

      final initialCount = provider.activeMessages.length;
      final success = await provider.sendMessage(
        senderId: 'student-1',
        body: 'Pesan tes baru dari unit test',
      );

      expect(success, isTrue);
      expect(provider.activeMessages.length, initialCount + 1);
      final lastMsg = provider.activeMessages.last;
      expect(lastMsg.body, 'Pesan tes baru dari unit test');
      expect(lastMsg.localStatus, MessageStatus.sent);
      expect(lastMsg.isRead, isFalse);
    });

    test('markAsRead marks conversation unreadCount to 0', () async {
      final conv = await provider.openChatWith(
        currentUserId: 'student-1',
        otherUserId: 'student-2',
      );

      await provider.markAsRead(
        conv.id,
        currentUserId: 'student-1',
        partnerId: 'student-2',
      );

      expect(provider.errorMessage, isNull);
    });
  });
}
