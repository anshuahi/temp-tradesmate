import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:flutter/foundation.dart';

enum LogLevel {
  debug,
  info,
  warning,
  error,
  fatal,
}

enum Environment {
  development,
  staging,
  production,
}

class SentryLogger {
  static const String _tag = 'SentryLogger';

  // Environment configuration - set this based on your build configuration
  static final Environment _currentEnvironment = kDebugMode
      ? Environment.development
      : Environment.production; // Change this based on your build flavors

  // Environment-specific prefixes for highlighting
  static const String _prodPrefix = '🟢[PROD]';
  static const String _stagingPrefix = '🟡[STAGING]';
  static const String _devPrefix = '🔵[DEV]';

  // Production/Staging DSNs - replace with your actual DSNs
  static const String _prodSentryDsn = 'https://your-prod-dsn@sentry.io/project-id';
  static const String _stagingSentryDsn = 'https://your-staging-dsn@sentry.io/project-id';

  // Getters for environment checking
  static bool get isProduction => _currentEnvironment == Environment.production;
  static bool get isStaging => _currentEnvironment == Environment.staging;
  static bool get isDevelopment => _currentEnvironment == Environment.development;

  static String get environmentName => _currentEnvironment.name.toUpperCase();
  static String get environmentPrefix {
    switch (_currentEnvironment) {
      case Environment.production:
        return _prodPrefix;
      case Environment.staging:
        return _stagingPrefix;
      case Environment.development:
        return _devPrefix;
    }
  }

  // Initialize Sentry with environment-specific configuration
  static Future<void> initializeSentry() async {
    try {
      final dsn = isProduction ? _prodSentryDsn : _stagingSentryDsn;

      // Highlight initialization
      _printHighlighted('=== SENTRY INITIALIZATION ===', LogLevel.info);
      _printHighlighted('Environment: $environmentName', LogLevel.info);
      _printHighlighted('DSN: ${dsn.substring(0, 20)}...', LogLevel.info);

      await SentryFlutter.init(
            (options) {
          options.dsn = dsn;
          options.environment = environmentName.toLowerCase();
          options.debug = !isProduction;
          options.enableAutoSessionTracking = true;
          options.tracesSampleRate = isProduction ? 0.1 : 1.0;

          // Add custom tags for environment
          options.beforeSend = (event, hint) {
            event.tags?.addAll({
              'environment': environmentName.toLowerCase(),
              'build_mode': kDebugMode ? 'debug' : 'release',
            });
            return event;
          };
        },
      );

      _printHighlighted('=== SENTRY INITIALIZED SUCCESSFULLY ===', LogLevel.info);

    } catch (e, stackTrace) {
      _printHighlighted('SENTRY INITIALIZATION FAILED: $e', LogLevel.error);
      if (kDebugMode) {
        debugPrint('StackTrace: $stackTrace');
      }
    }
  }

  // Production-specific logging (only logs in production)
  static void production(
      String message, {
        String? tag,
        Map<String, dynamic>? extra,
        StackTrace? stackTrace,
      }) {
    if (isProduction) {
      _log(
        level: LogLevel.info,
        message: message,
        tag: tag ?? 'PROD_MAIN',
        extra: extra,
        stackTrace: stackTrace,
        isHighlighted: true,
      );
    }
  }

  // Staging-specific logging (only logs in staging)
  static void staging(
      String message, {
        String? tag,
        Map<String, dynamic>? extra,
        StackTrace? stackTrace,
      }) {
    if (isStaging) {
      _log(
        level: LogLevel.info,
        message: message,
        tag: tag ?? 'STAGING_MAIN',
        extra: extra,
        stackTrace: stackTrace,
        isHighlighted: true,
      );
    }
  }

  // Main output logger - highlights important app flow
  static void mainOutput(
      String message, {
        String? tag,
        LogLevel level = LogLevel.info,
        Map<String, dynamic>? extra,
        StackTrace? stackTrace,
      }) {
    _log(
      level: level,
      message: message,
      tag: tag ?? 'MAIN_OUTPUT',
      extra: extra,
      stackTrace: stackTrace,
      isHighlighted: true,
    );
  }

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

  // API Request logging with environment awareness
  static void apiRequest({
    required String method,
    required String endpoint,
    Map<String, dynamic>? params,
    Map<String, String>? headers,
  }) {
    try {
      // Highlight API requests in production
      final shouldHighlight = isProduction && endpoint.contains('/api/');

      debug(
        'API Request: $method $endpoint',
        tag: 'API',
        extra: {
          'method': method,
          'endpoint': endpoint,
          'params': params ?? {},
          'headers': _sanitizeHeaders(headers),
          'timestamp': DateTime.now().toIso8601String(),
          'environment': environmentName,
        },
      );

      if (shouldHighlight) {
        _printHighlighted('API Request: $method $endpoint', LogLevel.info);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SentryLogger.apiRequest failed: $e');
      }
    }
  }

  // API Response logging with enhanced highlighting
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
      final shouldHighlight = isProduction || !isSuccess;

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
          'environment': environmentName,
        },
        isHighlighted: shouldHighlight,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SentryLogger.apiResponse failed: $e');
      }
    }
  }

  // API Error logging with critical highlighting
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
          'environment': environmentName,
        },
      );

      // Always highlight API errors
      _printHighlighted('🔴 API ERROR: $method $endpoint - $error', LogLevel.error);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SentryLogger.apiError failed: $e');
      }
    }
  }

  // User action logging with environment context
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
          'environment': environmentName,
        },
      );

      // Highlight important user actions in production
      if (isProduction && _isImportantAction(action)) {
        _printHighlighted('User Action: $action', LogLevel.info);
      }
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
          'environment': environmentName,
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SentryLogger.navigation failed: $e');
      }
    }
  }

  // Authentication logging with enhanced security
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
          'context': _sanitizeAuthContext(context),
          'timestamp': DateTime.now().toIso8601String(),
          'environment': environmentName,
        },
        isHighlighted: true, // Always highlight auth events
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SentryLogger.auth failed: $e');
      }
    }
  }

  // Performance logging with environment-specific thresholds
  static void performance({
    required String operation,
    required Duration duration,
    Map<String, dynamic>? metrics,
  }) {
    try {
      // Different thresholds for different environments
      final slowThreshold = isProduction ? 2000 : 1000; // 2s for prod, 1s for others
      final isSlowOperation = duration.inMilliseconds > slowThreshold;
      final logLevel = isSlowOperation ? LogLevel.warning : LogLevel.debug;

      _log(
        level: logLevel,
        message: 'Performance: $operation took ${duration.inMilliseconds}ms',
        tag: 'PERFORMANCE',
        extra: {
          'operation': operation,
          'duration_ms': duration.inMilliseconds,
          'is_slow': isSlowOperation,
          'threshold_ms': slowThreshold,
          'metrics': metrics ?? {},
          'timestamp': DateTime.now().toIso8601String(),
          'environment': environmentName,
        },
        isHighlighted: isSlowOperation,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SentryLogger.performance failed: $e');
      }
    }
  }

  // Core logging method with highlighting support
  static void _log({
    required LogLevel level,
    required String message,
    String? tag,
    dynamic exception,
    StackTrace? stackTrace,
    Map<String, dynamic>? extra,
    bool isHighlighted = false,
  }) {
    try {
      // Enhanced console output with environment highlighting
      if (kDebugMode || isHighlighted) {
        _printHighlighted(message, level, tag: tag);

        if (exception != null) {
          _printHighlighted('Exception: $exception', LogLevel.error);
        }
        if (stackTrace != null && level.index >= LogLevel.error.index) {
          _printHighlighted('StackTrace: $stackTrace', LogLevel.error);
        }
      }

      // Send to Sentry based on level and environment
      final sentryLevel = _mapToSentryLevel(level);

      // Add environment info to extras
      final enhancedExtra = <String, dynamic>{
        'environment': environmentName,
        'build_mode': kDebugMode ? 'debug' : 'release',
        'highlighted': isHighlighted,
        ...(_sanitizeExtras(extra) ?? {}),
      };

      // Add breadcrumb for all levels
      Sentry.addBreadcrumb(Breadcrumb(
        message: message,
        category: tag ?? _tag,
        level: sentryLevel,
        data: enhancedExtra,
        timestamp: DateTime.now(),
      ));

      // Send events for warning level and above, or if explicitly highlighted
      if (level.index >= LogLevel.warning.index || (isHighlighted && isProduction)) {
        if (exception != null) {
          Sentry.captureException(
            exception,
            stackTrace: stackTrace,
            withScope: (scope) {
              scope.level = sentryLevel;
              scope.setTag('log_level', level.name);
              scope.setTag('environment', environmentName);
              scope.setTag('highlighted', isHighlighted.toString());
              if (tag != null) scope.setTag('component', tag);
              _setExtrasToScope(scope, enhancedExtra);
            },
          );
        } else {
          Sentry.captureMessage(
            message,
            level: sentryLevel,
            withScope: (scope) {
              scope.setTag('log_level', level.name);
              scope.setTag('environment', environmentName);
              scope.setTag('highlighted', isHighlighted.toString());
              if (tag != null) scope.setTag('component', tag);
              _setExtrasToScope(scope, enhancedExtra);
            },
          );
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SentryLogger._log failed: $e');
        debugPrint('Original message: $message');
      }
    }
  }

  // Enhanced printing with environment highlighting
  static void _printHighlighted(String message, LogLevel level, {String? tag}) {
    final timestamp = DateTime.now().toIso8601String().substring(11, 19);
    final levelPrefix = '[${level.name.toUpperCase()}]';
    final tagPrefix = tag != null ? '[$tag]' : '';
    final envPrefix = environmentPrefix;

    // Different formatting based on level and environment
    String output;
    if (level.index >= LogLevel.error.index) {
      output = '🔴 $envPrefix$levelPrefix$tagPrefix [$timestamp] $message';
    } else if (level.index >= LogLevel.warning.index) {
      output = '🟠 $envPrefix$levelPrefix$tagPrefix [$timestamp] $message';
    } else if (isProduction) {
      output = '✅ $envPrefix$levelPrefix$tagPrefix [$timestamp] $message';
    } else {
      output = '$envPrefix$levelPrefix$tagPrefix [$timestamp] $message';
    }

    debugPrint(output);
  }

  // Helper method to check if an action is important
  static bool _isImportantAction(String action) {
    const importantActions = [
      'login', 'logout', 'signup', 'purchase', 'payment',
      'order', 'checkout', 'profile_update', 'password_change'
    ];
    return importantActions.any((important) =>
        action.toLowerCase().contains(important));
  }

  // Helper method to sanitize auth context
  static Map<String, dynamic>? _sanitizeAuthContext(Map<String, dynamic>? context) {
    if (context == null) return null;

    final sanitized = <String, dynamic>{};
    context.forEach((key, value) {
      if (key.toLowerCase().contains('password') ||
          key.toLowerCase().contains('token') ||
          key.toLowerCase().contains('secret')) {
        sanitized[key] = '[REDACTED]';
      } else {
        sanitized[key] = value;
      }
    });
    return sanitized;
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

// Enhanced TimedOperation class with environment awareness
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