import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/password_change.dart';
import '../service/user_service.dart';

Future<PasswordChangeResponse> updatePassword({
  required String currentPassword,
  required String newPassword,
  required String confirmPassword,
}) async {
  final userService = UserService();
  final accessToken = userService.getAccessToken;
  final authScheme = userService.authScheme;

  if (accessToken.isEmpty) {
    throw Exception('User not logged in');
  }

  final url = Uri.parse('${userService.baseUrl}api/users/change-password/');

  try {
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': '$authScheme $accessToken',
      },
      body: jsonEncode({
        'old_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirm': confirmPassword,
      }),
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return PasswordChangeResponse.fromJson(responseData);
    } else {
      String errorMessage;
      try {
        final errorData = jsonDecode(response.body);
        // Django Rest Framework often returns errors as a map where keys are field names
        if (errorData is Map) {
          if (errorData.containsKey('non_field_errors')) {
            errorMessage = (errorData['non_field_errors'] as List).join(', ');
          } else if (errorData.containsKey('detail')) {
            errorMessage = errorData['detail'];
          } else if (errorData.containsKey('message')) {
            errorMessage = errorData['message'];
          } else {
            errorMessage = errorData.entries.map((e) => "${e.key}: ${e.value}").join('\n');
          }
        } else {
          errorMessage = 'Failed to update password';
        }
      } catch (e) {
        errorMessage = 'Failed to update password. Status: ${response.statusCode}';
      }
      throw Exception(errorMessage);
    }
  } catch (e) {
    if (e is Exception) {
      rethrow;
    }
    throw Exception('Network error: Unable to update password');
  }
}