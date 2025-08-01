import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:tradesmate_flutter/service/user_service.dart';

import '../models/all-calls.dart';


Future<AllCall?> getAllCalls(String agentId) async {
  final url = Uri.parse(
    '${UserService().baseUrl}get-all-call-list?agent_id=$agentId',
  ); // Replace with actual API URL

  try {
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      AllCall allCall = AllCall.fromJson(jsonDecode(response.body));
      // print(allCall.calls.length);
      UserService().setAllCalls(allCall);
      return allCall;
    } else {
      // Log non-200 status codes to Sentry
      await Sentry.captureMessage(
        'getAllCalls API returned non-200 status code: ${response.statusCode}',
        level: SentryLevel.warning,
      );
      return null;
    }
  } catch (e, stackTrace) {
    // Capture exception with context to Sentry
    await Sentry.captureException(
      e,
      stackTrace: stackTrace,
      withScope: (scope) {
        scope.setTag('function', 'getAllCalls');
        scope.setTag('agent_id', agentId);
        scope.setTag('url', url.toString());
        scope.setExtra('request_details', {
          'agent_id': agentId,
          'url': url.toString(),
        });
      },
    );
    return null;
  }
}