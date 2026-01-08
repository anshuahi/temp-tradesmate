import 'dart:convert';
import 'package:http/http.dart' as http;
import '../service/user_service.dart';

Future<Map<String, dynamic>?> fetchUserProfile() async {
  final userService = UserService();
  final String url = '${userService.baseUrl}api/users/me/';
  final String token = userService.accessToken;
  final String scheme = userService.authScheme;

  try {
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': '$scheme $token',
        'Content-Type': 'application/json',
      },
    );

    print('=== FETCH USER PROFILE DEBUG ===');
    print('URL: $url');
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    print('================================');

    // AUTOMATIC TOKEN REFRESH on 401
    if (response.statusCode == 401) {
      print('🔄 Token expired! Attempting automatic refresh...');
      
      final refreshed = await userService.refreshAuthToken();
      
      if (refreshed) {
        print('✅ Token refreshed successfully! Retrying request...');
        
        // Retry the request with new token
        final retryResponse = await http.get(
          Uri.parse(url),
          headers: {
            'Authorization': '${userService.authScheme} ${userService.accessToken}',
            'Content-Type': 'application/json',
          },
        );
        
        print('🔁 Retry Status Code: ${retryResponse.statusCode}');
        
        if (retryResponse.statusCode == 200) {
          final userData = jsonDecode(retryResponse.body);
          await userService.setUserData(userData);
          return userData;
        } else {
          print('❌ Retry failed: ${retryResponse.statusCode}');
          return null;
        }
      } else {
        print('❌ Token refresh failed! User must log in again.');
        return null;
      }
    }

    if (response.statusCode == 200) {
      final userData = jsonDecode(response.body);
      await userService.setUserData(userData);
      return userData;
    } else {
      print('Fetch user profile error: ${response.statusCode} - ${response.body}');
      return null;
    }
  } catch (e) {
    print('Fetch user profile exception: $e');
    return null;
  }
}

