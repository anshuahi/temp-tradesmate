import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:tradesmate_flutter/firebase_options.dart';

import 'com/tradesmate/app/auth/Login.dart';
import 'com/tradesmate/app/components/HomePage.dart';
import 'com/tradesmate/app/config/global_config.dart';
import 'com/tradesmate/app/notifications/firebase_push_notifications.dart';
import 'com/tradesmate/app/pages/splash_screen.dart';
import 'com/tradesmate/app/provider/language_provider.dart';
import 'com/tradesmate/app/service/user_service.dart';
import 'com/tradesmate/app/theme/app_theme.dart';

final getItInstance = GetIt.instance;
Future<void> main() async {
  GlobalConfig.allowEnvChange = kDebugMode;
  await SentryFlutter.init(
    (options) {
      options.dsn =
          'https://121bb954b7f366bef9726fb34d65b255@o4509472507887616.ingest.us.sentry.io/4509472665763840';
      options.sendDefaultPii = true;
      options.environment = 'development';
      options.tracesSampleRate = 1.0;
      options.debug = true;
      options.attachStacktrace = true;
      options.enableAutoSessionTracking = true;
      options.enableUserInteractionTracing = true;
      options.maxBreadcrumbs = 100;
      options.enableAutoPerformanceTracing = true;
      options.release = 'tradesmate@1.0.0';
    },
    appRunner: () async {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (FlutterErrorDetails details) {
        Sentry.captureException(
          details.exception,
          stackTrace: details.stack,
          withScope: (scope) {
            scope.setTag('error_type', 'flutter_error');
            scope.level = SentryLevel.fatal;
            scope.setExtra('library', details.library);
            scope.setExtra('context', details.context?.toString());
            scope.setExtra(
              'informationCollector',
              details.informationCollector?.toString(),
            );
          },
        );
        FlutterError.presentError(details);
      };

      try {
        final transaction = Sentry.startTransaction(
          'startup',
          'user_service_init',
        );
        await UserService().initialize();
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
        FirebasePushNotifications.initializeNotifications();
        await transaction.finish(status: const SpanStatus.ok());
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

      runApp(SentryWidget(child: const MyApp()));
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => LanguageProvider(),
      child: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'TradesMate',
            locale: languageProvider.locale,
            supportedLocales: const [
              Locale('en'),
              Locale('es'),
              Locale('fr'),
              Locale('de'),
              Locale('hi'),
              Locale('zh'),
              Locale('ja'),
              Locale('ar'),
            ],
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.system,
            navigatorObservers: [SentryNavigatorObserver()],
            home: const SplashScreen(),
            routes: {
              '/login': (context) => const LoginPage(),
              '/home': (context) => const MainScreen(),
            },
            builder: (context, widget) {
              ErrorWidget.builder = (FlutterErrorDetails details) {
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
                          Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Something went wrong',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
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
        },
      ),
    );
  }
}
