import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:team_match_mobile/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:team_match_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:team_match_mobile/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:team_match_mobile/features/projects/data/repositories/mock_join_request_repository.dart';
import 'package:team_match_mobile/features/projects/data/repositories/mock_project_repository.dart';
import 'package:team_match_mobile/features/projects/presentation/providers/project_provider.dart';
import 'package:team_match_mobile/features/projects/presentation/screens/project_form_screen.dart';

void main() {
  Widget buildTestableWidget() {
    final authRepo = MockAuthRepository();
    final profileRepo = MockProfileRepository();
    final projectRepo = MockProjectRepository();
    final joinReqRepo = MockJoinRequestRepository();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            authRepository: authRepo,
            profileRepository: profileRepo,
          ),
        ),
        ChangeNotifierProvider<ProjectProvider>(
          create: (_) => ProjectProvider(
            projectRepository: projectRepo,
            joinRequestRepository: joinReqRepo,
          ),
        ),
      ],
      child: const MaterialApp(home: ProjectFormScreen()),
    );
  }

  group('ProjectFormScreen Revisions Tests', () {
    testWidgets('1. Member slots is a text field accepting numbers only', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      final quotaField = find.widgetWithText(
        TextFormField,
        '3', // default value
      );
      expect(quotaField, findsOneWidget);

      // Enter a new number
      await tester.enterText(quotaField, '5');
      await tester.pumpAndSettle();

      expect(find.text('5'), findsOneWidget);
    });

    testWidgets(
      '2. Keahlian yang dibutuhkan allows typing skill, count, adding via +, and deleting',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(buildTestableWidget());
        await tester.pumpAndSettle();

        // Check header and initial mock items
        expect(find.text('Keahlian Yang Dibutuhkan'), findsOneWidget);
        expect(find.text('Backend'), findsOneWidget);
        expect(find.text('2 Orang'), findsWidgets);
        expect(find.text('UIUX'), findsOneWidget);

        // Enter new skill 'DevOps' with count '3'
        final skillInput = find.byKey(const Key('skill_input_field'));
        final countInput = find.byKey(const Key('skill_count_field'));
        final addButton = find.byKey(const Key('add_skill_slot_button'));

        await tester.enterText(skillInput, 'DevOps');
        await tester.enterText(countInput, '3');
        await tester.pumpAndSettle();

        await tester.tap(addButton);
        await tester.pumpAndSettle();

        expect(find.text('DevOps'), findsOneWidget);
        expect(find.text('3 Orang'), findsOneWidget);

        // Delete 'Backend'
        final deleteBackend = find.byKey(const Key('delete_skill_Backend'));
        expect(deleteBackend, findsOneWidget);
        await tester.tap(deleteBackend);
        await tester.pumpAndSettle();

        expect(find.text('Backend'), findsNothing);
      },
    );

    testWidgets('3. Target Program Studi has TRPL, TRI, TRE, MI chips', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('prog_chip_TRPL')), findsOneWidget);
      expect(find.byKey(const Key('prog_chip_TRI')), findsOneWidget);
      expect(find.byKey(const Key('prog_chip_TRE')), findsOneWidget);
      expect(find.byKey(const Key('prog_chip_MI')), findsOneWidget);

      // Tap TRE to select it
      await tester.tap(find.byKey(const Key('prog_chip_TRE')));
      await tester.pumpAndSettle();

      final FilterChip treChip = tester.widget(
        find.byKey(const Key('prog_chip_TRE')),
      );
      expect(treChip.selected, isTrue);
    });

    testWidgets('4. SAW criteria auto-balancing keeps total strictly 100%', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('Total: 100%'), findsOneWidget);

      // Find first slider and check divisions
      final sliders = find.byType(Slider);
      expect(sliders, findsWidgets);
      final firstSlider = tester.widget<Slider>(sliders.first);
      expect(firstSlider.divisions, equals(20));

      await tester.drag(sliders.first, const Offset(60, 0));
      await tester.pumpAndSettle();

      // Total must remain 100%!
      expect(find.text('Total: 100%'), findsOneWidget);

      // Verify all criteria percentage texts are multiples of 5%
      final percentTexts = find.byWidgetPredicate((widget) {
        if (widget is Text &&
            widget.data != null &&
            widget.data!.endsWith('%')) {
          final data = widget.data!;
          if (!data.startsWith('Total')) {
            final numVal = int.tryParse(data.replaceAll('%', ''));
            if (numVal != null) {
              expect(
                numVal % 5,
                equals(0),
                reason: '$numVal% is not a multiple of 5%',
              );
              return true;
            }
          }
        }
        return false;
      });
      expect(percentTexts, findsWidgets);
    });

    testWidgets('5. Field Angkatan is removed from ProjectFormScreen and not required', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      // Pastikan label "Target Tahun Angkatan" tidak ada
      expect(find.text('Target Tahun Angkatan'), findsNothing);

      // Pastikan chip opsi angkatan tidak ada di form
      expect(find.text('Angkatan 2021'), findsNothing);
      expect(find.text('Angkatan 2022'), findsNothing);
      expect(find.text('Angkatan 2023'), findsNothing);
      expect(find.text('Angkatan 2024'), findsNothing);

      // Pastikan field lain tetap ada
      expect(find.text('Judul Proyek PJBL'), findsOneWidget);
      expect(find.text('Deskripsi Rencana Proyek'), findsOneWidget);
      expect(find.text('Kategori Proyek'), findsOneWidget);
      expect(find.text('Target Program Studi'), findsOneWidget);
      expect(find.text('Prioritas Rekomendasi'), findsOneWidget);
    });

    testWidgets('6. Poster upload area opens bottom sheet and displays gallery button', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      final uploadArea = find.text('Upload Poster / Pamflet Lowongan (Opsional)');
      expect(uploadArea, findsOneWidget);

      await tester.ensureVisible(uploadArea);
      await tester.tap(uploadArea);
      await tester.pumpAndSettle();

      expect(find.text('Poster / Pamflet Lowongan'), findsOneWidget);
      expect(find.text('Pilih dari Galeri Foto HP'), findsOneWidget);
      expect(find.text('Atau masukkan URL gambar / pamflet online:'), findsOneWidget);

      // Close modal
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('Poster / Pamflet Lowongan'), findsNothing);
    });

    testWidgets('7. Project with existing poster renders preview with edit/delete buttons', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final authRepo = MockAuthRepository();
      final profileRepo = MockProfileRepository();
      final projectRepo = MockProjectRepository();
      final joinReqRepo = MockJoinRequestRepository();

      final projects = await projectRepo.getProjects();
      final projectWithPoster = projects.first.copyWith(
        posterUrl: 'uploads/project-posters/poster_1795674497_UUAkWAs1.png',
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthProvider>(
              create: (_) => AuthProvider(
                authRepository: authRepo,
                profileRepository: profileRepo,
              ),
            ),
            ChangeNotifierProvider<ProjectProvider>(
              create: (_) => ProjectProvider(
                projectRepository: projectRepo,
                joinRequestRepository: joinReqRepo,
              ),
            ),
          ],
          child: MaterialApp(home: ProjectFormScreen(project: projectWithPoster)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ganti Poster'), findsOneWidget);
      expect(find.byTooltip('Hapus Poster'), findsOneWidget);

      // Tap Hapus Poster
      await tester.tap(find.byTooltip('Hapus Poster'));
      await tester.pumpAndSettle();

      expect(find.text('Upload Poster / Pamflet Lowongan (Opsional)'), findsOneWidget);
    });
  });
}
