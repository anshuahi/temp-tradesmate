import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../service/user_service.dart';

import 'package:sentry_flutter/sentry_flutter.dart';


import '../sentry/sentry_logger.dart' as CustomSentryLogger;
import 'dart:convert';
import 'package:http/http.dart' as http;

class LoginApi {
  static const String baseUrl = "https://django-backend-wocs.onrender.com/api/users/login/";

  static Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username, "password": password}),
    );

    // Add these debug prints
print('=== LOGIN DEBUG ===');
print('Status Code: ${response.statusCode}');
print('Response Body: ${response.body}');
print('==================');


    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to login");
    }
  }
}


Future<Map<String, dynamic>?> login(String userId, String password) async {
  // Input validation
  if (userId.isEmpty || password.isEmpty) {
    CustomSentryLogger.SentryLogger.error(
      'Login validation failed: Empty credentials',
      tag: 'AUTH_VALIDATION',
      extra: {
        'user_id_empty': userId.isEmpty,
        'password_empty': password.isEmpty,
      },
    );
    return null;
  }

  final url = Uri.parse('${UserService().baseUrl}api/users/login/');

  ISentrySpan? transaction;
  CustomSentryLogger.TimedOperation? timedOperation;

  try {
    // Start transaction for login flow tracking
    transaction = Sentry.startTransaction(
      'auth',
      'login_attempt',
      description: 'User login authentication flow',
    );

    // Start timed operation
    timedOperation = CustomSentryLogger.SentryLogger.startTimedOperation('login_request', tag: 'AUTH');

    // Log auth action start
    CustomSentryLogger.SentryLogger.auth(
      action: 'login_attempt',
      success: true,
      context: {
        'user_id': userId,
        'endpoint': url.toString(),
      },
    );

    // Log API request (don't log password for security)
    CustomSentryLogger.SentryLogger.apiRequest(
      method: 'POST',
      endpoint: url.toString(),
      params: {'user_id': userId},
      headers: {'Content-Type': 'application/json'},
    );

    // Add span for HTTP request
    final httpSpan = transaction.startChild(
      'http',
      description: 'POST request to login endpoint',
    );

    final stopwatch = Stopwatch()..start();

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': userId, 'password': password}),
    ).timeout(
      const Duration(seconds: 30),
      onTimeout: () {
        stopwatch.stop();

        final timeoutError = TimeoutException('Login request timeout after 30 seconds', 30 as Duration?);

        // Log timeout error using specialized method
        CustomSentryLogger.SentryLogger.apiError(
          method: 'POST',
          endpoint: url.toString(),
          error: timeoutError,
          duration: stopwatch.elapsed,
        );

        // Complete timed operation with error
        timedOperation?.completeWithError(
          timeoutError,
          stackTrace: StackTrace.current,
        );

        throw timeoutError;
      },
    );

    stopwatch.stop();
    httpSpan.finish();

    // Log API response
    CustomSentryLogger.SentryLogger.apiResponse(
      method: 'POST',
      endpoint: url.toString(),
      statusCode: response.statusCode,
      responseData: response.body,
      duration: stopwatch.elapsed,
    );

    if (response.statusCode == 200) {
      return await _handleSuccessResponse(
        response: response,
        userId: userId,
        timedOperation: timedOperation,
        transaction: transaction,
      );
    } else {
      return await _handleErrorResponse(
        response: response,
        userId: userId,
        url: url,
        timedOperation: timedOperation,
        transaction: transaction,
      );
    }

  } on SocketException catch (socketError, stackTrace) {
    return await _handleSocketException(
      error: socketError,
      stackTrace: stackTrace,
      url: url,
      timedOperation: timedOperation,
      transaction: transaction,
    );
  } on TimeoutException catch (timeoutError, stackTrace) {
    return await _handleTimeoutException(
      error: timeoutError,
      stackTrace: stackTrace,
      transaction: transaction,
    );
  } on FormatException catch (formatError, stackTrace) {
    return await _handleFormatException(
      error: formatError,
      stackTrace: stackTrace,
      userId: userId,
      url: url,
      timedOperation: timedOperation,
      transaction: transaction,
    );
  } on http.ClientException catch (clientError, stackTrace) {
    return await _handleClientException(
      error: clientError,
      stackTrace: stackTrace,
      userId: userId,
      url: url,
      timedOperation: timedOperation,
      transaction: transaction,
    );
  } catch (e, stackTrace) {
    return await _handleUnexpectedException(
      error: e,
      stackTrace: stackTrace,
      userId: userId,
      url: url,
      timedOperation: timedOperation,
      transaction: transaction,
    );
  }
}

Future<Map<String, dynamic>?> _handleSuccessResponse({
  required http.Response response,
  required String userId,
  required CustomSentryLogger.TimedOperation? timedOperation,
  required ISentrySpan? transaction,
}) async {
  try {
    final responseData = jsonDecode(response.body);

    // Validate response structure
    if (responseData is! Map<String, dynamic>) {
      throw FormatException('Invalid response format: expected Map<String, dynamic>');
    }

    // Log successful authentication
    CustomSentryLogger.SentryLogger.auth(
      action: 'login_success',
      success: true,
      context: {
        'user_id': userId,
        'status_code': response.statusCode,
        'has_token': responseData.containsKey('token'),
        'response_keys': responseData.keys.toList(),
      },
    );

    // Complete timed operation successfully
    timedOperation?.complete(metrics: {
      'status_code': response.statusCode,
      'response_size': response.body.length,
      'success': true,
    });

    // Set user context for future error tracking
    try {
      Sentry.configureScope((scope) {
        scope.setUser(SentryUser(
          id: userId,
          extras: {
            'login_timestamp': DateTime.now().toIso8601String(),
            'login_success': true,
          },
        ));
      });
    } catch (e) {
      CustomSentryLogger.SentryLogger.warning(
        'Failed to set Sentry user context',
        tag: 'SENTRY_CONFIG',
        extra: {'error': e.toString()},
      );
    }

    transaction?.setData('login_result', 'success');
    transaction?.finish(status: SpanStatus.ok());

    return responseData;

  } catch (jsonError, stackTrace) {
    // Log JSON parsing error using specialized method
    CustomSentryLogger.SentryLogger.error(
      'Failed to parse login response JSON',
      tag: 'JSON_PARSE',
      exception: jsonError,
      stackTrace: stackTrace,
      extra: {
        'user_id': userId,
        'status_code': response.statusCode,
        'response_body': response.body.length > 1000
            ? '${response.body.substring(0, 1000)}...[TRUNCATED]'
            : response.body,
        'response_length': response.body.length,
        'error_type': 'json_parse_error',
      },
    );

    // Complete timed operation with error
    timedOperation?.completeWithError(jsonError, stackTrace: stackTrace);

    transaction?.setData('login_result', 'json_parse_error');
    transaction?.finish(status: SpanStatus.internalError());

    return null;
  }
}

Future<Map<String, dynamic>?> _handleErrorResponse({
  required http.Response response,
  required String userId,
  required Uri url,
  required CustomSentryLogger.TimedOperation? timedOperation,
  required ISentrySpan? transaction,
}) async {
  // Log authentication failure
  CustomSentryLogger.SentryLogger.auth(
    action: 'login_failed',
    success: false,
    error: 'HTTP ${response.statusCode}',
    context: {
      'user_id': userId,
      'status_code': response.statusCode,
      'response_body': response.body.length > 500
          ? '${response.body.substring(0, 500)}...[TRUNCATED]'
          : response.body,
      'endpoint': url.toString(),
    },
  );

  // Complete timed operation with metrics
  timedOperation?.complete(metrics: {
    'status_code': response.statusCode,
    'response_size': response.body.length,
    'success': false,
  });

  transaction?.setData('login_result', 'auth_failed');
  transaction?.setData('status_code', response.statusCode);
  transaction?.finish(status: SpanStatus.unauthenticated());

  return null;
}

Future<Map<String, dynamic>?> _handleSocketException({
  required SocketException error,
  required StackTrace stackTrace,
  required Uri url,
  required CustomSentryLogger.TimedOperation? timedOperation,
  required ISentrySpan? transaction,
}) async {
  // Log network connectivity error using specialized method
  CustomSentryLogger.SentryLogger.apiError(
    method: 'POST',
    endpoint: url.toString(),
    error: error,
    stackTrace: stackTrace,
  );

  // Complete timed operation with error
  timedOperation?.completeWithError(error, stackTrace: stackTrace);

  transaction?.setData('login_result', 'network_error');
  transaction?.finish(status: SpanStatus.unavailable());

  return null;
}

Future<Map<String, dynamic>?> _handleTimeoutException({
  required TimeoutException error,
  required StackTrace stackTrace,
  required ISentrySpan? transaction,
}) async {
  // Timeout already logged above, just finish transaction
  transaction?.setData('login_result', 'timeout');
  transaction?.finish(status: SpanStatus.deadlineExceeded());

  return null;
}

Future<Map<String, dynamic>?> _handleFormatException({
  required FormatException error,
  required StackTrace stackTrace,
  required String userId,
  required Uri url,
  required CustomSentryLogger.TimedOperation? timedOperation,
  required ISentrySpan? transaction,
}) async {
  // Log format/parsing error
  CustomSentryLogger.SentryLogger.error(
    'Format error during login request',
    tag: 'FORMAT_ERROR',
    exception: error,
    stackTrace: stackTrace,
    extra: {
      'user_id': userId,
      'endpoint': url.toString(),
      'error_type': 'format_exception',
    },
  );

  // Complete timed operation with error
  timedOperation?.completeWithError(error, stackTrace: stackTrace);

  transaction?.setData('login_result', 'format_error');
  transaction?.finish(status: SpanStatus.internalError());

  return null;
}

Future<Map<String, dynamic>?> _handleClientException({
  required http.ClientException error,
  required StackTrace stackTrace,
  required String userId,
  required Uri url,
  required CustomSentryLogger.TimedOperation? timedOperation,
  required ISentrySpan? transaction,
}) async {
  // Log HTTP client error
  CustomSentryLogger.SentryLogger.error(
    'HTTP client error during login request',
    tag: 'HTTP_CLIENT_ERROR',
    exception: error,
    stackTrace: stackTrace,
    extra: {
      'user_id': userId,
      'endpoint': url.toString(),
      'error_type': 'client_exception',
    },
  );

  // Complete timed operation with error
  timedOperation?.completeWithError(error, stackTrace: stackTrace);

  transaction?.setData('login_result', 'client_error');
  transaction?.finish(status: SpanStatus.internalError());

  return null;
}

Future<Map<String, dynamic>?> _handleUnexpectedException({
  required dynamic error,
  required StackTrace stackTrace,
  required String userId,
  required Uri url,
  required CustomSentryLogger.TimedOperation? timedOperation,
  required ISentrySpan? transaction,
}) async {
  // Log unexpected error
  CustomSentryLogger.SentryLogger.error(
    'Unexpected error during login',
    tag: 'UNEXPECTED_ERROR',
    exception: error,
    stackTrace: stackTrace,
    extra: {
      'user_id': userId,
      'endpoint': url.toString(),
      'error_type': 'unexpected',
      'error_runtime_type': error.runtimeType.toString(),
    },
  );

  // Complete timed operation with error
  timedOperation?.completeWithError(error, stackTrace: stackTrace);

  transaction?.setData('login_result', 'unexpected_error');
  transaction?.finish(status: SpanStatus.internalError());

  return null;
}