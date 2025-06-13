import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:flutter/foundation.dart';

enum LogLevel {
  debug,
  info,
  warning,
  error,
  fatal,
}

class SentryLogger {
  static const String _tag = 'SentryLogger';

  // Level 1: DEBUG - Development debugging, network requests, state changes
  static void debug(
      String message, {
        String? tag,
        Map<String, dynamic>? extra,
        StackTrace? stackTrace,
      }) {
    _log(
      level: LogLevel.debug,
      message: message,
      tag: tag,
      extra: extra,
      stackTrace: stackTrace,
    );
  }

  // Level 2: INFO - User actions, successful operations, app flow
  static void info(
      String message, {
        String? tag,
        Map<String, dynamic>? extra,
        StackTrace? stackTrace,
      }) {
    _log(
      level: LogLevel.info,
      message: message,
      tag: tag,
      extra: extra,
      stackTrace: stackTrace,
    );
  }

  // Level 3: WARNING - Recoverable errors, deprecated API usage, performance issues
  static void warning(
      String message, {
        String? tag,
        Map<String, dynamic>? extra,
        StackTrace? stackTrace,
      }) {
    _log(
      level: LogLevel.warning,
      message: message,
      tag: tag,
      extra: extra,
      stackTrace: stackTrace,
    );
  }

  // Level 4: ERROR - Caught exceptions, API failures, unexpected conditions
  static void error(
      String message, {
        String? tag,
        dynamic exception,
        StackTrace? stackTrace,
        Map<String, dynamic>? extra,
      }) {
    _log(
      level: LogLevel.error,
      message: message,
      tag: tag,
      exception: exception,
      stackTrace: stackTrace,
      extra: extra,
    );
  }

  // Level 5: FATAL - Critical errors that might crash the app
  static void fatal(
      String message, {
        String? tag,
        dynamic exception,
        StackTrace? stackTrace,
        Map<String, dynamic>? extra,
      }) {
    _log(
      level: LogLevel.fatal,
      message: message,
      tag: tag,
      exception: exception,
      stackTrace: stackTrace,
      extra: extra,
    );
  }

  // Specialized logging methods for common scenarios

  // API Request logging
  static void apiRequest({
    required String method,
    required String endpoint,
    Map<String, dynamic>? params,
    Map<String, String>? headers,
  }) {
    try {
      debug(
        'API Request: $method $endpoint',
        tag: 'API',
        extra: {
          'method': method,
          'endpoint': endpoint,
          'params': params ?? {},
          'headers': _sanitizeHeaders(headers),
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      // Fallback logging to prevent logger from breaking the app
      if (kDebugMode) {
        debugPrint('SentryLogger.apiRequest failed: $e');
      }
    }
  }

  // API Response logging
  static void apiResponse({
    required String method,
    required String endpoint,
    required int statusCode,
    dynamic responseData,
    Duration? duration,
  }) {
    try {
      final isSuccess = statusCode >= 200 && statusCode < 300;
      final logLevel = isSuccess ? LogLevel.debug : LogLevel.error;

      _log(
        level: logLevel,
        message: 'API Response: $method $endpoint - $statusCode',
        tag: 'API',
        extra: {
          'method': method,
          'endpoint': endpoint,
          'statusCode': statusCode,
          'success': isSuccess,
          'duration_ms': duration?.inMilliseconds,
          'response_size': _getResponseSize(responseData),
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SentryLogger.apiResponse failed: $e');
      }
    }
  }

  // API Error logging
  static void apiError({
    required String method,
    required String endpoint,
    required dynamic error,
    StackTrace? stackTrace,
    int? statusCode,
    Duration? duration,
  }) {
    try {
      error(
        'API Error: $method $endpoint - ${error.toString()}',
        tag: 'API_ERROR',
        exception: error,
        stackTrace: stackTrace ?? StackTrace.current,
        extra: {
          'method': method,
          'endpoint': endpoint,
          'statusCode': statusCode,
          'duration_ms': duration?.inMilliseconds,
          'error_type': error.runtimeType.toString(),
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SentryLogger.apiError failed: $e');
      }
    }
  }

  // User action logging
  static void userAction({
    required String action,
    String? screen,
    Map<String, dynamic>? context,
  }) {
    try {
      info(
        'User Action: $action',
        tag: 'USER_ACTION',
        extra: {
          'action': action,
          'screen': screen ?? 'unknown',
          'context': context ?? {},
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SentryLogger.userAction failed: $e');
      }
    }
  }

  // Navigation logging
  static void navigation({
    required String from,
    required String to,
    Map<String, dynamic>? params,
  }) {
    try {
      info(
        'Navigation: $from -> $to',
        tag: 'NAVIGATION',
        extra: {
          'from': from,
          'to': to,
          'params': params ?? {},
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SentryLogger.navigation failed: $e');
      }
    }
  }

  // Authentication logging
  static void auth({
    required String action,
    bool success = true,
    String? error,
    Map<String, dynamic>? context,
  }) {
    try {
      final logLevel = success ? LogLevel.info : LogLevel.error;

      _log(
        level: logLevel,
        message: 'Auth: $action - ${success ? 'Success' : 'Failed'}',
        tag: 'AUTH',
        extra: {
          'action': action,
          'success': success,
          'error': error,
          'context': context ?? {},
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SentryLogger.auth failed: $e');
      }
    }
  }

  // Performance logging
  static void performance({
    required String operation,
    required Duration duration,
    Map<String, dynamic>? metrics,
  }) {
    try {
      final isSlowOperation = duration.inMilliseconds > 1000;
      final logLevel = isSlowOperation ? LogLevel.warning : LogLevel.debug;

      _log(
        level: logLevel,
        message: 'Performance: $operation took ${duration.inMilliseconds}ms',
        tag: 'PERFORMANCE',
        extra: {
          'operation': operation,
          'duration_ms': duration.inMilliseconds,
          'is_slow': isSlowOperation,
          'metrics': metrics ?? {},
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SentryLogger.performance failed: $e');
      }
    }
  }

  // Core logging method
  static void _log({
    required LogLevel level,
    required String message,
    String? tag,
    dynamic exception,
    StackTrace? stackTrace,
    Map<String, dynamic>? extra,
  }) {
    try {
      // Add to debug console in development
      if (kDebugMode) {
        final prefix = '[${level.name.toUpperCase()}]${tag != null ? '[$tag]' : ''}';
        debugPrint('$prefix $message');
        if (exception != null) {
          debugPrint('Exception: $exception');
        }
        if (stackTrace != null && level.index >= LogLevel.error.index) {
          debugPrint('StackTrace: $stackTrace');
        }
      }

      // Send to Sentry based on level
      final sentryLevel = _mapToSentryLevel(level);

      // Add breadcrumb for all levels
      Sentry.addBreadcrumb(Breadcrumb(
        message: message,
        category: tag ?? _tag,
        level: sentryLevel,
        data: _sanitizeExtras(extra),
        timestamp: DateTime.now(),
      ));

      // Send events for warning level and above
      if (level.index >= LogLevel.warning.index) {
        if (exception != null) {
          Sentry.captureException(
            exception,
            stackTrace: stackTrace,
            withScope: (scope) {
              scope.level = sentryLevel;
              scope.setTag('log_level', level.name);
              if (tag != null) scope.setTag('component', tag);
              _setExtrasToScope(scope, extra);
            },
          );
        } else {
          Sentry.captureMessage(
            message,
            level: sentryLevel,
            withScope: (scope) {
              scope.setTag('log_level', level.name);
              if (tag != null) scope.setTag('component', tag);
              _setExtrasToScope(scope, extra);
            },
          );
        }
      }
    } catch (e) {
      // Fallback to prevent logger from breaking the app
      if (kDebugMode) {
        debugPrint('SentryLogger._log failed: $e');
        debugPrint('Original message: $message');
      }
    }
  }

  static SentryLevel _mapToSentryLevel(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return SentryLevel.debug;
      case LogLevel.info:
        return SentryLevel.info;
      case LogLevel.warning:
        return SentryLevel.warning;
      case LogLevel.error:
        return SentryLevel.error;
      case LogLevel.fatal:
        return SentryLevel.fatal;
    }
  }

  // Helper methods for data sanitization
  static Map<String, String>? _sanitizeHeaders(Map<String, String>? headers) {
    if (headers == null) return null;

    final sanitized = <String, String>{};
    headers.forEach((key, value) {
      // Don't log sensitive headers
      if (key.toLowerCase().contains('authorization') ||
          key.toLowerCase().contains('cookie') ||
          key.toLowerCase().contains('token')) {
        sanitized[key] = '[REDACTED]';
      } else {
        sanitized[key] = value;
      }
    });
    return sanitized;
  }

  static int _getResponseSize(dynamic responseData) {
    if (responseData == null) return 0;
    try {
      return responseData.toString().length;
    } catch (e) {
      return 0;
    }
  }

  static Map<String, dynamic>? _sanitizeExtras(Map<String, dynamic>? extra) {
    if (extra == null) return null;

    final sanitized = <String, dynamic>{};
    extra.forEach((key, value) {
      try {
        // Convert complex objects to strings to avoid serialization issues
        if (value is String || value is num || value is bool || value == null) {
          sanitized[key] = value;
        } else if (value is List || value is Map) {
          sanitized[key] = value.toString();
        } else {
          sanitized[key] = value.toString();
        }
      } catch (e) {
        sanitized[key] = '[SERIALIZATION_ERROR]';
      }
    });
    return sanitized;
  }

  static void _setExtrasToScope(Scope scope, Map<String, dynamic>? extra) {
    if (extra != null) {
      final sanitized = _sanitizeExtras(extra);
      sanitized?.forEach((key, value) {
        try {
          scope.setExtra(key, value);
        } catch (e) {
          scope.setExtra(key, '[SET_EXTRA_ERROR]');
        }
      });
    }
  }

  // Helper method to start timed operations
  static TimedOperation startTimedOperation(String operation, {String? tag}) {
    return TimedOperation(operation, tag);
  }
}

// Helper class for timing operations
class TimedOperation {
  final String operation;
  final String? tag;
  final DateTime _startTime;

  TimedOperation(this.operation, this.tag) : _startTime = DateTime.now();

  void complete({Map<String, dynamic>? metrics}) {
    try {
      final duration = DateTime.now().difference(_startTime);
      SentryLogger.performance(
        operation: operation,
        duration: duration,
        metrics: metrics,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('TimedOperation.complete failed: $e');
      }
    }
  }

  void completeWithError(dynamic error, {StackTrace? stackTrace}) {
    try {
      final duration = DateTime.now().difference(_startTime);
      SentryLogger.error(
        'Operation failed: $operation after ${duration.inMilliseconds}ms',
        tag: tag,
        exception: error,
        stackTrace: stackTrace ?? StackTrace.current,
        extra: {
          'operation': operation,
          'duration_ms': duration.inMilliseconds,
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('TimedOperation.completeWithError failed: $e');
      }
    }
  }
}