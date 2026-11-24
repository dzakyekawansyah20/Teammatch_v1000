import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:team_match_mobile/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:team_match_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:team_match_mobile/features/chat/data/repositories/mock_chat_repository.dart';
import 'package:team_match_mobile/features/chat/domain/models/conversation.dart';
import 'package:team_match_mobile/features/chat/presentation/providers/chat_provider.dart';
import 'package:team_match_mobile/features/chat/presentation/screens/chat_room_screen.dart';
import 'package:team_match_mobile/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:team_match_mobile/features/profile/presentation/providers/profile_provider.dart';

void main() {
  group('Delete Message Per Bubble Chat Tests', () {
    late MockAuthRepository authRepo;
    late MockProfileRepository profileRepo;
    late MockChatRepository chatRepo;
    late AuthProvider authProv;
    late ProfileProvider profileProv;
    late ChatProvider chatProv;

    setUp(() async {
      authRepo = MockAuthRepository();
      profileRepo = MockProfileRepository();
      chatRepo = MockChatRepository();

      authProv = AuthProvider(
        authRepository: authRepo,
        profileRepository: profileRepo,
      );
      profileProv = ProfileProvider(profileRepository: profileRepo);
      chatProv = ChatProvider(chatRepository: chatRepo);

      // Login sebagai student-1
      await authProv.login('ahmad.fauzi@ui.ac.id', 'password123');
      await profileProv.loadAllProfiles();
    });

    Widget createTestWidget() {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: authProv),
          ChangeNotifierProvider<ProfileProvider>.value(value: profileProv),
          ChangeNotifierProvider<ChatProvider>.value(value: chatProv),
        ],
        child: const MaterialApp(
          home: ChatRoomScreen(),
        ),
      );
    }

    test('ChatProvider.deleteMessage removes only the targeted message', () async {
      final conv = Conversation(
        id: 'conv-test-1',
        participantIds: ['student-1', 'student-2'],
        updatedAt: DateTime.now(),
      );

      await chatProv.selectConversation(conv);

      // Kirim 3 pesan berturut-turut dari student-1
      await chatProv.sendMessage(senderId: 'student-1', body: 'Pesan Nomor 1');
      await chatProv.sendMessage(senderId: 'student-1', body: 'Pesan Nomor 2');
      await chatProv.sendMessage(senderId: 'student-1', body: 'Pesan Nomor 3');

      expect(chatProv.activeMessages.length, 3);
      final msg2Id = chatProv.activeMessages[1].id;

      // Hapus hanya pesan nomor 2
      final deleted = await chatProv.deleteMessage(msg2Id, currentUserId: 'student-1');
      expect(deleted, isTrue);

      // Verifikasi pesan 2 hilang, tetapi pesan 1 dan 3 tetap ada
      expect(chatProv.activeMessages.length, 2);
      expect(chatProv.activeMessages.any((m) => m.body == 'Pesan Nomor 1'), isTrue);
      expect(chatProv.activeMessages.any((m) => m.body == 'Pesan Nomor 2'), isFalse);
      expect(chatProv.activeMessages.any((m) => m.body == 'Pesan Nomor 3'), isTrue);
    });

    testWidgets('ChatRoomScreen can delete a single message bubble via dialog confirmation', (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final conv = Conversation(
        id: 'conv-test-widget',
        participantIds: ['student-1', 'student-2'],
        updatedAt: DateTime.now(),
      );
      await chatProv.selectConversation(conv);

      await chatProv.sendMessage(senderId: 'student-1', body: 'Halo rekan tim!');
      await chatProv.sendMessage(senderId: 'student-1', body: 'Pesan salah ketik ini akan dihapus');
      await chatProv.sendMessage(senderId: 'student-1', body: 'Tetap semangat sprint!');

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Pastikan ketiga bubble pesan tampil di layar
      expect(find.text('Halo rekan tim!'), findsOneWidget);
      expect(find.text('Pesan salah ketik ini akan dihapus'), findsOneWidget);
      expect(find.text('Tetap semangat sprint!'), findsOneWidget);

      final targetMsg = chatProv.activeMessages.firstWhere(
        (m) => m.body == 'Pesan salah ketik ini akan dihapus',
      );

      // 1. Uji pembatalan (Cancel): buka opsi lalu klik Batal
      final optionsBtn = find.byKey(Key('btn_msg_options_${targetMsg.id}'));
      expect(optionsBtn, findsOneWidget);
      await tester.tap(optionsBtn);
      await tester.pumpAndSettle();

      // Bottom sheet opsi muncul
      expect(find.byKey(const Key('action_delete_single_message')), findsOneWidget);
      await tester.tap(find.byKey(const Key('action_delete_single_message')));
      await tester.pumpAndSettle();

      // Dialog konfirmasi muncul
      expect(find.text('Hapus Pesan?'), findsOneWidget);
      expect(find.byKey(const Key('btn_cancel_delete_single_message')), findsOneWidget);
      expect(find.byKey(const Key('btn_confirm_delete_single_message')), findsOneWidget);

      // Verifikasi posisi tombol Batal berada tepat di atas tombol Hapus dan di tengah secara horizontal
      final batalPos = tester.getCenter(find.byKey(const Key('btn_cancel_delete_single_message')));
      final hapusPos = tester.getCenter(find.byKey(const Key('btn_confirm_delete_single_message')));
      expect(batalPos.dy, lessThan(hapusPos.dy), reason: 'Tombol Batal harus berada di atas tombol Hapus');
      expect((batalPos.dx - hapusPos.dx).abs(), lessThan(5.0), reason: 'Kedua tombol harus sejajar di tengah secara horizontal');

      // Klik Batal
      await tester.tap(find.byKey(const Key('btn_cancel_delete_single_message')));
      await tester.pumpAndSettle();

      // Pesan masih tetap ada
      expect(find.text('Pesan salah ketik ini akan dihapus'), findsOneWidget);

      // 2. Uji konfirmasi hapus: buka opsi lalu konfirmasi Hapus
      await tester.tap(find.byKey(Key('btn_msg_options_${targetMsg.id}')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('action_delete_single_message')));
      await tester.pumpAndSettle();

      // Klik tombol Hapus pada dialog
      await tester.tap(find.byKey(const Key('btn_confirm_delete_single_message')));
      await tester.pumpAndSettle();

      // Verifikasi: Hanya pesan nomor 2 yang hilang dari layar!
      expect(find.text('Pesan salah ketik ini akan dihapus'), findsNothing);
      expect(find.text('Halo rekan tim!'), findsOneWidget);
      expect(find.text('Tetap semangat sprint!'), findsOneWidget);
    });

    testWidgets('Long press on message bubble also opens delete action sheet', (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final conv = Conversation(
        id: 'conv-test-lp',
        participantIds: ['student-1', 'student-2'],
        updatedAt: DateTime.now(),
      );
      await chatProv.selectConversation(conv);
      await chatProv.sendMessage(senderId: 'student-1', body: 'Pesan untuk uji long press');

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final targetMsg = chatProv.activeMessages.first;
      final bubbleFinder = find.byKey(Key('message_bubble_${targetMsg.id}'));
      expect(bubbleFinder, findsOneWidget);

      // Lakukan long press pada bubble
      await tester.longPress(bubbleFinder);
      await tester.pumpAndSettle();

      // Verifikasi action sheet terbuka dengan opsi Hapus Pesan
      expect(find.byKey(const Key('action_delete_single_message')), findsOneWidget);
      expect(find.text('Hapus Pesan'), findsOneWidget);

      // Tutup sheet
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
    });
  });
}
