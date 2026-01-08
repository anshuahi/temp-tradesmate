import 'dart:convert';
import 'package:http/http.dart' as http;
import '../service/user_service.dart';

/// Refresh the access token using the refresh token
/// Returns the new access token on success, null on failure
Future<String?> refreshAccessToken() async {
  final userService = UserService();
  final String refreshToken = userService.getRefreshToken;
  final String baseUrl = userService.baseUrl;

  if (refreshToken.isEmpty) {
    print('❌ No refresh token available');
    return null;
  }

  final url = Uri.parse('${baseUrl}api/users/token/refresh/');
  
  print('🔄 Attempting to refresh access token...');
  
  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'refresh': refreshToken}),
    );

    print('Refresh token response: ${response.statusCode}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final newAccessToken = data['access'] as String?;

      if (newAccessToken != null && newAccessToken.isNotEmpty) {
        // Update the access token in UserService
        await userService.setAuthTokens(
          newAccessToken,
          refreshToken, // Keep the same refresh token
          scheme: userService.authScheme,
        );
        
        print('✅ Access token refreshed successfully');
        return newAccessToken;
      } else {
        print('❌ No access token in refresh response');
        return null;
      }
    } else if (response.statusCode == 401) {
      print('❌ Refresh token is invalid or expired. User needs to login again.');
      // Clear the session
      await userService.logout();
      return null;
    } else {
      print('❌ Token refresh failed: ${response.statusCode} - ${response.body}');
      return null;
    }
  } catch (e) {
    print('❌ Token refresh error: $e');
    return null;
  }
}

/// Make an authenticated API call with automatic token refresh
/// This wrapper will automatically refresh the token if it gets a 401 response
Future<http.Response?> makeAuthenticatedRequest({
  required Future<http.Response> Function(String token, String scheme) apiCall,
  int retryCount = 0,
}) async {
  final userService = UserService();
  final token = userService.accessToken;
  final scheme = userService.authScheme;

  if (token.isEmpty) {
    print('❌ No access token available');
    return null;
  }

  try {
    // Make the API call
    final response = await apiCall(token, scheme);

    // If we get a 401 (Unauthorized), try to refresh the token
    if (response.statusCode == 401 && retryCount == 0) {
      print('⚠️ Got 401, attempting token refresh...');
      
      final newToken = await refreshAccessToken();
      
      if (newToken != null) {
        // Retry the API call with the new token
        return await makeAuthenticatedRequest(
          apiCall: apiCall,
          retryCount: 1, // Prevent infinite loop
        );
      } else {
        print('❌ Token refresh failed, user needs to login again');
        return response;
      }
    }

    return response;
  } catch (e) {
    print('❌ API call error: $e');
    return null;
  }
}
