import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/admin_user.dart';
import 'api_service.dart';

class AuthService {
  static const _userKey = 'admin_user';
  static AdminUser? currentUser;
  static bool loggingOut = false;

  // Login. Akun non-admin ditolak dan token TIDAK disimpan.
  // Sengaja tidak memanggil /auth/logout di sini: itu akan mencabut sesi pelanggan.
  static Future<void> login(String email, String password) async {
    final data = await ApiService.post('/auth/login', body: {
      'email': email.trim(),
      'password': password,
    });
    final map = data is Map<String, dynamic> ? data : <String, dynamic>{};
    final userJson = map['user'];
    final token = map['accessToken'];
    if (userJson is! Map<String, dynamic> || token is! String || token.isEmpty) {
      throw const ApiException(code: 'INVALID_RESPONSE', message: 'Unexpected server response.');
    }
    final user = AdminUser.fromJson(userJson);
    if (!user.isAdmin) {
      await ApiService.clearToken();
      throw const ApiException(code: 'NOT_ADMIN', message: 'This account is not an admin', statusCode: 403);
    }
    await ApiService.saveToken(token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
    currentUser = user;
  }

  // Dipanggil saat aplikasi dibuka: true bila masih ada sesi admin tersimpan.
  static Future<bool> restore() async {
    final token = await ApiService.getToken();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (token == null || token.isEmpty || raw == null) return false;
    try {
      final user = AdminUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (!user.isAdmin) return false;
      currentUser = user;
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> logout() async {
    loggingOut = true;
    try {
      await ApiService.post('/auth/logout');
    } catch (_) {
      // token mungkin sudah dicabut / jaringan putus: tetap keluar secara lokal
    }
    await clearSession();
    loggingOut = false;
  }

  static Future<void> clearSession() async {
    await ApiService.clearToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    currentUser = null;
  }
}