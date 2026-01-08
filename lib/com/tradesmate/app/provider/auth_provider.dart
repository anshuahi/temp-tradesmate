import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../service/user_service.dart';
import '../api-integration/logout_api.dart';
import '../api-integration/update_password.dart';
import '../api-integration/update_profile.dart';
import '../LOGIN/login-api.dart' as auth_api;
import '../models/password_change.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  final UserService _userService = UserService();
  bool _isLoading = false;

  bool get isLoggedIn => _userService.isLoggedIn;
  bool get isLoading => _isLoading;
  User? get user => _userService.getUser;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    _setLoading(true);
    try {
      final response = await auth_api.login(username, password);
      if (response != null && (response.containsKey('access') || response.containsKey('token'))) {
        await _userService.setAuthResponse(response);
        await _userService.fetchInitialData();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Login error in AuthProvider: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      // 1. Call server-side logout to invalidate refresh token
      await logoutApi();
      
      // 2. Clear local storage and state
      await _userService.logout();
      
      notifyListeners();
    } catch (e) {
      debugPrint('Logout error in AuthProvider: $e');
      // Still logout locally even if server fails to ensure security on the device
      await _userService.logout();
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<PasswordChangeResponse> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _setLoading(true);
    try {
      final response = await updatePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      return response;
    } catch (e) {
      debugPrint('Change password error in AuthProvider: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String timezone,
    required bool pushNotifications,
    required bool smsNotifications,
    required bool emailNotifications,
    File? avatarFile,
  }) async {
    _setLoading(true);
    try {
      final success = await updateProfileApi(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        timezone: timezone,
        pushNotifications: pushNotifications,
        smsNotifications: smsNotifications,
        emailNotifications: emailNotifications,
        avatarFile: avatarFile,
      );
      
      if (success) {
        notifyListeners();
      }
      return success;
    } catch (e) {
      debugPrint('Update profile error in AuthProvider: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Helper to check status on initialization
  void checkStatus() {
    notifyListeners();
  }
}
