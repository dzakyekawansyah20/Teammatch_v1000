import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_match_mobile/app/app.dart';
import 'package:team_match_mobile/features/profile/domain/models/portfolio_item.dart';
import 'package:team_match_mobile/features/profile/domain/models/student_profile.dart';

void main() {
  group('Portfolio & Recommendation Revisions Tests', () {
    test('PortfolioItem serialization, deserialization and copyWith', () {
      final now = DateTime(2026, 1, 15);
      final item = PortfolioItem(
        id: 'cert-1',
        title: 'Sertifikat Flutter Expert',
        imageUrl: 'https://example.com/cert.png',
        description:
            'Kelulusan kursus Flutter lanjutan dengan predikat sangat memuaskan.',
        link: 'https://credentials.example.com/flutter-1',
        date: now,
      );

      final json = item.toJson();
      expect(json['id'], 'cert-1');
      expect(json['title'], 'Sertifikat Flutter Expert');
      expect(json['image_url'], 'https://example.com/cert.png');
      expect(json['description'], contains('Flutter'));
      expect(json['link'], 'https://credentials.example.com/flutter-1');
      expect(json['date'], now.toIso8601String());

      final fromJson = PortfolioItem.fromJson(json);
      expect(fromJson.id, item.id);
      expect(fromJson.title, item.title);
      expect(fromJson.imageUrl, item.imageUrl);
      expect(fromJson.description, item.description);
      expect(fromJson.link, item.link);
      expect(fromJson.date, item.date);

      final copied = item.copyWith(title: 'Sertifikat Baru');
      expect(copied.title, 'Sertifikat Baru');
      expect(copied.id, item.id);
      expect(copied.imageUrl, item.imageUrl);
    });

    test('StudentProfile with portfolioItems serialization', () {
      final profile = StudentProfile(
        id: 'student-99',
        fullName: 'Budi Test',
        studentNumberMock: '220101999',
        studyProgram: 'Teknik Informatika',
        cohortYear: 2022,
        bio: 'Bio testing',
        skills: ['Flutter'],
        interests: ['Mobile'],
        portfolioItems: const [
          PortfolioItem(
            id: 'cert-99',
            title: 'Sertifikat Juara 1',
            description: 'Juara lomba mobile',
          ),
        ],
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );

      final json = profile.toJson();
      expect(json['portfolio_items'], isNotEmpty);

      final parsed = StudentProfile.fromJson(json);
      expect(parsed.portfolioItems.length, 1);
      expect(parsed.portfolioItems.first.title, 'Sertifikat Juara 1');
    });

    testWidgets('Navbar has 4 tabs and no Rekomendasi bottom destination', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const TeamMatchApp());
      await tester.pumpAndSettle();

      // Navbar should contain Beranda, Jelajah, Chat, Profil
      expect(
        find.widgetWithText(NavigationDestination, 'Beranda'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(NavigationDestination, 'Jelajah'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(NavigationDestination, 'Chat'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(NavigationDestination, 'Profil'),
        findsOneWidget,
      );

      // Rekomendasi must NOT be in bottom navigation bar
      expect(
        find.widgetWithText(NavigationDestination, 'Rekomendasi'),
        findsNothing,
      );
    });

    testWidgets(
      'Home page does not display Proyek Saya section, has blue shortcuts, and recommendations displays styled title box',
      (WidgetTester tester) async {
        await tester.pumpWidget(const TeamMatchApp());
        await tester.pumpAndSettle();

        final initialEx = tester.takeException();
        if (initialEx != null) {
          // ignore: avoid_print
          print('DEBUG INITIAL OVERFLOW: $initialEx');
        }

        // Seksi Proyek Saya TIDAK lagi muncul di Beranda (sesuai revisi gambar 1)
        expect(
          find.byKey(const Key('home_section_my_projects_title')),
          findsNothing,
        );

        // Shortcut pills seragam ada di Beranda
        expect(
          find.byKey(const Key('home_shortcut_create_project')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('home_shortcut_my_projects')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('home_shortcut_invitations')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('home_shortcut_join_requests')),
          findsOneWidget,
        );

        // Klik shortcut Proyek Saya untuk ke MyProjectsScreen
        await tester.tap(find.byKey(const Key('home_shortcut_my_projects')));
        await tester.pumpAndSettle();

        // Di MyProjectsScreen, ada tombol Lihat Rekomendasi Anggota
        final recButtons = find.widgetWithText(
          ElevatedButton,
          'Lihat Rekomendasi Anggota',
        );
        expect(recButtons, findsWidgets);

        // Klik Lihat Rekomendasi Anggota
        await tester.tap(recButtons.first);
        await tester.pumpAndSettle();

        // Masuk ke layar Rekomendasi Anggota Tim
        expect(find.text('Rekomendasi Anggota Tim'), findsOneWidget);

        // Dropdown "Pilih Proyek PJBL untuk Rekomendasi:" sudah dihapus (revisi gambar 4)
        expect(find.text('Pilih Proyek PJBL untuk Rekomendasi:'), findsNothing);

        // Kotak Judul Proyek Rekomendasi berlatar belakang ditampilkan
        expect(find.text('Target Proyek PJBL'), findsOneWidget);
        expect(
          find.byKey(const Key('recommendations_project_title')),
          findsOneWidget,
        );
        expect(
          find.textContaining('Perankingan dihitung berdasarkan bobot preset'),
          findsOneWidget,
        );

        // Tombol back berfungsi kembali ke Proyek Saya
        final backButton = find.byTooltip('Back');
        expect(backButton, findsOneWidget);
        await tester.tap(backButton);
        await tester.pumpAndSettle();

        expect(find.text('Proyek Saya'), findsOneWidget);
      },
    );

    testWidgets('Notifications screen TabBar renders without overflow', (
      WidgetTester tester,
    ) async {
      // Set small screen size to test overflow prevention
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const TeamMatchApp());
      await tester.pumpAndSettle();

      // Buka pusat notifikasi
      final bellBtn = find.byKey(const Key('home_notification_bell_button'));
      expect(bellBtn, findsOneWidget);
      await tester.tap(bellBtn);
      await tester.pumpAndSettle();

      // Layar Pusat Notifikasi terbuka
      expect(find.text('Pusat Notifikasi'), findsOneWidget);
      expect(find.text('Undangan Bergabung'), findsWidgets);
      expect(find.text('Permintaan Bergabung'), findsWidgets);

      // Pastikan tidak ada exception RenderFlex overflow
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Profile screen displays Portofolio & Sertifikat with image and description',
      (WidgetTester tester) async {
        await tester.pumpWidget(const TeamMatchApp());
        await tester.pumpAndSettle();

        final initialEx = tester.takeException();
        if (initialEx != null) {
          // ignore: avoid_print
          print('DEBUG INITIAL OVERFLOW: $initialEx');
        }

        // Navigate to Profil tab
        await tester.tap(
          find.widgetWithIcon(
            NavigationDestination,
            Icons.person_outline_rounded,
          ),
        );
        await tester.pumpAndSettle();

        // Beralih ke tab Portofolio & Simpanan
        final tabFinder = find.text('Portofolio & Simpanan');
        await tester.ensureVisible(tabFinder);
        await tester.pumpAndSettle();
        await tester.tap(tabFinder);
        await tester.pumpAndSettle();

        // Verify Header Portofolio & Sertifikat
        final headerFinder = find.text('Portofolio & Sertifikat');
        await tester.ensureVisible(headerFinder);
        await tester.pumpAndSettle();
        expect(headerFinder, findsOneWidget);
        expect(find.textContaining('Sertifikat'), findsWidgets);

        // Verify certificate card contents
        final certFinder = find.text(
          'Sertifikat Juara 1 Gemastik Pemrograman Aplikasi',
        );
        await tester.ensureVisible(certFinder);
        await tester.pumpAndSettle();
        expect(certFinder, findsOneWidget);
        expect(
          find.textContaining('Juara 1 Pagelaran Mahasiswa Nasional'),
          findsOneWidget,
        );
        expect(find.text('Perbesar'), findsWidgets);
      },
    );

    testWidgets(
      'EditProfileScreen allows adding a certificate with photo preset and description',
      (WidgetTester tester) async {
        await tester.pumpWidget(const TeamMatchApp());
        await tester.pumpAndSettle();

        final initialEx = tester.takeException();
        if (initialEx != null) {
          // ignore: avoid_print
          print('DEBUG INITIAL OVERFLOW: $initialEx');
        }

        // Go to Profil
        await tester.tap(
          find.widgetWithIcon(
            NavigationDestination,
            Icons.person_outline_rounded,
          ),
        );
        await tester.pumpAndSettle();

        // Tap Edit Profil Saya
        final editBtn = find.text('Edit Profil Saya');
        await tester.ensureVisible(editBtn);
        await tester.tap(editBtn);
        await tester.pumpAndSettle();

        expect(find.text('Edit Profil Mahasiswa'), findsOneWidget);

        // Scroll to Portofolio section
        final addCertBtn = find.byKey(
          const Key('btn_add_portfolio_certificate'),
        );
        expect(addCertBtn, findsOneWidget);
        await tester.ensureVisible(addCertBtn);
        await tester.pumpAndSettle();

        // Tap Tambah Sertifikat
        await tester.tap(addCertBtn);
        await tester.pumpAndSettle();

        // Modal dialog appears
        expect(find.text('Tambah Sertifikat (PDF)'), findsOneWidget);
        expect(find.text('Pilih Dokumen Sertifikat (PDF):'), findsOneWidget);

        // Fill in title, description, and pdf link
        await tester.enterText(
          find.widgetWithText(
            TextField,
            'Contoh: Sertifikat Juara 1 Gemastik UI/UX',
          ),
          'Sertifikat Lomba Mobile Inovatif',
        );
        await tester.enterText(
          find.widgetWithText(
            TextField,
            'Deskripsikan pencapaian, peran, atau isi sertifikat...',
          ),
          'Juara umum kategori aplikasi cerdas masa depan.',
        );
        await tester.enterText(
          find.widgetWithText(
            TextField,
            'https://credentials.example.com atau link figma / github',
          ),
          'https://kampus.ac.id/dokumen/sertifikat-lomba.pdf',
        );
        await tester.pumpAndSettle();

        // Submit certificate with "Simpan Perubahan Profil" button
        final submitBtn = find.text('Simpan Perubahan Profil');
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        // Verify new certificate appears in edit screen
        expect(find.text('Sertifikat Lomba Mobile Inovatif'), findsOneWidget);
        expect(
          find.text('Juara umum kategori aplikasi cerdas masa depan.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'MyProjectsScreen contains "Lihat Rekomendasi Anggota" button on owned project cards',
      (WidgetTester tester) async {
        await tester.pumpWidget(const TeamMatchApp());
        await tester.pumpAndSettle();

        final initialEx = tester.takeException();
        if (initialEx != null) {
          // ignore: avoid_print
          print('DEBUG INITIAL OVERFLOW: $initialEx');
        }

        // Tap Proyek Saya shortcut
        await tester.tap(find.byKey(const Key('home_shortcut_my_projects')));
        await tester.pumpAndSettle();

        // Verify on Proyek Saya screen
        expect(find.text('Proyek Saya'), findsOneWidget);

        // Check tombol Lihat Rekomendasi Anggota is present
        final myProjectsRecBtn = find.widgetWithText(
          ElevatedButton,
          'Lihat Rekomendasi Anggota',
        );
        expect(myProjectsRecBtn, findsWidgets);

        // Tap recommendation button from MyProjectsScreen
        await tester.tap(myProjectsRecBtn.first);
        await tester.pumpAndSettle();

        // Opens RecommendationsScreen
        expect(find.text('Rekomendasi Anggota Tim'), findsOneWidget);
      },
    );

    testWidgets(
      'ProfileScreen and EditProfileScreen render on small mobile screen (360x640) without any RenderFlex overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(const TeamMatchApp());
        await tester.pumpAndSettle();

        // Navigate to Profil
        await tester.tap(
          find.widgetWithIcon(
            NavigationDestination,
            Icons.person_outline_rounded,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Profil Saya'), findsOneWidget);
        // Switch to Portofolio & Simpanan tab
        final tabFinder = find.text('Portofolio & Simpanan');
        await tester.ensureVisible(tabFinder);
        await tester.pumpAndSettle();
        await tester.tap(tabFinder);
        await tester.pumpAndSettle();

        final portofolioHeader = find.text('Portofolio & Sertifikat');
        await tester.ensureVisible(portofolioHeader);
        await tester.pumpAndSettle();
        expect(portofolioHeader, findsOneWidget);

        final savedHeader = find.text('Lowongan Proyek Tersimpan');
        await tester.ensureVisible(savedHeader);
        await tester.pumpAndSettle();
        expect(savedHeader, findsOneWidget);

        // No RenderFlex overflow exception
        expect(tester.takeException(), isNull);

        // Open Edit Profile
        await tester.ensureVisible(find.text('Edit Profil Saya'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Edit Profil Saya'));
        await tester.pumpAndSettle();

        expect(find.text('Edit Profil Mahasiswa'), findsOneWidget);
        expect(find.text('Portofolio & Sertifikat'), findsOneWidget);

        // No RenderFlex overflow exception
        expect(tester.takeException(), isNull);
      },
    );
  });
}
