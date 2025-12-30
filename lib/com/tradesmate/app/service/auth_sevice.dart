// lib/services/auth_service.dart

import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/auth_response.dart';
import '../models/user.dart';
class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userKey = 'user_data';

  // Save auth response after login
  static Future<void> saveAuthResponse(AuthResponse auth) async {
    await _storage.write(key: _accessTokenKey, value: auth.access);
    await _storage.write(key: _refreshTokenKey, value: auth.refresh);
    await _storage.write(key: _userKey, value: jsonEncode(auth.user.toJson()));
  }

  // Get access token for API calls
  static Future<String?> getAccessToken() async {
    return await _storage.read(key: _accessTokenKey);
  }

  // Get refresh token
  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  // Get current user
  static Future<User?> getCurrentUser() async {
    final userData = await _storage.read(key: _userKey);
    if (userData != null) {
      return User.fromJson(jsonDecode(userData));
    }
    return null;
  }

  // Check if logged in
  static Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null;
  }

  // Logout
  static Future<void> logout() async {
    await _storage.deleteAll();
  }
}