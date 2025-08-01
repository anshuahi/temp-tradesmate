import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sentry_flutter/sentry_flutter.dart';

import '../service/user_service.dart';

Future<Map<String, dynamic>?> recentCalls(
    String user_id,
    String password,
    ) async {
  final url = Uri.parse(
    '${UserService().baseUrl}api/auth/login',
  ); // Replace with actual API URL

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user_id': user_id, 'password': password}),
    );

    if (response.statusCode == 200) {
      print("success response ${response.body}");
      return jsonDecode(response.body); // Handle token or response data
    } else {
      print('Login failed: ${response.body}');
      // Log non-200 status codes to Sentry
      await Sentry.captureMessage(
        'recentCalls API returned non-200 status code: ${response.statusCode}',
        level: SentryLevel.warning,
      );
      return null;
    }
  } catch (e, stackTrace) {
    print('Error: $e');
    // Capture exception with context to Sentry
    await Sentry.captureException(
      e,
      stackTrace: stackTrace,
      withScope: (scope) {
        scope.setTag('function', 'recentCalls');
        scope.setTag('user_id', user_id);
        scope.setTag('url', url.toString());
        scope.setExtra('request_details', {
          'user_id': user_id,
          'url': url.toString(),
        });
      },
    );
    return null;
  }
}