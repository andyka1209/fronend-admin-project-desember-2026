import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';

// Error yang dilempar kalau backend menolak / jaringan bermasalah.
// Layar cukup menangkapnya lalu menampilkan `message` ke admin.
class ApiException implements Exception {
  final String code; // kode dari backend, mis. TICKET_NOT_FOUND
  final String message; // teks bahasa Indonesia untuk ditampilkan
  final int? statusCode;
  final Map<String, String> fieldErrors; // pesan per kolom isian (validasi)

  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  @override
  String toString() => message;
}

// Satu-satunya tempat yang bicara langsung dengan backend.
// Semua service lain (auth, katalog, dst.) memanggil get/post/patch/delete di sini.
class ApiService {
  // Diisi dari main.dart: dipanggil saat token ditolak server,
  // supaya aplikasi bisa memindahkan admin kembali ke layar login.
  static void Function()? onSessionExpired;

  // ---------- Token (disimpan di HP) ----------
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(ApiConfig.tokenKey);
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ApiConfig.tokenKey, token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(ApiConfig.tokenKey);
  }

  // ---------- Method yang dipakai service lain ----------
  static Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send('GET', path, query: query);

  static Future<dynamic> post(String path, {Map<String, dynamic>? body}) =>
      _send('POST', path, body: body);

  static Future<dynamic> patch(String path, {Map<String, dynamic>? body}) =>
      _send('PATCH', path, body: body);

  static Future<dynamic> delete(String path) => _send('DELETE', path);

  // ---------- Bagian dalam ----------
  // Upload file (multipart), dipakai untuk unggah gambar.
  static Future<dynamic> postMultipart(
    String path, {
    required String fileField,
    required List<int> bytes,
    required String filename,
    required String mimeType,
    Map<String, String>? fields,
  }) async {
    final req = http.MultipartRequest('POST', Uri.parse('${ApiConfig.baseUrl}$path'));
    final token = await getToken();
    if (token != null && token.isNotEmpty) {
      req.headers['Authorization'] = 'Bearer $token';
    }
    req.headers['Accept'] = 'application/json';
    if (fields != null) req.fields.addAll(fields);
    req.files.add(http.MultipartFile.fromBytes(
      fileField,
      bytes,
      filename: filename,
      contentType: MediaType.parse(mimeType),
    ));
    try {
      final streamed = await req.send().timeout(ApiConfig.timeout);
      final res = await http.Response.fromStream(streamed);
      return _handleResponse(res, path);
    } on TimeoutException {
      throw const ApiException(
        code: 'NETWORK_TIMEOUT',
        message: 'Connection timed out. Check your network and try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        code: 'NETWORK_ERROR',
        message: 'Unable to connect to the server.',
      );
    }
  }

  // GET yang mengembalikan teks mentah (dipakai untuk CSV laporan).
  static Future<String> getText(String path, {Map<String, dynamic>? query}) async {
    final uri = _buildUri(path, query);
    final headers = await _headers();
    try {
      final res = await http.get(uri, headers: headers).timeout(ApiConfig.timeout);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return utf8.decode(res.bodyBytes);
      }
      _handleResponse(res, path); // melempar ApiException
      return '';
    } on TimeoutException {
      throw const ApiException(
        code: 'NETWORK_TIMEOUT',
        message: 'Connection timed out. Check your network and try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        code: 'NETWORK_ERROR',
        message: 'Unable to connect to the server.',
      );
    }
  }
  // Alur: susun alamat -> pasang header (+token) -> kirim -> olah jawaban.
  static Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? body,
  }) async {
    final uri = _buildUri(path, query);
    final headers = await _headers();
    final encoded = body == null ? null : jsonEncode(body);

    try {
      final http.Response res;
      switch (method) {
        case 'POST':
          res = await http
              .post(uri, headers: headers, body: encoded)
              .timeout(ApiConfig.timeout);
        case 'PATCH':
          res = await http
              .patch(uri, headers: headers, body: encoded)
              .timeout(ApiConfig.timeout);
        case 'DELETE':
          res = await http.delete(uri, headers: headers).timeout(ApiConfig.timeout);
        default:
          res = await http.get(uri, headers: headers).timeout(ApiConfig.timeout);
      }
      return _handleResponse(res, path);
    } on TimeoutException {
      throw const ApiException(
        code: 'NETWORK_TIMEOUT',
        message: 'Connection timed out. Check your network and try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        code: 'NETWORK_ERROR',
        message: 'Unable to connect to the server.',
      );
    }
  }

  // Gabungkan baseUrl + path + parameter pencarian (?search=...).
  // Parameter kosong/null dibuang agar tidak ikut terkirim.
  static Uri _buildUri(String path, Map<String, dynamic>? query) {
    final params = <String, String>{};
    query?.forEach((key, value) {
      if (value != null && value.toString().isNotEmpty) {
        params[key] = value.toString();
      }
    });
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    return params.isEmpty ? uri : uri.replace(queryParameters: params);
  }

  // Header wajib: JSON, dan "Bearer <token>" bila admin sudah login.
  static Future<Map<String, String>> _headers() async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = await getToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // Backend selalu membalas {success, message, data}.
  // Kalau sukses -> kembalikan isi `data`. Kalau gagal -> lempar ApiException.
  static dynamic _handleResponse(http.Response res, String path) {
    dynamic body;
    try {
      body = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      body = null; // jawaban kosong atau bukan JSON
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (body is Map<String, dynamic> && body.containsKey('data')) {
        return body['data'];
      }
      return body;
    }

    // ----- Jalur gagal: ambil kode & pesan error dari backend -----
    var code = 'UNKNOWN';
    var message = 'Something went wrong. Please try again.';
    var fieldErrors = <String, String>{};

    if (body is Map<String, dynamic>) {
      final error = body['error'];
      if (error is Map<String, dynamic>) {
        code = (error['code'] as String?) ?? code;
        fieldErrors = _readFieldErrors(error['details']);
      }
      message = (body['message'] as String?) ?? message;
    }
    message = _localMessages[code] ?? message;

    // Token dicabut / kedaluwarsa -> beri tahu aplikasi agar logout paksa.
    // (Dikecualikan untuk login: salah password bukan sesi berakhir.)
    if (_sessionCodes.contains(code) && path != '/auth/login') {
      onSessionExpired?.call();
    }

    throw ApiException(
      code: code,
      message: message,
      statusCode: res.statusCode,
      fieldErrors: fieldErrors,
    );
  }

  // Detail validasi backend berbentuk [{path: 'email', message: '...'}].
  static Map<String, String> _readFieldErrors(dynamic details) {
    final result = <String, String>{};
    if (details is List) {
      for (final item in details) {
        if (item is Map<String, dynamic>) {
          final path = item['path'];
          final msg = item['message'];
          if (path is String && msg is String && !result.containsKey(path)) {
            result[path] = msg;
          }
        }
      }
    }
    return result;
  }

  static const _sessionCodes = ['TOKEN_REVOKED', 'UNAUTHORIZED'];

  // Beberapa pesan backend berbahasa Inggris, jadi kita ganti ke Indonesia.
  static const _localMessages = {
    'INVALID_CREDENTIALS': 'Incorrect email or password',
    'ACCOUNT_INACTIVE': 'Account is inactive. Contact the admin.',
    'TOKEN_REVOKED': 'Session ended. Please sign in again.',
    'UNAUTHORIZED': 'Session ended. Please sign in again.',
    'FORBIDDEN': 'You do not have access to this action',
    'RATE_LIMITED': 'Too many attempts. Please try again later.',
  };
}