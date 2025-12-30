import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/Login.dart';
import '../components/HomePage.dart';
import '../service/user_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  // Optimized color constants
  static const Color _primaryColor = Color(0xFF3A0CA3);
  static const Color _secondaryColor = Color(0xFF4361EE);
  static const Color _highlightColor = Color(0xFF4CC9F0);

  @override
  void initState() {
    super.initState();
    _setupUI();
    _initializeAnimations();
    _startSplashSequence();
  }

  void _setupUI() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
  }

  void _initializeAnimations() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.8, curve: Curves.elasticOut),
      ),
    );
  }

  void _startSplashSequence() async {
    // Start animation immediately
    _controller.forward();

    // Parallel execution: animation + login check
    final Future<void> animationFuture = Future.delayed(
      const Duration(milliseconds: 2000),
    );
    final Future<bool> loginCheckFuture = _checkLoginStatus();

    // Wait for both to complete
    final results = await Future.wait([animationFuture, loginCheckFuture]);

    final bool isLoggedIn = results[1] as bool;

    if (!mounted) return;
    _navigateToNextScreen(isLoggedIn);
  }

  Future<bool> _checkLoginStatus() async {
    try {
      final userService = UserService();
      final isLoggedIn = await userService.checkLoginStatus();

      if (isLoggedIn) {
        // Fetch data in background if logged in
        unawaited(userService.fetchInitialData());
      }

      return isLoggedIn;
    } catch (e) {
      // Handle error gracefully - default to login screen
      return false;
    }
  }

  void _navigateToNextScreen(bool isLoggedIn) {
    final Widget destination = isLoggedIn ? MainScreen() : LoginPage();

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => destination,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.0, 0.03),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Colors.white, Color(0xFFF8F9FF), Color(0xFFEEF1FF)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Optimized background elements
            _buildBackgroundElements(),

            // Main content
            Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Logo
                          Hero(
                            tag: 'app_logo',
                            child: Container(
                              width: 160,
                              height: 160,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: _primaryColor.withOpacity(0.15),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.asset(
                                  'assets/images/logo2137.jpg',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 32),

                          // App name with gradient text
                          ShaderMask(
                            shaderCallback:
                                (bounds) => const LinearGradient(
                                  colors: [
                                    _primaryColor,
                                    _secondaryColor,
                                    _highlightColor,
                                  ],
                                ).createShader(bounds),
                            child: const Text(
                              'TradesMate',
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Stylish subtitle with decorative elements
                          Column(
                            children: [
                              // Decorative line above
                              Container(
                                width: 40,
                                height: 2,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [_secondaryColor, _highlightColor],
                                  ),
                                  borderRadius: BorderRadius.circular(1),
                                ),
                              ),

                              const SizedBox(height: 12),

                              // Main subtitle with decorative styling
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Left decorative element
                                  Container(
                                    width: 3,
                                    height: 3,
                                    decoration: BoxDecoration(
                                      color: _highlightColor.withOpacity(0.8),
                                      shape: BoxShape.circle,
                                    ),
                                  ),

                                  const SizedBox(width: 8),

                                  // Styled text
                                  Text(
                                    'Your',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w400,
                                      color: _primaryColor.withOpacity(0.7),
                                      letterSpacing: 0.8,
                                    ),
                                  ),

                                  const SizedBox(width: 6),

                                  // Highlighted word with background
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          _primaryColor.withOpacity(0.1),
                                          _highlightColor.withOpacity(0.1),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _primaryColor.withOpacity(0.2),
                                        width: 1,
                                      ),
                                    ),
                                    child: ShaderMask(
                                      shaderCallback:
                                          (bounds) => const LinearGradient(
                                            colors: [
                                              _primaryColor,
                                              _secondaryColor,
                                            ],
                                          ).createShader(bounds),
                                      child: const Text(
                                        'Personalized',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 6),

                                  Text(
                                    'AI Assistant',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: _primaryColor.withOpacity(0.8),
                                      letterSpacing: 0.8,
                                    ),
                                  ),

                                  const SizedBox(width: 8),

                                  // Right decorative element
                                  Container(
                                    width: 3,
                                    height: 3,
                                    decoration: BoxDecoration(
                                      color: _highlightColor.withOpacity(0.8),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              // Decorative line below with gradient
                              Container(
                                width: 60,
                                height: 2,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Colors.transparent,
                                      _primaryColor,
                                      _highlightColor,
                                      Colors.transparent,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(1),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 40),

                          // Simple loading indicator
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _primaryColor.withOpacity(0.8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundElements() {
    return Stack(
      children: [
        // Top right accent
        Positioned(
          top: 80,
          right: -40,
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [_highlightColor.withOpacity(0.08), Colors.transparent],
                stops: const [0.3, 1.0],
              ),
              shape: BoxShape.circle,
            ),
          ),
        ),

        // Bottom left accent
        Positioned(
          bottom: 120,
          left: -60,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [_primaryColor.withOpacity(0.06), Colors.transparent],
                stops: const [0.3, 1.0],
              ),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}

// Extension for unawaited futures
extension FutureExtensions<T> on Future<T> {
  void unawaited() {}
}
