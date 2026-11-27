import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  /// Base URL API Laravel.
  /// Dapat dikonfigurasi melalui `--dart-define=API_BASE_URL=...` saat build/run pada HP fisik,
  /// atau menggunakan `setBaseUrl(...)` secara dinamis.
  static String _baseUrl = const String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api',
  );

  static String get baseUrl => _baseUrl;

  static set baseUrl(String url) {
    _baseUrl = url.endsWith('/') ? '${url.substring(0, url.length - 1)}/api' : (url.endsWith('/api') ? url : '$url/api');
  }

  static void setBaseUrl(String url) {
    baseUrl = url;
  }

  static final http.Client _client = http.Client();

  /// Mengembalikan asal (origin/host) dasar dari server Laravel
  static String get serverOrigin {
    final uri = Uri.parse(baseUrl);
    return '${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}';
  }

  /// Menormalisasi dan mengubah path lokal atau URL relatif menjadi URL lengkap yang valid
  static String? resolveUrl(String? pathOrUrl) {
    if (pathOrUrl == null || pathOrUrl.trim().isEmpty) return null;
    final trimmed = pathOrUrl.trim();
    if (trimmed.startsWith('blob:')) return null;

    // Jika path adalah berkas lokal filesystem yang ada, biarkan apa adanya
    if (!kIsWeb) {
      try {
        final localFile = File(trimmed);
        if (localFile.existsSync()) {
          return trimmed;
        }
      } catch (_) {}
    }

    final baseUri = Uri.parse(baseUrl);

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      final parsed = Uri.tryParse(trimmed);
      if (parsed != null) {
        final hostLower = parsed.host.toLowerCase();
        final isLocalServer = hostLower == 'localhost' ||
            hostLower == '127.0.0.1' ||
            hostLower == '10.0.2.2' ||
            hostLower == baseUri.host.toLowerCase();

        if (isLocalServer) {
          final targetPort = baseUri.hasPort ? baseUri.port : null;
          var newPath = parsed.path;
          if (newPath.contains('/uploads/') && !newPath.contains('/api/uploads/')) {
            newPath = newPath.replaceFirst('/uploads/', '/api/uploads/');
          }
          return parsed.replace(
            scheme: baseUri.scheme,
            host: baseUri.host,
            port: targetPort,
            path: newPath,
          ).toString();
        }
      }
      return trimmed;
    }

    var cleanPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    if (cleanPath.contains('/uploads/') && !cleanPath.contains('/api/uploads/')) {
      cleanPath = cleanPath.replaceFirst('/uploads/', '/api/uploads/');
    }
    return '$serverOrigin$cleanPath';
  }

  // Mengambil data dari Laravel API
  static Future<Map<String, dynamic>> get(String endpoint) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    final response = await _client.get(
      uri,
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      throw Exception('Format respons API tidak sesuai');
    }

    throw Exception('HTTP ${response.statusCode}: ${response.body}');
  }

  // Mengirim data baru ke Laravel API
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    final response = await _client.post(
      uri,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      throw Exception('Format respons API tidak sesuai');
    }

    throw Exception('HTTP ${response.statusCode}: ${response.body}');
  }

  // Menghapus data dari Laravel API
  static Future<Map<String, dynamic>> delete(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    final response = await _client.delete(
      uri,
      headers: {
        'Accept': 'application/json',
        if (body != null) 'Content-Type': 'application/json',
      },
      body: body != null ? jsonEncode(body) : null,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      throw Exception('Format respons API tidak sesuai');
    }

    throw Exception('HTTP ${response.statusCode}: ${response.body}');
  }

  // Mengunggah berkas multipart (Foto/Portofolio) ke Laravel API
  static Future<Map<String, dynamic>> uploadFile(
    String endpoint, {
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
    required String fieldName,
    Map<String, String>? fields,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final request = http.MultipartRequest('POST', uri);
    request.headers.addAll({'Accept': 'application/json'});

    if (fields != null) {
      request.fields.addAll(fields);
    }

    if (fileBytes != null && fileBytes.isNotEmpty) {
      final effectiveName = fileName ?? 'upload_${DateTime.now().millisecondsSinceEpoch}.jpg';
      request.files.add(http.MultipartFile.fromBytes(
        fieldName,
        fileBytes,
        filename: effectiveName,
      ));
    } else if (filePath != null && filePath.isNotEmpty && !kIsWeb) {
      request.files.add(await http.MultipartFile.fromPath(fieldName, filePath));
    } else {
      return {'success': false, 'message': 'Berkas tidak valid untuk diunggah'};
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      throw Exception('Format respons API tidak sesuai');
    }

    throw Exception('HTTP ${response.statusCode}: ${response.body}');
  }
}
