import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tradesmate_flutter/firebase_options.dart';
import 'com/tradesmate/app/app_constants/app.dart';
import 'com/tradesmate/app/auth/Login.dart';
import 'com/tradesmate/app/components/HomePage.dart';
import 'com/tradesmate/app/config/global_config.dart';
import 'com/tradesmate/app/environment/manager/environment_manager.dart';
import 'com/tradesmate/app/network/manager/communication_manager.dart';
import 'com/tradesmate/app/notifications/firebase_push_notifications.dart';
import 'com/tradesmate/app/pages/splash_screen.dart';
<<<<<<< HEAD
=======
import 'com/tradesmate/app/pages/customer_integration_test.dart';
>>>>>>> phase1task
import 'com/tradesmate/app/preference/preference_manager.dart';
import 'com/tradesmate/app/preference/preference_manager_impl.dart';
import 'com/tradesmate/app/preference/preference_methods.dart';
import 'com/tradesmate/app/preference/preference_methods_impl.dart';
import 'com/tradesmate/app/provider/language_provider.dart';
<<<<<<< HEAD
=======
import 'com/tradesmate/app/provider/auth_provider.dart';
>>>>>>> phase1task
import 'com/tradesmate/app/routes/app_route.dart';
import 'com/tradesmate/app/service/user_service.dart';
import 'com/tradesmate/app/theme/app_theme.dart';

final getItInstance = GetIt.instance;
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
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
        await init();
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
<<<<<<< HEAD
    return ChangeNotifierProvider(
      create: (context) => LanguageProvider(),
      child: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
=======
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => LanguageProvider()),
        ChangeNotifierProvider(create: (context) => AuthProvider()),
      ],
      child: Consumer2<LanguageProvider, AuthProvider>(
        builder: (context, languageProvider, authProvider, child) {
>>>>>>> phase1task
          return MaterialApp(
            navigatorKey: navigatorKey,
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
            onGenerateRoute: (settings) => AppRoute.generateRoute(settings),
            home: const SplashScreen(),
            routes: {
              '/login': (context) => const LoginPage(),
              '/home': (context) => const MainScreen(),
<<<<<<< HEAD
=======
              '/customer-test': (context) => const CustomerIntegrationTestPage(),
>>>>>>> phase1task
             // '/notifications': (context) => const NotificationPage(), // ← add this
            },
            builder: (context, widget) {
              App.context = navigatorKey.currentContext;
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

Future<void> init() async {
  SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
  getItInstance.registerSingleton<SharedPreferences>(sharedPreferences);
  getItInstance.registerSingleton<PreferenceMethods>(
    PreferenceMethodsImpl(preferences: getItInstance<SharedPreferences>()),
  );
  getItInstance.registerSingleton<PreferenceManager>(
    PreferenceManagerImpl(
      preferenceMethods: getItInstance<PreferenceMethods>(),
    ),
  );

  getItInstance.registerSingleton<EnvironmentManager>(
    EnvironmentManager(getItInstance<PreferenceManager>()),
  );

  getItInstance.registerSingleton<CommunicationManager>(
    CommunicationManager(preferenceManager: getItInstance<PreferenceManager>()),
  );
}
