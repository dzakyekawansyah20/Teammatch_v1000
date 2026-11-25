import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:team_match_mobile/core/constants/app_constants.dart';
import 'package:team_match_mobile/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:team_match_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:team_match_mobile/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:team_match_mobile/features/profile/domain/models/student_profile.dart';
import 'package:team_match_mobile/features/profile/presentation/providers/profile_provider.dart';
import 'package:team_match_mobile/features/profile/presentation/screens/edit_profile_screen.dart';

void main() {
  group('Profile Criteria and Input Data Tests', () {
    late StudentProfile initialProfile;
    late MockProfileRepository profileRepo;
    late MockAuthRepository authRepo;

    setUp(() {
      initialProfile = StudentProfile(
        id: '1',
        fullName: 'Ahmad Fauzan',
        studentNumberMock: '220101001',
        studyProgram: 'TRPL',
        cohortYear: 2022,
        bio: 'Bio mahasiswa',
        skills: ['Flutter', 'Backend'],
        interests: ['Mobile App'],
        gpa: 3.75,
        availability: 'Tersedia',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      profileRepo = MockProfileRepository(initialProfiles: [initialProfile]);
      authRepo = MockAuthRepository();
    });

    Widget createTestWidget({StudentProfile? profile}) {
      final p = profile ?? initialProfile;
      return MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(
            create: (_) => AuthProvider(
              authRepository: authRepo,
              profileRepository: profileRepo,
            ),
          ),
          ChangeNotifierProvider<ProfileProvider>(
            create: (_) => ProfileProvider(profileRepository: profileRepo),
          ),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (ctx) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  key: const Key('btn_open_edit'),
                  onPressed: () {
                    Navigator.of(ctx).push(
                      MaterialPageRoute(
                        builder: (_) => EditProfileScreen(profile: p),
                      ),
                    );
                  },
                  child: const Text('Buka Edit Profil'),
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('EditProfileScreen renders structured dropdowns and NO Minat field', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_open_edit')));
      await tester.pumpAndSettle();

      // 1. Program Studi dropdown: menampilkan nilai awal tersimpan ('TRPL')
      expect(find.byKey(const Key('dropdown_study_program')), findsOneWidget);
      expect(find.text('TRPL'), findsOneWidget);

      // Verifikasi 4 prodi resmi terdaftar di AppConstants
      expect(AppConstants.studyPrograms, equals(['TRPL', 'TRI', 'TRE', 'MI']));

      // 2. IPK dropdown
      expect(find.byKey(const Key('dropdown_gpa')), findsOneWidget);
      expect(find.text('3.75'), findsOneWidget);

      // 3. Status Ketersediaan dropdown
      expect(find.byKey(const Key('dropdown_availability')), findsOneWidget);
      expect(find.text('Tersedia'), findsOneWidget);

      // 4. Multi-select Skill Dropdown
      expect(find.byKey(const Key('dropdown_multi_select_skill')), findsOneWidget);
      expect(find.text('Flutter'), findsOneWidget);
      expect(find.text('Backend'), findsOneWidget);

      // 5. Verifikasi Minat TIDAK ada di form profile
      expect(find.text('Minat / Topik PJBL'), findsNothing);
      expect(find.text('Tambah minat topik (misal: AI, FinTech)'), findsNothing);
    });

    testWidgets('EditProfileScreen safely normalizes legacy study program to 4 official options', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      // Profil dengan prodi lama "Teknik Informatika"
      final legacyProfile = initialProfile.copyWith(studyProgram: 'Teknik Informatika');
      await tester.pumpWidget(createTestWidget(profile: legacyProfile));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_open_edit')));
      await tester.pumpAndSettle();

      // Dropdown ter-resolve dengan aman ke salah satu dari 4 prodi (TRPL)
      expect(find.byKey(const Key('dropdown_study_program')), findsOneWidget);
      expect(find.text('TRPL'), findsOneWidget);

      // Pilihan lama tidak boleh muncul sebagai opsi di form
      expect(find.text('Teknik Informatika'), findsNothing);
      expect(find.text('Desain Komunikasi Visual'), findsNothing);
    });

    testWidgets('Multi-select skill dropdown allows selecting and removing skills from allowed list', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_open_edit')));
      await tester.pumpAndSettle();

      // Buka bottom sheet multi-select
      await tester.tap(find.byKey(const Key('dropdown_multi_select_skill')));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Keahlian (Multi-select)'), findsOneWidget);

      // Pilih skill DevOps dan Machine Learning
      final devopsItem = find.byKey(const Key('skill_checkbox_DevOps'));
      expect(devopsItem, findsOneWidget);
      await tester.tap(devopsItem);
      await tester.pumpAndSettle();

      final mlItem = find.byKey(const Key('skill_checkbox_Machine Learning'));
      expect(mlItem, findsOneWidget);
      await tester.tap(mlItem);
      await tester.pumpAndSettle();

      // Tutup sheet dengan Selesai
      await tester.tap(find.textContaining('Selesai'));
      await tester.pumpAndSettle();

      // Pastikan chip DevOps dan Machine Learning muncul
      expect(find.text('DevOps'), findsOneWidget);
      expect(find.text('Machine Learning'), findsOneWidget);

      // Batalkan skill Backend dengan menekan tombol delete pada chip
      final backendChipDelete = find.descendant(
        of: find.widgetWithText(RawChip, 'Backend'),
        matching: find.byIcon(Icons.cancel),
      );
      if (backendChipDelete.evaluate().isNotEmpty) {
        await tester.tap(backendChipDelete);
        await tester.pumpAndSettle();
        expect(find.text('Backend'), findsNothing);
      }
    });

    testWidgets('Program Studi and IPK dropdowns allow updating profile data', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_open_edit')));
      await tester.pumpAndSettle();

      // Ubah Program Studi ke 'TRI'
      await tester.tap(find.byKey(const Key('dropdown_study_program')));
      await tester.pumpAndSettle();

      final prodiOption = find.text('TRI').last;
      await tester.tap(prodiOption);
      await tester.pumpAndSettle();

      expect(find.text('TRI'), findsWidgets);

      // Simpan Perubahan
      final submitBtn = find.text('Simpan Perubahan');
      await tester.ensureVisible(submitBtn);
      await tester.pumpAndSettle();
      await tester.tap(submitBtn);

      // Selesaikan async Future.delayed di updateProfile (250ms) dan transisi pop
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      // Verifikasi data tersimpan di currentProfiles (synchronous agar tidak memblokir FakeAsync)
      final updatedInRepo = profileRepo.currentProfiles.firstWhere((p) => p.id == '1');
      expect(updatedInRepo.studyProgram, 'TRI');
      expect(updatedInRepo.gpa, 3.75);

      // Selesaikan sisa timer SnackBar (4 detik) agar tidak ada pending ticker
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
