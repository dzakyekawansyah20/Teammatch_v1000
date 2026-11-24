import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:team_match_mobile/app/app.dart';
import 'package:team_match_mobile/app/router.dart';
import 'package:team_match_mobile/core/data/mock_seed_data.dart';
import 'package:team_match_mobile/core/session/session_vault.dart';
import 'package:team_match_mobile/features/chat/domain/models/conversation.dart';
import 'package:team_match_mobile/features/chat/domain/models/message.dart';
import 'package:team_match_mobile/features/chat/presentation/providers/chat_provider.dart';

void main() {
  group('Chat Filters, Pin (Disematkan) & Delete Tests', () {
    setUp(() async {
      await SessionVault.saveSession(
        jsonEncode(MockSeedData.seedUsers.first.toJson()),
      );
    });

    tearDown(() async {
      await SessionVault.clearSession();
    });

    test(
      'Conversation serialization and copyWith with isGroup, isPinned, unreadCount',
      () {
        final now = DateTime(2026, 2, 14, 18, 0);
        final groupConv = Conversation(
          id: 'group-1',
          participantIds: ['s1', 's2', 's3'],
          isGroup: true,
          groupName: 'Tim Inovasi IoT',
          isPinned: true,
          unreadCount: 3,
          updatedAt: now,
          lastMessage: Message(
            id: 'm1',
            conversationId: 'group-1',
            senderId: 's2',
            body: 'Laporan sprint sudah diunggah',
            sentAt: now,
          ),
        );

        final json = groupConv.toJson();
        expect(json['id'], 'group-1');
        expect(json['is_group'], isTrue);
        expect(json['group_name'], 'Tim Inovasi IoT');
        expect(json['is_pinned'], isTrue);
        expect(json['unread_count'], 3);

        final parsed = Conversation.fromJson(json);
        expect(parsed.id, groupConv.id);
        expect(parsed.isGroup, isTrue);
        expect(parsed.groupName, 'Tim Inovasi IoT');
        expect(parsed.isPinned, isTrue);
        expect(parsed.unreadCount, 3);

        final unpinned = parsed.copyWith(isPinned: false, unreadCount: 0);
        expect(unpinned.isPinned, isFalse);
        expect(unpinned.unreadCount, 0);
      },
    );

    testWidgets(
      'InboxScreen displays filter chips (Semua, Disematkan, Belum Dibaca) and Disematkan behavior',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(400, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(const TeamMatchApp(initialRoute: AppRoutes.mainShell));
        await tester.pumpAndSettle();

        // 1. Navigasi ke tab Chat di navbar
        await tester.tap(
          find.widgetWithIcon(
            NavigationDestination,
            Icons.chat_bubble_outline_rounded,
          ),
        );
        await tester.pumpAndSettle();

        // 2. Verifikasi Search Bar dan Filter Chips ada (Semua, Disematkan, Belum Dibaca)
        expect(find.byKey(const Key('chat_search_input')), findsOneWidget);
        expect(find.byKey(const Key('filter_chat_all')), findsOneWidget);
        expect(find.byKey(const Key('filter_chat_pinned')), findsOneWidget);
        expect(find.byKey(const Key('filter_chat_unread')), findsOneWidget);
        expect(find.text('Semua'), findsOneWidget);
        expect(find.text('Disematkan'), findsOneWidget);
        expect(find.text('Belum Dibaca'), findsOneWidget);
        expect(find.text('Grup'), findsNothing);

        // 3. Pada tab Semua, daftar percakapan muncul
        expect(find.text('Siti Nurhaliza'), findsOneWidget);

        // 4. Pindah ke tab 'Disematkan' saat belum ada chat yang disematkan
        await tester.tap(find.byKey(const Key('filter_chat_pinned')));
        await tester.pumpAndSettle();

        // Muncul empty state khusus Disematkan
        expect(find.text('Belum Ada Obrolan Disematkan'), findsOneWidget);
        expect(
          find.text('Sematkan obrolan penting agar selalu berada di posisi paling atas.'),
          findsOneWidget,
        );
        expect(find.text('Siti Nurhaliza'), findsNothing);

        // 5. Kembali ke tab 'Semua' dan sematkan obrolan Siti Nurhaliza via ChatProvider
        await tester.tap(find.byKey(const Key('filter_chat_all')));
        await tester.pumpAndSettle();
        expect(find.text('Siti Nurhaliza'), findsOneWidget);

        // Akses ChatProvider dari context untuk toggle pin
        final BuildContext context = tester.element(find.byKey(const Key('filter_chat_all')));
        final chatProv = Provider.of<ChatProvider>(context, listen: false);
        await chatProv.togglePin('conv-1');
        await tester.pumpAndSettle();

        // Ikon pin muncul di card
        expect(find.byIcon(Icons.push_pin_rounded), findsWidgets);

        // 6. Masuk lagi ke tab 'Disematkan'
        await tester.tap(find.byKey(const Key('filter_chat_pinned')));
        await tester.pumpAndSettle();

        // Sekarang Siti Nurhaliza muncul di tab Disematkan!
        expect(find.text('Siti Nurhaliza'), findsOneWidget);
        expect(find.text('Belum Ada Obrolan Disematkan'), findsNothing);

        // 7. Lepas sematan
        await chatProv.togglePin('conv-1');
        await tester.pumpAndSettle();

        // Siti Nurhaliza langsung hilang dari tab Disematkan dan muncul Empty State
        expect(find.text('Siti Nurhaliza'), findsNothing);
        expect(find.text('Belum Ada Obrolan Disematkan'), findsOneWidget);

        // 8. Kembali ke tab 'Semua'
        await tester.tap(find.byKey(const Key('filter_chat_all')));
        await tester.pumpAndSettle();

        // Percakapan Siti Nurhaliza tetap tersedia di tab Semua
        expect(find.text('Siti Nurhaliza'), findsOneWidget);

        // 9. Filter ke 'Belum Dibaca'
        await tester.tap(find.byKey(const Key('filter_chat_unread')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('filter_chat_unread')), findsOneWidget);
      },
    );

    testWidgets('InboxScreen supports search filtering', (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const TeamMatchApp(initialRoute: AppRoutes.mainShell));
      await tester.pumpAndSettle();

      await tester.tap(
        find.widgetWithIcon(
          NavigationDestination,
          Icons.chat_bubble_outline_rounded,
        ),
      );
      await tester.pumpAndSettle();

      // Cari "Siti"
      await tester.enterText(
        find.byKey(const Key('chat_search_input')),
        'Siti',
      );
      await tester.pumpAndSettle();

      expect(find.text('Siti Nurhaliza'), findsOneWidget);

      // Clear search
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pumpAndSettle();

      expect(find.text('Siti Nurhaliza'), findsOneWidget);
    });

    testWidgets('InboxScreen options sheet shows Pin and Delete options', (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const TeamMatchApp(initialRoute: AppRoutes.mainShell));
      await tester.pumpAndSettle();

      await tester.tap(
        find.widgetWithIcon(
          NavigationDestination,
          Icons.chat_bubble_outline_rounded,
        ),
      );
      await tester.pumpAndSettle();

      final sitiCard = find.byKey(const Key('chat_card_conv-1'));
      expect(sitiCard, findsOneWidget);

      // Buka opsi obrolan via more_vert button pada card
      final moreButton = find.descendant(
        of: sitiCard,
        matching: find.byIcon(Icons.more_vert_rounded),
      );
      expect(moreButton, findsOneWidget);
      await tester.tap(moreButton);
      await tester.pumpAndSettle();

      // Verifikasi bottom sheet terbuka dengan aksi pin dan delete
      expect(find.byKey(const Key('action_pin_conversation')), findsOneWidget);
      expect(find.byKey(const Key('action_delete_conversation')), findsOneWidget);
      expect(find.text('Sematkan Obrolan (Pin)'), findsOneWidget);
      expect(find.text('Hapus Percakapan'), findsOneWidget);
    });
  });
}
