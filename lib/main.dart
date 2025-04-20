import 'package:flutter/material.dart';
import 'package:tradesmate_flutter/pages/splash_screen.dart';
import 'package:tradesmate_flutter/service/user_service.dart';
import 'package:tradesmate_flutter/auth/login.dart';
import 'package:tradesmate_flutter/components/HomePage.dart';


void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize UserService
  await UserService().initialize();

  runApp(const MyApp());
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
        fontFamily: 'Poppins', // Make sure to add this font to your pubspec.yaml
      ),
      // Start with the splash screen
      home: const SplashScreen(),

      // Define routes for navigation
      routes: {
        '/login': (context) => const LoginPage(),
        '/home': (context) => const MainScreen(),
      },
    );
  }
}