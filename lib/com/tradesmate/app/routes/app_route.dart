import 'package:flutter/material.dart';

import '../auth/Login.dart';
import '../components/HomePage.dart';
import '../pages/splash_screen.dart';

class AppRoute {
  static const routeLogin = "/login";
  static const routeHome = "/home";
  static const routeSettings = "/settings";
  static const routeSplash = "/splash";

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case routeSplash:
        return MaterialPageRoute(
          builder: (context) {
            return SplashScreen();
          },
        );
      case routeLogin:
        return MaterialPageRoute(
          builder: (context) {
            return LoginPage();
          },
        );
      case routeHome:
        return MaterialPageRoute(
          builder: (context) {
            return MainScreen();
          },
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(body: Center(child: Text(""))),
        );
    }
  }
}
