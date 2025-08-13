import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tradesmate_flutter/models/password_change.dart';
import 'package:tradesmate_flutter/service/user_service.dart';

Future<PasswordChangeResponse> updatePassword({
  required String currentPassword,
  required String newPassword,
}) async {
  final userService = UserService();
  final userId = userService.getUserId;
  final agentId = userService.getAgentId;

  if (agentId.isEmpty) {
    throw Exception('User not logged in');
  }

  final url = Uri.parse('${userService.baseUrl}api/users/$userId/update_password/');

  final passwordRequest = PasswordChangeRequest(
    currentPassword: currentPassword,
    newPassword: newPassword,
  );

  try {
    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(passwordRequest.toJson()),
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return PasswordChangeResponse.fromJson(responseData);
    } else {
      //different error status codes
      String errorMessage;
      try {
        final errorData = jsonDecode(response.body);
        errorMessage = errorData['message'] ?? 'Failed to update password';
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