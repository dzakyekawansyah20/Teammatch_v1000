import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_match_mobile/core/session/session_vault.dart';
import 'package:team_match_mobile/features/auth/domain/models/user_account.dart';
import 'package:team_match_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:team_match_mobile/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:team_match_mobile/features/profile/data/repositories/api_profile_repository.dart';

class SessionAwareAuthRepo extends MockAuthRepository {
  UserAccount? _activeUser;

  SessionAwareAuthRepo() {
    _activeUser = null; // Mulai tanpa user default untuk menguji login & refresh
  }

  @override
  Future<UserAccount?> getCurrentUser() async {
    if (_activeUser != null) return _activeUser;
    final saved = await SessionVault.getSession();
    if (saved != null && saved.isNotEmpty) {
      _activeUser = UserAccount.fromJson(jsonDecode(saved));
      return _activeUser;
    }
    return null;
  }

  @override
  Future<UserAccount> login(String email, String password) async {
    final user = await super.login(email, password);
    _activeUser = user;
    await SessionVault.saveSession(jsonEncode(user.toJson()));
    return user;
  }

  @override
  Future<void> logout() async {
    _activeUser = null;
    await SessionVault.clearSession();
    await super.logout();
  }
}

void main() {
  group('Session Vault & Auth Lifecycle Tests', () {
    setUp(() async {
      await SessionVault.clearSession();
    });

    tearDown(() async {
      await SessionVault.clearSession();
    });

    test('1. SessionVault can save, retrieve, and clear session', () async {
      expect(await SessionVault.getSession(), isNull);

      final dummyUser = {
        'id': '101',
        'email': 'budi@student.ac.id',
        'student_profile_id': '101',
        'role': 'student',
        'created_at': DateTime.now().toIso8601String(),
      };

      await SessionVault.saveSession(jsonEncode(dummyUser));
      final retrieved = await SessionVault.getSession();
      expect(retrieved, isNotNull);

      final parsed = jsonDecode(retrieved!);
      expect(parsed['email'], 'budi@student.ac.id');

      await SessionVault.clearSession();
      expect(await SessionVault.getSession(), isNull);
    });

    test('2. Sesi baru: AuthProvider starts unauthenticated (requires login)', () async {
      final repo = SessionAwareAuthRepo();
      final profileRepo = ApiProfileRepository();
      final provider = AuthProvider(
        authRepository: repo,
        profileRepository: profileRepo,
      );

      // Tunggu inisialisasi sesi
      await Future.delayed(const Duration(milliseconds: 150));

      expect(provider.isAuthenticated, isFalse);
      expect(provider.currentUser, isNull);
    });

    test('3. Login menyimpan sesi dan mengubah status menjadi authenticated', () async {
      final repo = SessionAwareAuthRepo();
      final profileRepo = ApiProfileRepository();
      final provider = AuthProvider(
        authRepository: repo,
        profileRepository: profileRepo,
      );

      await Future.delayed(const Duration(milliseconds: 150));

      final success = await provider.login(
        'ahmad.fauzan@student.ac.id',
        'demo12345',
      );

      expect(success, isTrue);
      expect(provider.isAuthenticated, isTrue);
      expect(provider.currentUser?.email, 'ahmad.fauzan@student.ac.id');

      // Pastikan tersimpan di SessionVault
      final storedSession = await SessionVault.getSession();
      expect(storedSession, isNotNull);
      expect(storedSession, contains('ahmad.fauzan@student.ac.id'));
    });

    test('4. Refresh aplikasi: AuthProvider memulihkan sesi dan tetap login', () async {
      // 1. Simulasikan login sebelumnya
      final repo1 = SessionAwareAuthRepo();
      final profileRepo = ApiProfileRepository();
      final provider1 = AuthProvider(
        authRepository: repo1,
        profileRepository: profileRepo,
      );

      await Future.delayed(const Duration(milliseconds: 150));
      await provider1.login('siti.nurhaliza@student.ac.id', 'demo12345');
      expect(provider1.isAuthenticated, isTrue);

      // 2. Simulasikan refresh halaman / rebuild (provider baru diinisialisasi ulang)
      final repo2 = SessionAwareAuthRepo();
      final provider2 = AuthProvider(
        authRepository: repo2,
        profileRepository: profileRepo,
      );

      // Tunggu initSession selesai
      await Future.delayed(const Duration(milliseconds: 250));

      expect(provider2.isAuthenticated, isTrue);
      expect(provider2.currentUser?.email, 'siti.nurhaliza@student.ac.id');
    });

    test('5. Penutupan sesi / logout menghapus sesi dan mewajibkan login kembali', () async {
      final repo = SessionAwareAuthRepo();
      final profileRepo = ApiProfileRepository();
      final provider = AuthProvider(
        authRepository: repo,
        profileRepository: profileRepo,
      );

      await Future.delayed(const Duration(milliseconds: 150));
      await provider.login('budi.santoso@student.ac.id', 'demo12345');
      expect(provider.isAuthenticated, isTrue);

      // Logout
      await provider.logout();
      expect(provider.isAuthenticated, isFalse);
      expect(provider.currentUser, isNull);
      expect(await SessionVault.getSession(), isNull);

      // Setelah logout jika aplikasi dibuka kembali dalam sesi baru
      final repoAfter = SessionAwareAuthRepo();
      final providerAfter = AuthProvider(
        authRepository: repoAfter,
        profileRepository: profileRepo,
      );
      await Future.delayed(const Duration(milliseconds: 200));

      expect(providerAfter.isAuthenticated, isFalse);
    });
  });
}
