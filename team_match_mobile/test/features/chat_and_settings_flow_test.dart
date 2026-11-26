import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_match_mobile/app/app.dart';

void main() {
  group('Chat & Settings Flow Tests', () {
    testWidgets('InboxScreen displays conversations and navigates to ChatRoom', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const TeamMatchApp());
      await tester.pumpAndSettle();

      // Go to Chat Tab in bottom navigation
      await tester.tap(
        find.widgetWithIcon(
          NavigationDestination,
          Icons.chat_bubble_outline_rounded,
        ),
      );
      await tester.pumpAndSettle();

      // Verify InboxScreen UI
      expect(find.text('Percakapan Privat (Demo)'), findsOneWidget);
      expect(
        find.textContaining('Demo Chat 1-on-1: Diskusi langsung'),
        findsOneWidget,
      );

      // Verify conversation item exists
      final conversationTile = find.byType(ListTile);
      expect(conversationTile, findsWidgets);

      // Tap on the first conversation
      await tester.tap(conversationTile.first);
      await tester.pumpAndSettle();

      // Verify ChatRoomScreen
      expect(
        find.textContaining(
          'Mode Demo: Pesan 1-on-1 ini disimpan di memori sesi lokal aplikasi.',
        ),
        findsOneWidget,
      );
      expect(find.byType(TextField), findsOneWidget);

      // Send a new message
      await tester.enterText(
        find.byType(TextField),
        'Halo ini pesan tes otomatis dari tester Flutter!',
      );
      await tester.pumpAndSettle();

      // Tap send icon button
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      // Verify message is visible in chat history
      expect(
        find.text('Halo ini pesan tes otomatis dari tester Flutter!'),
        findsOneWidget,
      );

      // Test quick reply chip
      final quickChip = find.text('Halo! Tertarik kolaborasi di proyek ini?');
      expect(quickChip, findsOneWidget);
      await tester.tap(quickChip);
      await tester.pumpAndSettle();

      // Verify text was inserted in TextField
      expect(
        find.text('Halo! Tertarik kolaborasi di proyek ini?'),
        findsWidgets,
      );

      // Pop back to Inbox
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Percakapan Privat (Demo)'), findsOneWidget);
    });

    testWidgets(
      'ProfileScreen has cleaned action bar with logout only, no Demo Hub or Switcher',
      (WidgetTester tester) async {
        await tester.pumpWidget(const TeamMatchApp());
        await tester.pumpAndSettle();

        // Go to Profile Tab
        await tester.tap(
          find.widgetWithIcon(
            NavigationDestination,
            Icons.person_outline_rounded,
          ),
        );
        await tester.pumpAndSettle();

        // Verify Demo Hub and Ganti Akun Demo are removed from Profile
        expect(find.byIcon(Icons.settings_outlined), findsNothing);
        expect(find.byIcon(Icons.swap_horiz_rounded), findsNothing);
        expect(find.text('Pengaturan & Demo Hub'), findsNothing);
        expect(find.text('Ganti Akun Demo'), findsNothing);
        expect(find.text('Buka Pengaturan & Demo Switcher'), findsNothing);

        // Verify Logout and Profile content remain intact
        expect(find.byIcon(Icons.logout_rounded), findsOneWidget);
        expect(find.text('Profil Saya'), findsOneWidget);
        expect(find.text('Edit Profil Saya'), findsOneWidget);
      },
    );
  });
}
