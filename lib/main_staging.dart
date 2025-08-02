// import 'package:flutter/material.dart';
// import 'package:flutter/foundation.dart';
// import 'package:sentry_flutter/sentry_flutter.dart';
// import 'package:tradesmate_flutter/pages/splash_screen.dart';
// import 'package:tradesmate_flutter/service/user_service.dart';
// import 'package:tradesmate_flutter/auth/login.dart';
// import 'package:tradesmate_flutter/components/HomePage.dart';
//
// Future<void> main() async {
//   await SentryFlutter.init(
//         (options) {
//       // Staging Sentry DSN - ideally use separate project for staging
//       options.dsn = 'https://121bb954b7f366bef9726fb34d65b255@o4509472507887616.ingest.us.sentry.io/4509472665763840';
//
//       // Staging-optimized settings (balanced between dev and prod)
//       options.sendDefaultPii = false; // Keep privacy-conscious in staging
//       options.environment = 'staging';
//       options.tracesSampleRate = 0.5; // Moderate sampling for staging testing
//
//       // Enhanced debugging for staging environment
//       options.debug = true; // Keep debug logs for staging investigation
//       options.attachStacktrace = true;
//       options.enableAutoSessionTracking = true;
//       options.enableUserInteractionTracing = true; // Full tracking for staging validation
//       options.maxBreadcrumbs = 75; // More breadcrumbs than production, less than dev
//       options.enableAutoPerformanceTracing = true;
//       options.release = 'tradesmate-staging@1.0.0+${_getBuildNumber()}';
//
//       // Staging-specific configuration
//       options.beforeSend = (event, hint) {
//         // Add staging-specific tags and context
//         event = event.copyWith(
//           tags: {
//             ...?event.tags,
//             'environment': 'staging',
//             'testing_phase': 'qa',
//           },
//         );
//
//         // In staging, we want to catch more errors for testing
//         // but still filter out some noise
//         if (event.throwable is FlutterError) {
//           final error = event.throwable as FlutterError;
//           // Only skip the most common overflow errors
//           if (error.message.contains('A RenderFlex overflowed by') &&
//               error.message.contains('pixels on the right')) {
//             return null;
//           }
//         }
//         return event;
//       };
//
//       // Performance monitoring for staging validation
//       options.profilesSampleRate = 0.3;
//       options.maxCacheItems = 50;
//
//       // Staging-specific breadcrumb configuration
//       options.beforeBreadcrumb = (breadcrumb, hint) {
//         // Add more context for staging debugging
//         if (breadcrumb?.category == 'navigation') {
//           breadcrumb = breadcrumb?.copyWith(
//             data: {
//               ...?breadcrumb.data,
//               'staging_session': DateTime.now().toIso8601String(),
//             },
//           );
//         }
//         return breadcrumb;
//       };
//     },
//     appRunner: () async {
//       WidgetsFlutterBinding.ensureInitialized();
//
//       // Staging-enhanced global error handling
//       FlutterError.onError = (FlutterErrorDetails details) {
//         // Report most errors in staging for comprehensive testing
//         final shouldReport = _shouldReportStagingError(details);
//
//         if (shouldReport) {
//           Sentry.captureException(
//             details.exception,
//             stackTrace: details.stack,
//             withScope: (scope) {
//               scope.setTag('error_type', 'flutter_error');
//               scope.setTag('build_mode', 'staging');
//               scope.setTag('test_environment', 'qa');
//               scope.level = _getStagingSentryLevel(details);
//               scope.setExtra('library', details.library);
//               scope.setExtra('context', details.context?.toString());
//               scope.setExtra('informationCollector',
//                   details.informationCollector?.toString());
//
//               // Staging-specific error metadata
//               scope.setExtra('device_info', _getDeviceInfo());
//               scope.setExtra('test_session', DateTime.now().toIso8601String());
//             },
//           );
//         }
//
//         // Always present errors in staging for visibility
//         FlutterError.presentError(details);
//       };
//
//       // Staging startup logging with detailed tracking
//       Sentry.addBreadcrumb(Breadcrumb(
//         message: 'TradesMate staging app starting up',
//         category: 'startup',
//         level: SentryLevel.info,
//         data: {
//           'environment': 'staging',
//           'startup_time': DateTime.now().toIso8601String(),
//         },
//       ));
//
//       try {
//         // Full performance monitoring in staging
//         final transaction = Sentry.startTransaction(
//           'startup',
//           'user_service_init',
//           description: 'Staging environment initialization',
//         );
//
//         // Add staging-specific spans
//         final initSpan = transaction.startChild('initialization', description: 'user_service');
//
//         await UserService().initialize();
//
//         await initSpan.finish(status: const SpanStatus.ok());
//         await transaction.finish(status: const SpanStatus.ok());
//
//         Sentry.addBreadcrumb(Breadcrumb(
//           message: 'UserService initialized successfully in staging',
//           category: 'startup',
//           level: SentryLevel.info,
//           data: {
//             'initialization_duration': DateTime.now().millisecondsSinceEpoch.toString(),
//           },
//         ));
//       } catch (error, stackTrace) {
//         await Sentry.captureException(
//           error,
//           stackTrace: stackTrace,
//           withScope: (scope) {
//             scope.setTag('error_type', 'startup_error');
//             scope.setTag('critical', 'true');
//             scope.setTag('environment', 'staging');
//             scope.level = SentryLevel.fatal;
//             scope.setExtra('startup_phase', 'user_service_init');
//           },
//         );
//
//         // In staging, log detailed error information
//         debugPrint('STAGING - Critical startup error: $error');
//         debugPrint('STAGING - Stack trace: $stackTrace');
//       }
//
//       runApp(
//         SentryWidget(
//           child: const MyApp(),
//         ),
//       );
//     },
//   );
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       // Staging-specific settings
//       debugShowCheckedModeBanner: true, // Keep banner for staging identification
//       title: 'TradesMate - Staging',
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3A0CA3)),
//         useMaterial3: true,
//         fontFamily: 'Poppins',
//         // Staging visual indicator
//         appBarTheme: const AppBarTheme(
//           backgroundColor: Color(0xFFFF9800), // Orange banner for staging
//         ),
//       ),
//
//       // Enhanced navigation tracking for staging
//       navigatorObservers: [
//         SentryNavigatorObserver(
//           setRouteNameAsTransaction: true,
//           enableAutoTransactions: true,
//         ),
//       ],
//
//       home: const SplashScreen(),
//
//       routes: {
//         '/login': (context) => const LoginPage(),
//         '/home': (context) => const MainScreen(),
//       },
//
//       // Staging-enhanced error handling with detailed reporting
//       builder: (context, widget) {
//         ErrorWidget.builder = (FlutterErrorDetails details) {
//           // Report all widget errors in staging for thorough testing
//           Sentry.captureException(
//             details.exception,
//             stackTrace: details.stack,
//             withScope: (scope) {
//               scope.setTag('error_type', 'widget_error');
//               scope.setTag('build_mode', 'staging');
//               scope.setTag('widget_context', widget.runtimeType.toString());
//               scope.level = SentryLevel.error;
//               scope.setExtra('error_details', details.toString());
//             },
//           );
//
//           // Staging-specific error widget with detailed information
//           return Material(
//             child: Container(
//               color: Colors.orange[50], // Orange theme for staging
//               padding: const EdgeInsets.all(16),
//               child: Center(
//                 child: SingleChildScrollView(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.all(8),
//                         decoration: BoxDecoration(
//                           color: Colors.orange[100],
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: const Text(
//                           'STAGING ENVIRONMENT',
//                           style: TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.orange,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 16),
//                       Icon(
//                         Icons.bug_report_rounded,
//                         size: 48,
//                         color: Colors.orange[700],
//                       ),
//                       const SizedBox(height: 16),
//                       const Text(
//                         'Widget Error Detected',
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.black87,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Container(
//                         padding: const EdgeInsets.all(12),
//                         margin: const EdgeInsets.symmetric(horizontal: 16),
//                         decoration: BoxDecoration(
//                           color: Colors.grey[100],
//                           borderRadius: BorderRadius.circular(8),
//                           border: Border.all(color: Colors.grey[300]!),
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Text(
//                               'Error Details:',
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 14,
//                               ),
//                             ),
//                             const SizedBox(height: 4),
//                             Text(
//                               details.exception.toString(),
//                               style: TextStyle(
//                                 fontSize: 12,
//                                 color: Colors.grey[700],
//                                 fontFamily: 'monospace',
//                               ),
//                             ),
//                             const SizedBox(height: 8),
//                             Text(
//                               'Library: ${details.library ?? "Unknown"}',
//                               style: TextStyle(
//                                 fontSize: 12,
//                                 color: Colors.grey[600],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(height: 16),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           ElevatedButton.icon(
//                             onPressed: () {
//                               // Report additional context
//                               Sentry.addBreadcrumb(Breadcrumb(
//                                 message: 'User attempted error recovery',
//                                 category: 'user_interaction',
//                                 level: SentryLevel.info,
//                               ));
//                             },
//                             icon: const Icon(Icons.refresh),
//                             label: const Text('Report & Retry'),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.orange,
//                               foregroundColor: Colors.white,
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           TextButton(
//                             onPressed: () {
//                               // Log debug information
//                               debugPrint('STAGING ERROR DEBUG:');
//                               debugPrint('Exception: ${details.exception}');
//                               debugPrint('Library: ${details.library}');
//                               debugPrint('Context: ${details.context}');
//                             },
//                             child: const Text('Debug Log'),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           );
//         };
//
//         return widget!;
//       },
//     );
//   }
// }
//
// // Staging-specific helper functions
//
// /// Determines if an error should be reported in staging
// bool _shouldReportStagingError(FlutterErrorDetails details) {
//   final errorMessage = details.exception.toString().toLowerCase();
//
//   // In staging, we want to catch more errors than production
//   // but still filter out the most common noise
//   final skipPatterns = [
//     'a renderflex overflowed by 1 pixels', // Only skip very minor overflows
//     'bottom overflowed by 1 pixels',
//   ];
//
//   for (final pattern in skipPatterns) {
//     if (errorMessage.contains(pattern)) {
//       return false;
//     }
//   }
//
//   return true;
// }
//
// /// Determines appropriate Sentry level for staging errors
// SentryLevel _getStagingSentryLevel(FlutterErrorDetails details) {
//   final errorMessage = details.exception.toString().toLowerCase();
//
//   if (errorMessage.contains('fatal') ||
//       errorMessage.contains('assertion') ||
//       details.library == 'flutter framework') {
//     return SentryLevel.fatal;
//   }
//
//   if (errorMessage.contains('overflow') ||
//       errorMessage.contains('render')) {
//     return SentryLevel.info; // Lower severity in staging for UI issues
//   }
//
//   return SentryLevel.error;
// }
//
// /// Gets build number for staging releases
// String _getBuildNumber() {
//   final timestamp = DateTime.now().millisecondsSinceEpoch;
//   return 'staging-$timestamp';
// }
//
// /// Gets device information for staging debugging
// Map<String, dynamic> _getDeviceInfo() {
//   return {
//     'platform': defaultTargetPlatform.toString(),
//     'debug_mode': kDebugMode,
//     'profile_mode': kProfileMode,
//     'release_mode': kReleaseMode,
//     'timestamp': DateTime.now().toIso8601String(),
//   };
// }
//
// // Staging Environment Optimizations:
// // 🎯 Balanced Configuration:
// //
// // Moderate trace sampling (50%) - more than production, less than development
// // Enhanced debugging enabled for thorough testing
// // Privacy-conscious settings while maintaining detailed logging
// //
// // 🔍 Enhanced Error Tracking:
// //
// // More comprehensive error reporting than production
// // Detailed error context and metadata
// // Staging-specific tags for better organization
// // Visual error widgets with full error details
// //
// // 🚦 Visual Staging Indicators:
// //
// // Debug banner enabled for environment identification
// // Orange-themed error widgets and app bar
// // "STAGING ENVIRONMENT" labels
// // Distinct app title: "TradesMate - Staging"
// //
// // 📊 Comprehensive Monitoring:
// //
// // Full navigation tracking with auto-transactions
// // Detailed performance profiling (30% sampling)
// // Enhanced breadcrumb tracking with timestamps
// // Device and environment metadata collection
// //
// // 🧪 QA-Friendly Features:
// //
// // Detailed error widgets with debug information
// // "Report & Retry" and "Debug Log" buttons
// // Complete stack traces and error context
// // Staging session tracking
// //
// // 🏷️ Staging-Specific Metadata:
// //
// // Environment tags: staging, qa, test_environment
// // Build numbers with staging prefix
// // Timestamp tracking for test sessions
// // Device and platform information
// //
// // Key Differences from Production:
// //
// // More Verbose Logging: Captures more errors and context for thorough testing
// // Visual Identification: Clear staging indicators to prevent confusion
// // Enhanced Debugging: Full error details and debug capabilities
// // Balanced Performance: Moderate sampling rates for realistic testing
// // QA-Focused UI: Error widgets designed for testers and QA teams
// //
// // This staging configuration provides the perfect balance between production-like behavior and development-level debugging, making it ideal for QA testing and pre-production validation.
