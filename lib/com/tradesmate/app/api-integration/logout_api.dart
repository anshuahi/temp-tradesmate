import 'dart:convert';
import 'package:http/http.dart' as http;
import '../service/user_service.dart';

Future<bool> logoutApi() async {
  final userService = UserService();
  final refreshToken = userService.getRefreshToken;
  final accessToken = userService.getAccessToken;
  final authScheme = userService.authScheme;

  if (refreshToken.isEmpty) {
    print('No refresh token found for logout');
    return false;
  }

  final url = Uri.parse('${userService.baseUrl}api/users/logout/');

  try {
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': '$authScheme $accessToken',
      },
      body: jsonEncode({
        'refresh_token': refreshToken,
      }),
    );

    if (response.statusCode == 200) {
      print('Logout successful on server');
      return true;
    } else {
      print('Logout failed on server: ${response.statusCode} - ${response.body}');
      return false;
    }
  } catch (e) {
    print('Error during server logout: $e');
    return false;
  }
}
