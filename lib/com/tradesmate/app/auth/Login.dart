import 'package:flutter/material.dart';
<<<<<<< HEAD
=======
import 'package:provider/provider.dart';
>>>>>>> phase1task

import '../LOGIN/login-api.dart';
import '../components/HomePage.dart';
import '../pages/privacy and policy.dart';
import '../pages/terms_of_service_page.dart';
<<<<<<< HEAD
=======
import '../provider/auth_provider.dart';
>>>>>>> phase1task
import '../sentry/sentry_logger.dart';
import '../service/user_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool isGmailLoading = false;
  bool _isPasswordVisible = false;



  @override
  void initState() {
    super.initState();
    SentryLogger.info('Login page initialized', tag: 'LOGIN');
    _checkAlreadyLoggedIn();
  }

  Future<void> _checkAlreadyLoggedIn() async {
    try {
      SentryLogger.debug('Checking if user is already logged in', tag: 'LOGIN');

      final isLoggedIn = await UserService().checkLoginStatus();
      if (isLoggedIn && mounted) {
        SentryLogger.navigation(
          from: 'login',
          to: 'home',
          params: {'reason': 'already_logged_in'},
        );

        Navigator.pushReplacementNamed(context, '/home');
      } else {
        SentryLogger.debug(
          'User not logged in, staying on login page',
          tag: 'LOGIN',
        );
      }
    } catch (e, stackTrace) {
      SentryLogger.error(
        'Error checking login status',
        tag: 'LOGIN',
        exception: e,
        stackTrace: stackTrace,
      );
    }
  }


  @override
  void dispose() {
    SentryLogger.debug('Login page disposed', tag: 'LOGIN');
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Future<void> _handleLogin() async {
  //   if (!_formKey.currentState!.validate()) {
  //     SentryLogger.warning('Login form validation failed', tag: 'LOGIN');
  //     return;
  //   }

  //   final loginOperation = SentryLogger.startTimedOperation(
  //     'user_login',
  //     tag: 'LOGIN',
  //   );

  //   setState(() {
  //     isLoading = true;
  //   });

  //   String username = _usernameController.text.trim();
  //   String password = _passwordController.text.trim();

  //   try {
  //     SentryLogger.auth(
  //       action: 'login_attempt',
  //       context: {
  //         'username_length': username.length,
  //         'method': 'username_password',
  //       },
  //     );

  //     SentryLogger.apiRequest(
  //       method: 'POST',
  //       endpoint: '/login',
  //       params: {'username': username.replaceAll(RegExp(r'[a-zA-Z0-9]'), '*')},
  //     );

  //     final response = await login(username, password);

  //     if (!mounted) {
  //       SentryLogger.warning('Component unmounted during login', tag: 'LOGIN');
  //       return;
  //     }

  //     if (response != null) {
  //       if (response['login'] == true) {
  //         SentryLogger.auth(
  //           action: 'login',
  //           success: true,
  //           context: {'method': 'username_password'},
  //         );

  //         try {
  //           await UserService().setUserData(response['userData']);
  //           SentryLogger.debug('User data saved successfully', tag: 'LOGIN');

  //           await UserService().fetchInitialData();
  //           SentryLogger.debug(
  //             'Initial data fetched successfully',
  //             tag: 'LOGIN',
  //           );

  //           SentryLogger.navigation(
  //             from: 'login',
  //             to: 'home',
  //             params: {'login_method': 'username_password'},
  //           );

  //           Navigator.pushReplacement(
  //             context,
  //             PageRouteBuilder(
  //               pageBuilder:
  //                   (context, animation, secondaryAnimation) => MainScreen(),
  //               transitionsBuilder: (
  //                 context,
  //                 animation,
  //                 secondaryAnimation,
  //                 child,
  //               ) {
  //                 var begin = const Offset(1.0, 0.0);
  //                 var end = Offset.zero;
  //                 var curve = Curves.easeInOutCubic;
  //                 var tween = Tween(
  //                   begin: begin,
  //                   end: end,
  //                 ).chain(CurveTween(curve: curve));
  //                 return SlideTransition(
  //                   position: animation.drive(tween),
  //                   child: child,
  //                 );
  //               },
  //               transitionDuration: const Duration(milliseconds: 600),
  //             ),
  //           );

  //           loginOperation.complete();
  //         } catch (e, stackTrace) {
  //           SentryLogger.error(
  //             'Error during post-login data setup',
  //             tag: 'LOGIN',
  //             exception: e,
  //             stackTrace: stackTrace,
  //           );
  //           _showErrorSnackBar(
  //             'Login successful but failed to load user data. Please try again.',
  //           );
  //           loginOperation.completeWithError(e, stackTrace: stackTrace);
  //         }
  //       } else {
  //         SentryLogger.auth(
  //           action: 'login',
  //           success: false,
  //           error: 'Invalid credentials',
  //         );

  //         _showErrorSnackBar('Invalid credentials');
  //         loginOperation.complete();
  //       }
  //     } else {
  //       SentryLogger.apiError(
  //         method: 'POST',
  //         endpoint: '/login',
  //         error: 'Null response from login API',
  //       );

  //       _showErrorSnackBar('Connection error. Please try again.');
  //       loginOperation.completeWithError('Null response from login API');
  //     }
  //   } catch (e, stackTrace) {
  //     SentryLogger.error(
  //       'Unexpected error during login',
  //       tag: 'LOGIN',
  //       exception: e,
  //       stackTrace: stackTrace,
  //     );

  //     _showErrorSnackBar('An unexpected error occurred. Please try again.');
  //     loginOperation.completeWithError(e, stackTrace: stackTrace);
  //   } finally {
  //     if (mounted) {
  //       setState(() {
  //         isLoading = false;
  //       });
  //     }

  //     SentryLogger.debug('Login attempt completed', tag: 'LOGIN');
  //   }
  // }

  Future<void> _handleLogin() async {
<<<<<<< HEAD
  if (!_formKey.currentState!.validate()) {
    SentryLogger.warning('Login form validation failed', tag: 'LOGIN');
    return;
  }

  final loginOperation = SentryLogger.startTimedOperation(
    'user_login',
    tag: 'LOGIN',
  );

  setState(() {
    isLoading = true;
  });

  String username = _usernameController.text.trim();
  String password = _passwordController.text.trim();

  try {
    SentryLogger.auth(
      action: 'login_attempt',
      context: {
        'username_length': username.length,
        'method': 'username_password',
      },
    );

    SentryLogger.apiRequest(
      method: 'POST',
      endpoint: '/login',
      params: {'username': username.replaceAll(RegExp(r'[a-zA-Z0-9]'), '*')},
    );

    final response = await login(username, password);

    if (!mounted) {
      SentryLogger.warning('Component unmounted during login', tag: 'LOGIN');
      return;
    }

    if (response != null) {
      // NEW: Check for new API response structure (access token + user)
      if (response.containsKey('access') && response.containsKey('user')) {
=======
    if (!_formKey.currentState!.validate()) {
      SentryLogger.warning('Login form validation failed', tag: 'LOGIN');
      return;
    }

    final loginOperation = SentryLogger.startTimedOperation(
      'user_login',
      tag: 'LOGIN',
    );

    setState(() {
      isLoading = true;
    });

    String username = _usernameController.text.trim();
    String password = _passwordController.text.trim();

    try {
      SentryLogger.auth(
        action: 'login_attempt',
        context: {
          'username_length': username.length,
          'method': 'username_password',
        },
      );

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.login(username, password);

      if (!mounted) {
        SentryLogger.warning('Component unmounted during login', tag: 'LOGIN');
        return;
      }

      if (success) {
>>>>>>> phase1task
        SentryLogger.auth(
          action: 'login',
          success: true,
          context: {'method': 'username_password'},
        );

<<<<<<< HEAD
        try {
          // Use setAuthResponse which handles both tokens and user data
          await UserService().setAuthResponse(response);
          SentryLogger.debug('User data and tokens saved successfully', tag: 'LOGIN');

          await UserService().fetchInitialData();
          SentryLogger.debug(
            'Initial data fetched successfully',
            tag: 'LOGIN',
          );

          SentryLogger.navigation(
            from: 'login',
            to: 'home',
            params: {'login_method': 'username_password'},
          );

          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              pageBuilder:
                  (context, animation, secondaryAnimation) => MainScreen(),
              transitionsBuilder: (
                context,
                animation,
                secondaryAnimation,
                child,
              ) {
                var begin = const Offset(1.0, 0.0);
                var end = Offset.zero;
                var curve = Curves.easeInOutCubic;
                var tween = Tween(
                  begin: begin,
                  end: end,
                ).chain(CurveTween(curve: curve));
                return SlideTransition(
                  position: animation.drive(tween),
                  child: child,
                );
              },
              transitionDuration: const Duration(milliseconds: 600),
            ),
          );

          loginOperation.complete();
        } catch (e, stackTrace) {
          SentryLogger.error(
            'Error during post-login data setup',
            tag: 'LOGIN',
            exception: e,
            stackTrace: stackTrace,
          );
          _showErrorSnackBar(
            'Login successful but failed to load user data. Please try again.',
          );
          loginOperation.completeWithError(e, stackTrace: stackTrace);
        }
      } else {
        // Response doesn't have expected structure
        SentryLogger.auth(
          action: 'login',
          success: false,
          error: 'Invalid response structure: ${response.keys.toList()}',
        );

        _showErrorSnackBar('Invalid credentials');
        loginOperation.complete();
      }
    } else {
      SentryLogger.apiError(
        method: 'POST',
        endpoint: '/login',
        error: 'Null response from login API',
      );

      _showErrorSnackBar('Connection error. Please try again.');
      loginOperation.completeWithError('Null response from login API');
    }
  } catch (e, stackTrace) {
    SentryLogger.error(
      'Unexpected error during login',
      tag: 'LOGIN',
      exception: e,
      stackTrace: stackTrace,
    );

    _showErrorSnackBar('An unexpected error occurred. Please try again.');
    loginOperation.completeWithError(e, stackTrace: stackTrace);
  } finally {
    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }

    SentryLogger.debug('Login attempt completed', tag: 'LOGIN');
  }
}
=======
        SentryLogger.navigation(
          from: 'login',
          to: 'home',
          params: {'login_method': 'username_password'},
        );

        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => MainScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              var begin = const Offset(1.0, 0.0);
              var end = Offset.zero;
              var curve = Curves.easeInOutCubic;
              var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
              return SlideTransition(position: animation.drive(tween), child: child);
            },
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );

        loginOperation.complete();
      } else {
        SentryLogger.auth(
          action: 'login',
          success: false,
          error: 'Invalid credentials or response',
        );

        _showErrorSnackBar('Invalid username or password');
        loginOperation.complete();
      }
    } catch (e, stackTrace) {
      SentryLogger.error(
        'Unexpected error during login',
        tag: 'LOGIN',
        exception: e,
        stackTrace: stackTrace,
      );

      String errorMessage = 'An unexpected error occurred. Please try again.';
      if (e is Exception) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      }

      _showErrorSnackBar(errorMessage);
      loginOperation.completeWithError(e, stackTrace: stackTrace);
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }

      SentryLogger.debug('Login attempt completed', tag: 'LOGIN');
    }
  }
>>>>>>> phase1task

  // Future<void> _handleGmailLogin() async {
  //   final gmailLoginOperation = SentryLogger.startTimedOperation(
  //     'gmail_login',
  //     tag: 'LOGIN',
  //   );
  //
  //   setState(() {
  //     isGmailLoading = true;
  //   });
  //
  //   try {
  //     SentryLogger.auth(
  //       action: 'gmail_login_attempt',
  //       context: {'method': 'gmail'},
  //     );
  //
  //     await Future.delayed(const Duration(seconds: 2));
  //
  //     if (!mounted) {
  //       SentryLogger.warning(
  //         'Component unmounted during Gmail login',
  //         tag: 'LOGIN',
  //       );
  //       return;
  //     }
  //
  //     SentryLogger.auth(
  //       action: 'gmail_login',
  //       success: true,
  //       context: {'method': 'gmail'},
  //     );
  //
  //     _showSuccessSnackBar('Gmail login successful');
  //
  //     SentryLogger.navigation(
  //       from: 'login',
  //       to: 'home',
  //       params: {'login_method': 'gmail'},
  //     );
  //
  //     Navigator.pushReplacement(
  //       context,
  //       PageRouteBuilder(
  //         pageBuilder: (context, animation, secondaryAnimation) => MainScreen(),
  //         transitionsBuilder: (context, animation, secondaryAnimation, child) {
  //           var begin = const Offset(1.0, 0.0);
  //           var end = Offset.zero;
  //           var curve = Curves.easeInOutCubic;
  //           var tween = Tween(
  //             begin: begin,
  //             end: end,
  //           ).chain(CurveTween(curve: curve));
  //           return SlideTransition(
  //             position: animation.drive(tween),
  //             child: child,
  //           );
  //         },
  //         transitionDuration: const Duration(milliseconds: 600),
  //       ),
  //     );
  //
  //     gmailLoginOperation.complete();
  //   } catch (e, stackTrace) {
  //     SentryLogger.error(
  //       'Gmail login failed',
  //       tag: 'LOGIN',
  //       exception: e,
  //       stackTrace: stackTrace,
  //     );
  //
  //     _showErrorSnackBar('Gmail login failed. Please try again.');
  //     gmailLoginOperation.completeWithError(e, stackTrace: stackTrace);
  //   } finally {
  //     if (mounted) {
  //       setState(() {
  //         isGmailLoading = false;
  //       });
  //     }
  //
  //     SentryLogger.debug('Gmail login attempt completed', tag: 'LOGIN');
  //   }
  // }

  void _showErrorSnackBar(String message) {
    SentryLogger.warning(
      'Showing error snackbar',
      tag: 'LOGIN',
      extra: {'message': message},
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Color(0xFFD32F2F),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'DISMISS',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    SentryLogger.info(
      'Showing success snackbar',
      tag: 'LOGIN',
      extra: {'message': message},
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get device dimensions
    final screenSize = MediaQuery.of(context).size;
    final screenHeight = screenSize.height;
    final screenWidth = screenSize.width;

    // Responsive sizes
    final double horizontalPadding = screenWidth * 0.08;
    final double verticalSpacing = screenHeight * 0.025;
    final bool isSmallDevice = screenHeight < 700;

    // Premium color palette
    final Color primaryColor = Color(0xFF3A0CA3);
    final Color secondaryColor = Color(0xFF4361EE);
    final Color accentColor = Color(0xFF4CC9F0);
    final Color neutralDark = Color(0xFF2A2D43);
    final Color neutralLight = Color(0xFFF8F9FA);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(color: Colors.white),
        child: Stack(
          children: [
            // Premium background gradient
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      Colors.white,
                      Color(0xFFF1F3FF),
                      Color(0xFFE7EAFF),
                    ],
                  ),
                ),
              ),
            ),

            // Main content
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: verticalSpacing * 2),

                      // App branding
                      Center(
                        child: Column(
                          children: [
                            ShaderMask(
                              shaderCallback:
                                  (bounds) => LinearGradient(
                                    colors: [primaryColor, secondaryColor],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ).createShader(bounds),
                              child: Text(
                                'TradesMate',
                                style: TextStyle(
                                  fontSize: isSmallDevice ? 40 : 48,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                  height: 1.1,
                                ),
                              ),
                            ),
                            SizedBox(height: 12),
                            Container(
                              height: 3,
                              width: 60,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [secondaryColor, accentColor],
                                ),
                                borderRadius: BorderRadius.circular(1.5),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: verticalSpacing * 2.5),

                      // Welcome text
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome',
                            style: TextStyle(
                              fontSize: isSmallDevice ? 32 : 38,
                              fontWeight: FontWeight.w800,
                              color: neutralDark,
                              letterSpacing: 0.5,
                              height: 1.1,
                            ),
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                'Sign in to your  ',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: neutralDark.withOpacity(0.7),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              ShaderMask(
                                shaderCallback:
                                    (bounds) => LinearGradient(
                                      colors: [primaryColor, secondaryColor],
                                    ).createShader(bounds),
                                child: Text(
                                  'TradesMate account ',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      SizedBox(height: verticalSpacing * 2),

                      // Login form
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            // Username field
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: neutralDark.withOpacity(0.05),
                                    blurRadius: 20,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: TextFormField(
                                controller: _usernameController,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    SentryLogger.debug(
                                      'Username validation failed - empty field',
                                      tag: 'LOGIN',
                                    );
                                    return 'Please enter your username';
                                  }
                                  return null;
                                },
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: neutralDark,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Username',
                                  hintStyle: TextStyle(
                                    color: neutralDark.withOpacity(0.4),
                                    fontWeight: FontWeight.w400,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.person_outline_rounded,
                                    color: primaryColor,
                                    size: 22,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 20,
                                    horizontal: 24,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: primaryColor,
                                      width: 1.5,
                                    ),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: Color(0xFFD32F2F),
                                      width: 1.5,
                                    ),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: Color(0xFFD32F2F),
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: verticalSpacing),

                            // Password field
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: neutralDark.withOpacity(0.05),
                                    blurRadius: 20,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: TextFormField(
                                controller: _passwordController,
                                obscureText: !_isPasswordVisible,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    SentryLogger.debug(
                                      'Password validation failed - empty field',
                                      tag: 'LOGIN',
                                    );
                                    return 'Please enter your password';
                                  }
                                  return null;
                                },
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: neutralDark,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Password',
                                  hintStyle: TextStyle(
                                    color: neutralDark.withOpacity(0.4),
                                    fontWeight: FontWeight.w400,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.lock_outline_rounded,
                                    color: primaryColor,
                                    size: 22,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _isPasswordVisible
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: neutralDark.withOpacity(0.4),
                                      size: 22,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _isPasswordVisible =
                                            !_isPasswordVisible;
                                      });
                                      SentryLogger.userAction(
                                        action: 'password_visibility_toggled',
                                        screen: 'login',
                                      );
                                    },
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 20,
                                    horizontal: 24,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: primaryColor,
                                      width: 1.5,
                                    ),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: Color(0xFFD32F2F),
                                      width: 1.5,
                                    ),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: Color(0xFFD32F2F),
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: verticalSpacing * 0.7),

                      // Forgot password
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            SentryLogger.userAction(
                              action: 'forgot_password_clicked',
                              screen: 'login',
                            );
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: secondaryColor,
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 36),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'Forgot Password?',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: verticalSpacing * 1.5),

                      // Login button
                      Container(
                        width: double.infinity,
                        height: 58,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: primaryColor.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                          gradient: LinearGradient(
                            colors: [primaryColor, secondaryColor],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            disabledBackgroundColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child:
                              isLoading
                                  ? SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                  : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'SIGN IN',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Container(
                                        padding: EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                        ),
                      ),

                      SizedBox(height: verticalSpacing),

                      // Divider
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 1,
                              color: neutralDark.withOpacity(0.15),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'OR',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: neutralDark.withOpacity(0.5),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: 1,
                              color: neutralDark.withOpacity(0.15),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: verticalSpacing),

                      // Gmail sign-in button
                      Container(
                        width: double.infinity,
                        height: 58,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: neutralDark.withOpacity(0.08),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          border: Border.all(
                            color: neutralDark.withOpacity(0.08),
                            width: 1,
                          ),
                        ),
                        // child: ElevatedButton(
                        //   // onPressed: isGmailLoading ? null : _handleGmailLogin,
                        //   style: ElevatedButton.styleFrom(
                        //     backgroundColor: Colors.white,
                        //     foregroundColor: neutralDark,
                        //     elevation: 0,
                        //     shape: RoundedRectangleBorder(
                        //       borderRadius: BorderRadius.circular(16),
                        //     ),
                        //     disabledBackgroundColor: Colors.white,
                        //     padding: const EdgeInsets.symmetric(vertical: 16),
                        //   ),
                        //   child:
                        //       isGmailLoading
                        //           ? SizedBox(
                        //             height: 24,
                        //             width: 24,
                        //             child: CircularProgressIndicator(
                        //               color: primaryColor,
                        //               strokeWidth: 2,
                        //             ),
                        //           )
                        //           : Row(
                        //             mainAxisAlignment: MainAxisAlignment.center,
                        //             children: [
                        //               Image.asset(
                        //                 'assets/images/gmail_icon.jpg',
                        //                 height: 22,
                        //                 width: 22,
                        //                 errorBuilder: (
                        //                   context,
                        //                   error,
                        //                   stackTrace,
                        //                 ) {
                        //                   return Container(
                        //                     height: 22,
                        //                     width: 22,
                        //                     decoration: BoxDecoration(
                        //                       color: Colors.red,
                        //                       borderRadius:
                        //                           BorderRadius.circular(4),
                        //                     ),
                        //                     child: Center(
                        //                       child: Text(
                        //                         'G',
                        //                         style: TextStyle(
                        //                           color: Colors.white,
                        //                           fontWeight: FontWeight.bold,
                        //                           fontSize: 14,
                        //                         ),
                        //                       ),
                        //                     ),
                        //                   );
                        //                 },
                        //               ),
                        //               SizedBox(width: 12),
                        //               Text(
                        //                 'Continue with Google',
                        //                 style: TextStyle(
                        //                   fontSize: 15,
                        //                   fontWeight: FontWeight.w600,
                        //                   color: neutralDark,
                        //                 ),
                        //               ),
                        //             ],
                        //           ),
                        // ),
                      ),

                      SizedBox(height: verticalSpacing * 2),

                      // Sign up section
                      Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Don't have an account? ",
                              style: TextStyle(
                                fontSize: 15,
                                color: neutralDark.withOpacity(0.7),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                SentryLogger.userAction(
                                  action: 'sign_up_clicked',
                                  screen: 'login',
                                );
                                Navigator.pushNamed(context, '/signup');
                              },
                              child: Text(
                                'Sign Up',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: primaryColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: verticalSpacing),

                      // Terms and Privacy links
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            Text(
                              'By signing in, you agree to our ',
                              style: TextStyle(
                                fontSize: 12,
                                color: neutralDark.withOpacity(0.6),
                                fontWeight: FontWeight.w400,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            GestureDetector(
                              onTap: () {
                                SentryLogger.userAction(
                                  action: 'terms_clicked',
                                  screen: 'login',
                                );
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => TermsOfServicePage(),
                                  ),
                                );
                              },
                              child: Text(
                                'Terms of Service',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: primaryColor,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                            Text(
                              ' and ',
                              style: TextStyle(
                                fontSize: 12,
                                color: neutralDark.withOpacity(0.6),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                SentryLogger.userAction(
                                  action: 'privacy_policy_clicked',
                                  screen: 'login',
                                );
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PrivacyPolicyPage(),
                                  ),
                                );
                              },
                              child: Text(
                                'Privacy Policy',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: primaryColor,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                            Text(
                              '.',
                              style: TextStyle(
                                fontSize: 12,
                                color: neutralDark.withOpacity(0.6),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: verticalSpacing * 1.5),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
