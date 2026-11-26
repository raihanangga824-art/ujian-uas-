import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ujian_uts_azis/constants/api_constants.dart';
import 'package:ujian_uts_azis/models/user_model.dart';

class AuthService {
  // ---------- TOKEN (SharedPreferences) ----------
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ApiConstant.tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(ApiConstant.tokenKey);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(ApiConstant.tokenKey);
  }

  /// Header standar. Kalau [withToken] true, tambahkan Bearer Token.
  static Future<Map<String, String>> headers({bool withToken = true}) async {
    final h = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (withToken) {
      final token = await getToken();
      if (token != null) h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  /// Ambil pesan error dari response Laravel (message / errors validasi)
  static String parseError(http.Response res) {
    try {
      final body = jsonDecode(res.body);
      if (body['errors'] != null) {
        final errors = body['errors'] as Map<String, dynamic>;
        return (errors.values.first as List).first.toString();
      }
      return body['message'] ?? 'Terjadi kesalahan (${res.statusCode})';
    } catch (_) {
      return 'Terjadi kesalahan (${res.statusCode})';
    }
  }

  // ---------- REGISTER ----------
  Future<void> register(String name, String email, String password) async {
    final res = await http.post(
      Uri.parse(ApiConstant.baseUrlLaravel + ApiConstant.register),
      headers: await headers(withToken: false),
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    if (res.statusCode == 201 || res.statusCode == 200) {
      await saveToken(jsonDecode(res.body)['token']);
    } else {
      throw Exception(parseError(res));
    }
  }

  // ---------- LOGIN ----------
  Future<void> login(String email, String password) async {
    final res = await http.post(
      Uri.parse(ApiConstant.baseUrlLaravel + ApiConstant.login),
      headers: await headers(withToken: false),
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode == 200) {
      await saveToken(jsonDecode(res.body)['token']);
    } else {
      throw Exception(parseError(res));
    }
  }

  // ---------- GET USER ----------
  Future<UserModel> getUser() async {
    final res = await http.get(
      Uri.parse(ApiConstant.baseUrlLaravel + ApiConstant.user),
      headers: await headers(),
    );
    if (res.statusCode == 200) {
      return UserModel.fromJson(jsonDecode(res.body));
    }
    throw Exception(parseError(res));
  }

  // ---------- LOGOUT ----------
  Future<void> logout() async {
    try {
      await http.post(
        Uri.parse(ApiConstant.baseUrlLaravel + ApiConstant.logout),
        headers: await headers(),
      );
    } finally {
      // token lokal tetap dihapus walau server gagal dihubungi
      await clearToken();
    }
  }
}
