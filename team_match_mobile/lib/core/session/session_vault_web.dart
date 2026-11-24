// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;

class SessionVaultImpl {
  static const String _key = 'tm_mobile_session';

  static Future<void> saveSession(String jsonString) async {
    try {
      html.window.sessionStorage[_key] = jsonString;
    } catch (_) {}
  }

  static Future<String?> getSession() async {
    try {
      return html.window.sessionStorage[_key];
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearSession() async {
    try {
      html.window.sessionStorage.remove(_key);
    } catch (_) {}
  }
}
