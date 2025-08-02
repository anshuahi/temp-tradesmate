import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:sentry_flutter/sentry_flutter.dart';

import '../models/technician.dart';
import '../service/user_service.dart';

Future<bool> sendFCMTokenToServer(BaseSendTokenRequest request) async {
  final url = Uri.parse('');

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: request.toJson(),
    );

    if (response.statusCode == 201) {
      Map<String, dynamic> responseData = jsonDecode(response.body);
      final newTechnician = Technician.fromJson(responseData['technician']);
      UserService().addTechnician(newTechnician);
      return true;
    } else {
      // Log non-201 status codes to Sentry
      await Sentry.captureMessage(
        'addTechnician API returned non-201 status code: ${response.statusCode}',
        level: SentryLevel.warning,
      );
      return false;
    }
  } catch (e, stackTrace) {
    print('Error adding technician: $e');
    // Capture exception with context to Sentry
    await Sentry.captureException(
      e,
      stackTrace: stackTrace,
      withScope: (scope) {},
    );
    return false;
  }
}

class BaseSendTokenRequest {
  String userId;
  String deviceToken;
  BaseSendTokenRequest({required this.userId, required this.deviceToken});

  factory BaseSendTokenRequest.fromJson(Map<String, dynamic> json) {
    return BaseSendTokenRequest(
      userId: json['user_id'] as String,

      deviceToken: json['fcm_token'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{'user_id': userId, 'fcm_token': deviceToken};
  }
}
