import 'dart:convert';
import '../../../../core/network/api_service.dart';
import '../../../../core/session/session_vault.dart';
import '../../domain/models/user_account.dart';
import '../../domain/repositories/auth_repository.dart';

class ApiAuthRepository implements AuthRepository {
  UserAccount? _currentUser;

  @override
  Future<UserAccount?> getCurrentUser() async {
    if (_currentUser != null) {
      return _currentUser;
    }

    try {
      final rawSession = await SessionVault.getSession();
      if (rawSession != null && rawSession.isNotEmpty) {
        final Map<String, dynamic> data = jsonDecode(rawSession);
        _currentUser = UserAccount.fromJson(data);
        return _currentUser;
      }
    } catch (_) {}

    return null;
  }

  @override
  Future<UserAccount> login(String email, String password) async {
    final response = await ApiService.post('/login', {
      'email': email.trim(),
      'password': password,
    });

    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Login gagal');
    }

    final data = Map<String, dynamic>.from(response['data']);

    _currentUser = UserAccount.fromJson(data);

    try {
      await SessionVault.saveSession(jsonEncode(_currentUser!.toJson()));
    } catch (_) {}

    return _currentUser!;
  }

  @override
  Future<UserAccount> register({
    required String email,
    required String password,
    required String fullName,
    required String studentNumber,
    required String studyProgram,
    required int cohortYear,
  }) async {
    throw Exception('Registrasi API belum tersedia');
  }

  @override
  Future<UserAccount> switchDemoUser(String userId) async {
    throw Exception('Akun demo tidak tersedia pada autentikasi API');
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
    try {
      await SessionVault.clearSession();
    } catch (_) {}
  }
}

