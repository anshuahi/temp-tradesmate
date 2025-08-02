// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:flutter/services.dart';
// import 'package:lottie/lottie.dart';
// import 'package:google_fonts/google_fonts.dart';
//
// import '../components/HomePage.dart';
//
// // This widget checks if the user is logged in and redirects accordingly
// class LoginRedirect extends StatefulWidget {
//   const LoginRedirect({Key? key}) : super(key: key);
//
//   @override
//   LoginRedirectState createState() => LoginRedirectState();
// }
//
// class LoginRedirectState extends State<LoginRedirect> with SingleTickerProviderStateMixin {
//   late AnimationController _animationController;
//   late Animation<double> _animation;
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Setup animation for the loading screen
//     _animationController = AnimationController(
//       duration: const Duration(seconds: 2),
//       vsync: this,
//     );
//
//     _animation = CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.easeInOut,
//     );
//
//     _animationController.repeat(reverse: true);
//
//     // Set status bar to transparent
//     SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//     ));
//
//     // Check login status
//     _checkFirstTimeUser();
//   }
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _checkFirstTimeUser() async {
//     // In a real app, you would check if the user is already logged in here
//     // For this example, we're assuming the user is logged in
//
//     // Check if the tutorial has been shown before
//     final prefs = await SharedPreferences.getInstance();
//     bool tutorialShown = prefs.getBool('tutorial_shown') ?? false;
//
//     // Navigate to the appropriate screen
//     if (!tutorialShown) {
//       Future.delayed(const Duration(milliseconds: 800), () {
//         if (mounted) {
//           Navigator.of(context).pushReplacement(
//             PageRouteBuilder(
//               pageBuilder: (context, animation, secondaryAnimation) => const TutorialPage(),
//               transitionsBuilder: (context, animation, secondaryAnimation, child) {
//                 var begin = const Offset(1.0, 0.0);
//                 var end = Offset.zero;
//                 var curve = Curves.easeInOutCubic;
//                 var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
//                 return SlideTransition(position: animation.drive(tween), child: child);
//               },
//               transitionDuration: const Duration(milliseconds: 800),
//             ),
//           );
//         }
//       });
//     } else {
//       Future.delayed(const Duration(milliseconds: 800), () {
//         if (mounted) {
//           Navigator.of(context).pushReplacement(
//             PageRouteBuilder(
//               pageBuilder: (context, animation, secondaryAnimation) => const MainScreen(),
//               transitionsBuilder: (context, animation, secondaryAnimation, child) {
//                 var begin = const Offset(1.0, 0.0);
//                 var end = Offset.zero;
//                 var curve = Curves.easeInOutCubic;
//                 var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
//                 return SlideTransition(position: animation.drive(tween), child: child);
//               },
//               transitionDuration: const Duration(milliseconds: 800),
//             ),
//           );
//         }
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // Display an enhanced loading screen while checking
//     return Scaffold(
//       backgroundColor: Theme.of(context).colorScheme.background,
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             // App logo or branding would go here
//             Container(
//               width: 120,
//               height: 120,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
//               ),
//               child: Icon(
//                 Icons.business_center,
//                 size: 64,
//                 color: Theme.of(context).colorScheme.primary,
//               ),
//             ),
//             const SizedBox(height: 32),
//             Text(
//               'TRADESMATE',
//               style: GoogleFonts.poppins(
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//                 letterSpacing: 2,
//                 color: Theme.of(context).colorScheme.primary,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'Manage your business with ease',
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Theme.of(context).colorScheme.onBackground.withOpacity(0.7),
//               ),
//             ),
//             const SizedBox(height: 48),
//             // Custom loading animation
//             ScaleTransition(
//               scale: _animation,
//               child: Container(
//                 width: 40,
//                 height: 40,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: LinearGradient(
//                     colors: [
//                       Theme.of(context).colorScheme.primary,
//                       Theme.of(context).colorScheme.secondary,
//                     ],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// // Enhanced Tutorial Page that shows app features
// class TutorialPage extends StatefulWidget {
//   const TutorialPage({Key? key}) : super(key: key);
//
//   @override
//   TutorialPageState createState() => TutorialPageState();
// }
//
// class TutorialPageState extends State<TutorialPage> with TickerProviderStateMixin {
//   final PageController _pageController = PageController();
//   late AnimationController _fadeController;
//   late AnimationController _slideController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;
//   int _currentPage = 0;
//   final int _totalPages = 5;
//   bool _dontShowAgain = false;
//   bool _isLastPage = false;
//
//   // Animation list for features
//   final List<AnimationController> _featureControllers = [];
//   final List<Animation<Offset>> _featureAnimations = [];
//
//   // Animated dot controller
//   late AnimationController _dotController;
//   late Animation<double> _dotAnimation;
//
//   // Colors for gradient theme
//   final List<Color> _gradientColors = [
//     const Color(0xFF1E88E5), // Primary blue
//     const Color(0xFF0D47A1), // Darker blue
//   ];
//
//   final List<TutorialItem> _tutorialItems = [
//     TutorialItem(
//       title: "Welcome to TRADESMATE",
//       description: "Your premium solution for managing jobs, customers, and business operations efficiently.",
//
//       features: [
//         "Complete Business Dashboard",
//         "Smart Customer Management",
//         "Advanced Job Tracking",
//         "Detailed Call Analytics",
//         "Professional Invoicing & Estimates"
//       ],
//       backgroundColor: const Color(0xFF1A237E), icon: '',
//     ),
//     TutorialItem(
//       title: "Dashboard & Navigation",
//       description: "Navigate seamlessly between modules using our intuitive interface designed for professionals.",
//
//       features: [
//         "Smart Bottom Navigation",
//         "Customizable Dashboard Views",
//         "Real-time Business Analytics",
//         "Prioritized Task Management"
//       ],
//       backgroundColor: const Color(0xFF0D47A1), icon: '',
//     ),
//     TutorialItem(
//       title: "Job Management",
//       description: "Gain complete control over all your jobs with our powerful organization tools.",
//
//       features: [
//         "Advanced Job Status Tracking",
//         "Custom Job Categories",
//         "Comprehensive Job Details",
//         "Integrated Calendar & Scheduling"
//       ],
//       backgroundColor: const Color(0xFF01579B), icon: '',
//     ),
//     TutorialItem(
//       title: "Customer Management",
//       description: "Build and nurture client relationships with our professional CRM tools.",
//
//       features: [
//         "Complete Customer Profiles",
//         "Interaction History Timeline",
//         "Auto-generated Insights",
//         "Communication Tracking"
//       ],
//       backgroundColor: const Color(0xFF006064), icon: '',
//     ),
//     TutorialItem(
//       title: "Premium Business Tools",
//       description: "Access powerful enterprise-grade tools designed specifically for trade professionals.",
//
//       features: [
//         "Financial Dashboard & Reports",
//         "Team Management & Assignment",
//         "Brand Customization Options",
//         "Cloud Backup & Synchronization"
//       ],
//       backgroundColor: const Color(0xFF004D40), icon: '',
//     ),
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Main animation controllers
//     _fadeController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );
//
//     _slideController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//
//     _fadeAnimation = CurvedAnimation(
//       parent: _fadeController,
//       curve: Curves.easeIn,
//     );
//
//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.2),
//       end: Offset.zero,
//     ).animate(CurvedAnimation(
//       parent: _slideController,
//       curve: Curves.easeOutCubic,
//     ));
//
//     // Animated dot controller
//     _dotController = AnimationController(
//       duration: const Duration(milliseconds: 1500),
//       vsync: this,
//     );
//
//     _dotAnimation = CurvedAnimation(
//       parent: _dotController,
//       curve: Curves.easeInOut,
//     );
//
//     _dotController.repeat(reverse: true);
//
//     // Start animations
//     _fadeController.forward();
//     _slideController.forward();
//
//     // Set status bar to transparent
//     SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.light,
//     ));
//
//     // Initialize feature animations for the first page
//     _initFeatureAnimations();
//   }
//
//   void _initFeatureAnimations() {
//     // Clear previous controllers and animations
//     for (var controller in _featureControllers) {
//       controller.dispose();
//     }
//     _featureControllers.clear();
//     _featureAnimations.clear();
//
//     // Create new animations for the current page
//     final int itemCount = _tutorialItems[_currentPage].features.length;
//
//     for (int i = 0; i < itemCount; i++) {
//       final controller = AnimationController(
//         duration: Duration(milliseconds: 400 + (i * 100)),
//         vsync: this,
//       );
//
//       final animation = Tween<Offset>(
//         begin: const Offset(0.5, 0),
//         end: Offset.zero,
//       ).animate(CurvedAnimation(
//         parent: controller,
//         curve: Curves.easeOutCubic,
//       ));
//
//       _featureControllers.add(controller);
//       _featureAnimations.add(animation);
//
//       // Start the animation with a delay
//       Future.delayed(Duration(milliseconds: 300 + (i * 100)), () {
//         if (mounted) controller.forward();
//       });
//     }
//   }
//
//   @override
//   void dispose() {
//     _pageController.dispose();
//     _fadeController.dispose();
//     _slideController.dispose();
//     _dotController.dispose();
//
//     for (var controller in _featureControllers) {
//       controller.dispose();
//     }
//
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [
//               _tutorialItems[_currentPage].backgroundColor,
//               _tutorialItems[_currentPage].backgroundColor.withOpacity(0.8),
//             ],
//           ),
//         ),
//         child: SafeArea(
//           child: Column(
//             children: [
//               _buildHeader(),
//               Expanded(
//                 child: PageView.builder(
//                   controller: _pageController,
//                   onPageChanged: (int page) {
//                     setState(() {
//                       _currentPage = page;
//                       _isLastPage = page == _totalPages - 1;
//
//                       // Reset and restart animations for the new page
//                       _fadeController.reset();
//                       _slideController.reset();
//                       _fadeController.forward();
//                       _slideController.forward();
//
//                       // Initialize new feature animations
//                       _initFeatureAnimations();
//                     });
//                   },
//                   itemCount: _tutorialItems.length,
//                   itemBuilder: (context, index) {
//                     return _buildTutorialPage(_tutorialItems[index]);
//                   },
//                 ),
//               ),
//               _buildPageIndicator(),
//               _buildBottomControls(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildHeader() {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           // Logo or branding element
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: const Icon(
//                   Icons.business_center,
//                   color: Colors.white,
//                   size: 18,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 "TRADESMATE",
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                   letterSpacing: 1.2,
//                 ),
//               ),
//             ],
//           ),
//           // Skip button
//           TextButton(
//             onPressed: () => _completeTutorial(),
//             style: TextButton.styleFrom(
//               foregroundColor: Colors.white,
//               backgroundColor: Colors.white.withOpacity(0.1),
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(30),
//               ),
//             ),
//             child: Text(
//               'Skip',
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTutorialPage(TutorialItem item) {
//     return FadeTransition(
//       opacity: _fadeAnimation,
//       child: SlideTransition(
//         position: _slideAnimation,
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 32.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               // Placeholder for Lottie animation
//               Container(
//                 height: 180,
//                 alignment: Alignment.center,
//                 child: item.icon.endsWith('.json')
//                     ? Lottie.asset(
//                   item.icon,
//                   width: 180,
//                   height: 180,
//                   fit: BoxFit.contain,
//                 )
//                     : Icon(
//                   Icons.business_center,
//                   size: 80,
//                   color: Colors.white,
//                 ),
//               ),
//               const SizedBox(height: 32),
//               Text(
//                 item.title,
//                 style: GoogleFonts.poppins(
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                   height: 1.2,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 16),
//               Text(
//                 item.description,
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   color: Colors.white.withOpacity(0.8),
//                   height: 1.5,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 40),
//               // Feature list
//               Expanded(
//                 child: ListView.builder(
//                   physics: const NeverScrollableScrollPhysics(),
//                   itemCount: item.features.length,
//                   itemBuilder: (context, index) {
//                     if (index < _featureAnimations.length) {
//                       return SlideTransition(
//                         position: _featureAnimations[index],
//                         child: FadeTransition(
//                           opacity: _featureControllers[index],
//                           child: _buildFeatureItem(item.features[index]),
//                         ),
//                       );
//                     } else {
//                       return _buildFeatureItem(item.features[index]);
//                     }
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildFeatureItem(String feature) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 10.0),
//       child: Row(
//         children: [
//           Container(
//             width: 36,
//             height: 36,
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.2),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: const Icon(
//               Icons.check,
//               color: Colors.white,
//               size: 20,
//             ),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Text(
//               feature,
//               style: GoogleFonts.poppins(
//                 fontSize: 16,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPageIndicator() {
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 32),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: List.generate(_totalPages, (index) {
//           bool isCurrentPage = _currentPage == index;
//
//           return AnimatedContainer(
//             duration: const Duration(milliseconds: 300),
//             width: isCurrentPage ? 20 : 8,
//             height: 8,
//             margin: const EdgeInsets.symmetric(horizontal: 4),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(12),
//               color: isCurrentPage
//                   ? Colors.white
//                   : Colors.white.withOpacity(0.3),
//             ),
//           );
//         }),
//       ),
//     );
//   }
//
//   Widget _buildBottomControls() {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
//       child: Column(
//         children: [
//           if (_isLastPage)
//             Container(
//               margin: const EdgeInsets.only(bottom: 24),
//               child: Row(
//                 children: [
//                   SizedBox(
//                     width: 24,
//                     height: 24,
//                     child: Checkbox(
//                       value: _dontShowAgain,
//                       onChanged: (bool? value) {
//                         setState(() {
//                           _dontShowAgain = value ?? false;
//                         });
//                       },
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                       side: BorderSide(
//                         color: Colors.white,
//                         width: 1.5,
//                       ),
//                       checkColor: _tutorialItems[_currentPage].backgroundColor,
//                       fillColor: MaterialStateProperty.resolveWith<Color>(
//                             (Set<MaterialState> states) {
//                           if (states.contains(MaterialState.selected)) {
//                             return Colors.white;
//                           }
//                           return Colors.transparent;
//                         },
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Text(
//                     "Don't show this guide again",
//                     style: GoogleFonts.poppins(
//                       fontSize: 14,
//                       color: Colors.white.withOpacity(0.9),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           Row(
//             mainAxisAlignment: _currentPage > 0
//                 ? MainAxisAlignment.spaceBetween
//                 : MainAxisAlignment.end,
//             children: [
//               if (_currentPage > 0)
//                 OutlinedButton(
//                   onPressed: () {
//                     _pageController.previousPage(
//                       duration: const Duration(milliseconds: 500),
//                       curve: Curves.easeInOutCubic,
//                     );
//                   },
//                   style: OutlinedButton.styleFrom(
//                     foregroundColor: Colors.white,
//                     side: const BorderSide(color: Colors.white, width: 1.5),
//                     padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(30),
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       const Icon(Icons.arrow_back, size: 16),
//                       const SizedBox(width: 8),
//                       Text(
//                         'Previous',
//                         style: GoogleFonts.poppins(
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               _currentPage < _totalPages - 1
//                   ? ElevatedButton(
//                 onPressed: () {
//                   _pageController.nextPage(
//                     duration: const Duration(milliseconds: 500),
//                     curve: Curves.easeInOutCubic,
//                   );
//                 },
//                 style: ElevatedButton.styleFrom(
//                   foregroundColor: _tutorialItems[_currentPage].backgroundColor,
//                   backgroundColor: Colors.white,
//                   elevation: 0,
//                   padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       'Next',
//                       style: GoogleFonts.poppins(
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     const Icon(Icons.arrow_forward, size: 16),
//                   ],
//                 ),
//               )
//                   : ElevatedButton(
//                 onPressed: () => _completeTutorial(),
//                 style: ElevatedButton.styleFrom(
//                   foregroundColor: _tutorialItems[_currentPage].backgroundColor,
//                   backgroundColor: Colors.white,
//                   elevation: 0,
//                   padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       'Get Started',
//                       style: GoogleFonts.poppins(
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     const Icon(Icons.arrow_forward, size: 16),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _completeTutorial() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool('tutorial_shown', _dontShowAgain);
//
//     if (mounted) {
//       Navigator.of(context).pushReplacement(
//         PageRouteBuilder(
//           pageBuilder: (context, animation, secondaryAnimation) => const MainScreen(),
//           transitionsBuilder: (context, animation, secondaryAnimation, child) {
//             var begin = const Offset(0.0, 1.0);
//             var end = Offset.zero;
//             var curve = Curves.easeOutQuint;
//             var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
//             return SlideTransition(position: animation.drive(tween), child: child);
//           },
//           transitionDuration: const Duration(milliseconds: 800),
//         ),
//       );
//     }
//   }
// }
//
// // Enhanced model class for tutorial items
// class TutorialItem {
//   final String title;
//   final String description;
//   final String icon; // Path to Lottie animation or icon
//   final List<String> features;
//   final Color backgroundColor;
//
//   TutorialItem({
//     required this.title,
//     required this.description,
//     required this.icon,
//     required this.features,
//     required this.backgroundColor,
//   });
// }
