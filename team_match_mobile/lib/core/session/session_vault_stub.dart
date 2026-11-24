class SessionVaultImpl {
  static String? _inMemorySession;

  static Future<void> saveSession(String jsonString) async {
    _inMemorySession = jsonString;
  }

  static Future<String?> getSession() async {
    return _inMemorySession;
  }

  static Future<void> clearSession() async {
    _inMemorySession = null;
  }
}
