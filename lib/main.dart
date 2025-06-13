import 'package:flutter/material.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:tradesmate_flutter/pages/splash_screen.dart';
import 'package:tradesmate_flutter/service/user_service.dart';
import 'package:tradesmate_flutter/auth/login.dart';
import 'package:tradesmate_flutter/components/HomePage.dart';

Future<void> main() async {
  await SentryFlutter.init(
        (options) {
      options.dsn =  'https://121bb954b7f366bef9726fb34d65b255@o4509472507887616.ingest.us.sentry.io/4509472665763840';
      options.sendDefaultPii = true;
      options.environment = 'development';
      options.tracesSampleRate = 1.0;

      // Working configuration for current Sentry version
      options.debug = true;
      options.attachStacktrace = true;
      options.enableAutoSessionTracking = true;
      options.enableUserInteractionTracing = true;
      // Removed: options.enableNetworkTracking = true; // Not available in current version
      options.maxBreadcrumbs = 100;
      options.enableAutoPerformanceTracing = true;
      options.release = 'tradesmate@1.0.0';
    },
    appRunner: () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Set up global error handling
      FlutterError.onError = (FlutterErrorDetails details) {
        // Direct Sentry logging instead of custom SentryLogger
        Sentry.captureException(
          details.exception,
          stackTrace: details.stack,
          withScope: (scope) {
            scope.setTag('error_type', 'flutter_error');
            scope.level = SentryLevel.fatal;
            scope.setExtra('library', details.library);
            scope.setExtra('context', details.context?.toString());
            scope.setExtra('informationCollector', details.informationCollector?.toString());
          },
        );
        FlutterError.presentError(details);
      };

      // Log app startup
      Sentry.addBreadcrumb(Breadcrumb(
        message: 'TradesMate app starting up',
        category: 'startup',
        level: SentryLevel.info,
      ));

      try {
        // Initialize UserService with error tracking
        final transaction = Sentry.startTransaction(
          'startup',
          'user_service_init',
        );

        await UserService().initialize();

        await transaction.finish(status: const SpanStatus.ok());

        Sentry.addBreadcrumb(Breadcrumb(
          message: 'UserService initialized successfully',
          category: 'startup',
          level: SentryLevel.info,
        ));
      } catch (error, stackTrace) {
        await Sentry.captureException(
          error,
          stackTrace: stackTrace,
          withScope: (scope) {
            scope.setTag('error_type', 'startup_error');
            scope.level = SentryLevel.fatal;
          },
        );
      }

      runApp(
        SentryWidget(
          child: const MyApp(),
        ),
      );
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TradesMate',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3A0CA3)),
        useMaterial3: true,
        fontFamily: 'Poppins',
      ),

      // Add Sentry navigation observer for route tracking
      navigatorObservers: [
        SentryNavigatorObserver(),
      ],

      home: const SplashScreen(),

      routes: {
        '/login': (context) => const LoginPage(),
        '/home': (context) => const MainScreen(),
      },

      // Enhanced error handling
      builder: (context, widget) {
        ErrorWidget.builder = (FlutterErrorDetails details) {
          // Direct Sentry logging
          Sentry.captureException(
            details.exception,
            stackTrace: details.stack,
            withScope: (scope) {
              scope.setTag('error_type', 'widget_error');
              scope.level = SentryLevel.error;
            },
          );

          return Material(
            child: Container(
              color: Colors.red[50],
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 48, color: Colors.red),
                    SizedBox(height: 16),
                    Text(
                      'Something went wrong',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Please restart the app',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          );
        };

        return widget!;
      },
    );
  }
}