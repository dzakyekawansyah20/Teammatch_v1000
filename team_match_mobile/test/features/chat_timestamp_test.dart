import 'package:flutter_test/flutter_test.dart';
import 'package:team_match_mobile/features/chat/domain/models/message.dart';
import 'package:team_match_mobile/features/chat/domain/models/conversation.dart';

void main() {
  group('Chat Timestamp and Timezone Synchronization Tests', () {
    test('Message.fromApiJson correctly parses ISO 8601 with +07:00 timezone offset', () {
      final json = {
        'id': 999,
        'pengirim_id': 1,
        'penerima_id': 2,
        'pesan': 'Pesan sinkronisasi WIB',
        'waktu': '2026-11-21T09:35:00+07:00',
        'dibaca': false,
      };

      final msg = Message.fromApiJson(json, conversationId: '1-2');
      final local = msg.sentAt.toLocal();
      final hourStr = local.hour.toString().padLeft(2, '0');
      final minuteStr = local.minute.toString().padLeft(2, '0');
      final formatted = '$hourStr:$minuteStr';

      expect(formatted, '09:35');
    });

    test('Message.fromApiJson correctly parses UTC timestamp converted to local WIB', () {
      // 02:20 UTC is 09:20 WIB (UTC+7)
      final json = {
        'id': 1000,
        'pengirim_id': 1,
        'penerima_id': 2,
        'pesan': 'Pesan dari UTC',
        'waktu': '2026-11-21T02:20:00Z',
        'dibaca': false,
      };

      final msg = Message.fromApiJson(json, conversationId: '1-2');
      final local = msg.sentAt.toLocal();
      final hourStr = local.hour.toString().padLeft(2, '0');
      final minuteStr = local.minute.toString().padLeft(2, '0');
      final formatted = '$hourStr:$minuteStr';

      expect(formatted, '09:20');
    });

    test('Message.fromJson parses raw database format (YYYY-MM-DD HH:mm:ss)', () {
      final json = {
        'id': '1001',
        'sender_id': '1',
        'receiver_id': '2',
        'body': 'Pesan format raw db',
        'sent_at': '2026-11-21 14:20:00',
        'local_status': 'sent',
      };

      final msg = Message.fromJson(json);
      final local = msg.sentAt.toLocal();
      final hourStr = local.hour.toString().padLeft(2, '0');
      final minuteStr = local.minute.toString().padLeft(2, '0');
      final formatted = '$hourStr:$minuteStr';

      expect(formatted, '14:20');
    });

    test('Conversation.fromJson correctly parses updated_at timestamp', () {
      final json = {
        'id': '1-2',
        'participant_ids': ['1', '2'],
        'updated_at': '2026-11-21T08:35:00+07:00',
        'last_message': {
          'id': '1002',
          'conversation_id': '1-2',
          'sender_id': '1',
          'receiver_id': '2',
          'body': 'Halo!',
          'sent_at': '2026-11-21T08:35:00+07:00',
          'dibaca': true,
        },
      };

      final conv = Conversation.fromJson(json);
      final local = conv.updatedAt.toLocal();
      final hourStr = local.hour.toString().padLeft(2, '0');
      final minuteStr = local.minute.toString().padLeft(2, '0');
      final formatted = '$hourStr:$minuteStr';

      expect(formatted, '08:35');
    });
  });
}
