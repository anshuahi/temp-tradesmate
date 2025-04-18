import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lottie/lottie.dart';
import 'package:tradesmate_flutter/service/user_service.dart';
import 'package:tradesmate_flutter/components/HomePage.dart';
import 'package:tradesmate_flutter/auth/login.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _backgroundController;
  late Animation<double> _logoAnimation;
  late Animation<double> _textAnimation;
  late Animation<double> _backgroundAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Set system UI overlay style for a more immersive experience
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));

    // Logo animation controller
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    // Text animation controller with slight delay
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // Background animation controller
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
      reverseDuration: const Duration(milliseconds: 1000),
    );

    // Logo scaling and fade animation
    _logoAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );

    // Text animation with spring effect
    _textAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOutBack),
    );

    // Background subtle movement
    _backgroundAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _backgroundController, curve: Curves.easeInOut),
    );

    // Subtle pulse animation for the logo
    _pulseAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.05), weight: 1),
      TweenSequenceItem(tween: Tween<double>(begin: 1.05, end: 1.0), weight: 1),
    ]).animate(
      CurvedAnimation(
        parent: _backgroundController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeInOut),
      ),
    );

    // Start animations in sequence
    Future.delayed(Duration(milliseconds: 300), () {
      _logoController.forward();
      Future.delayed(Duration(milliseconds: 400), () {
        _textController.forward();
        _backgroundController.repeat(reverse: true);
      });
    });

    // Check login status after animations
    _checkLoginStatus();
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _backgroundController.dispose();
    super.dispose();
  }

  Future<void> _checkLoginStatus() async {
    // Ensure minimum splash display time (2.5 seconds)
    await Future.delayed(const Duration(milliseconds: 2500));

    if (!mounted) return;

    // Check if user is logged in
    final userService = UserService();
    final isLoggedIn = await userService.checkLoginStatus();

    if (!mounted) return;

    if (isLoggedIn) {
      // If logged in, fetch necessary data
      await userService.fetchInitialData();

      // Navigate to home screen with hero animation
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => MainScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            var begin = const Offset(0.0, 0.0);
            var end = Offset.zero;
            var curve = Curves.easeOutQuint;
            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.0, 0.05),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    } else {
      // Navigate to login screen with smooth transition
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => LoginPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0)
                  .animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.0, 0.05),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Premium color palette
    final Color primaryColor = Color(0xFF3A0CA3); // Deep purple
    final Color secondaryColor = Color(0xFF4361EE); // Vibrant blue
    final Color accentColor = Color(0xFF7209B7); // Royal purple
    final Color highlightColor = Color(0xFF4CC9F0); // Electric blue

    return Scaffold(
      body: AnimatedBuilder(
        animation: _backgroundAnimation,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Colors.white,
                  Color(0xFFF1F3FF),
                  Color(0xFFE7EAFF),
                ],
                stops: [
                  0.1 + (_backgroundAnimation.value * 0.05),
                  0.4 + (_backgroundAnimation.value * 0.05),
                  0.8,
                ],
              ),
            ),
            child: Stack(
              children: [
                // Subtle background patterns
                Positioned(
                  top: 100 + (_backgroundAnimation.value * 10),
                  right: 20,
                  child: Opacity(
                    opacity: 0.08,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [accentColor, Colors.transparent],
                          stops: [0.1, 1.0],
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 150,
                  left: -50 + (_backgroundAnimation.value * 10),
                  child: Opacity(
                    opacity: 0.07,
                    child: Container(
                      width: 300,
                      height: 300,
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [primaryColor, Colors.transparent],
                          stops: [0.1, 1.0],
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),

                // Main content
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Animated logo - without circular background
                      ScaleTransition(
                        scale: _logoAnimation,
                        child: FadeIn(
                          duration: Duration(milliseconds: 1500),
                          child: AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _pulseAnimation.value,
                                child: Hero(
                                  tag: 'logo',
                                  child: Container(
                                    width: 180,
                                    height: 180,
                                    child: Image.asset(
                                      'assets/images/foreground4.jpg',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      SizedBox(height: 30),

                      // Animated text with gradient
                      ScaleTransition(
                        scale: _textAnimation,
                        child: FadeInUp(
                          delay: Duration(milliseconds: 400),
                          duration: Duration(milliseconds: 1000),
                          from: 30,
                          child: ShaderMask(
                            shaderCallback: (bounds) => LinearGradient(
                              colors: [primaryColor, secondaryColor, highlightColor],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ).createShader(bounds),
                            child: Text(
                              'TradesMate',
                              style: TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.8,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 8),

                      // Slogan with staggered animation
                      FadeInUp(
                        delay: Duration(milliseconds: 700),
                        duration: Duration(milliseconds: 1000),
                        from: 20,
                        child: Text(
                          'Your Trading Companion',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: primaryColor.withOpacity(0.7),
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),

                      SizedBox(height: 12),

                      // Animated divider
                      FadeInUp(
                        delay: Duration(milliseconds: 800),
                        duration: Duration(milliseconds: 1200),
                        from: 20,
                        child: Container(
                          height: 3,
                          width: 60,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [primaryColor, secondaryColor, highlightColor],
                            ),
                            borderRadius: BorderRadius.circular(1.5),
                            boxShadow: [
                              BoxShadow(
                                color: highlightColor.withOpacity(0.4),
                                blurRadius: 6,
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 50),

                      // Custom loading indicator
                      FadeInUp(
                        delay: Duration(milliseconds: 1000),
                        duration: Duration(milliseconds: 1200),
                        from: 20,
                        child: SizedBox(
                          width: 40,
                          height: 40,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SpinPerfect(
                                infinite: true,
                                duration: Duration(seconds: 2),
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    gradient: SweepGradient(
                                      colors: [
                                        primaryColor.withOpacity(0.0),
                                        primaryColor.withOpacity(0.2),
                                        primaryColor.withOpacity(0.4),
                                        primaryColor.withOpacity(0.7),
                                        primaryColor,
                                        secondaryColor,
                                        highlightColor,
                                        highlightColor.withOpacity(0.3),
                                        highlightColor.withOpacity(0.0),
                                      ],
                                      stops: [0.0, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 1.0],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              ),
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}