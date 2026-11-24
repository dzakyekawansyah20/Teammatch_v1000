import 'session_vault_stub.dart'
    if (dart.library.html) 'session_vault_web.dart';

class SessionVault {
  static Future<void> saveSession(String jsonString) =>
      SessionVaultImpl.saveSession(jsonString);

  static Future<String?> getSession() => SessionVaultImpl.getSession();

  static Future<void> clearSession() => SessionVaultImpl.clearSession();
}
