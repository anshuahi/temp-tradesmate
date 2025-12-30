import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
<<<<<<< HEAD
=======
import 'package:provider/provider.dart';
>>>>>>> phase1task
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api-integration/fetch_fcm.dart';
import '../auth/Login.dart';
import '../models/user.dart';
import '../notifications/firebase_push_notifications.dart';
import '../pages/Add_customer.dart';
import '../pages/add_newjob.dart';
import '../pages/billingpage.dart';
import '../pages/customers.dart';
import '../pages/emailpage.dart';
import '../pages/estimate.dart';
import '../pages/invoice.dart';
import '../pages/job_page.dart';
import '../pages/notification.dart';
import '../pages/setting_page.dart';
import '../pages/total_call.dart';
<<<<<<< HEAD
=======
import '../provider/auth_provider.dart';
>>>>>>> phase1task
import '../service/user_service.dart';
import 'ProfilePage.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  bool _isDarkMode = false;

  final List<Widget> _pages = [
    const DashboardPage(),
    TotalCallPage(),
    const JobsPage(),
    const CustomersPage(),
    const MorePage(),
  ];

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
    _sendFCM();
  }

  void _sendFCM() async {
    String? token = await FirebasePushNotifications().getToken();
    if (token != null) {
      BaseSendTokenRequest baseSendTokenRequest = BaseSendTokenRequest(
        userId: "1234",
        deviceToken: token,
      );
      sendFCMTokenToServer(baseSendTokenRequest);
    }
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    });
  }

  Future<void> _saveThemePreference(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _toggleDarkMode(bool value) async {
    setState(() {
      _isDarkMode = value;
    });
    await _saveThemePreference(value);
  }

  Future<void> _refreshData() async {
    // This will trigger a rebuild of all pages when the refresh is complete
    setState(() {});

    // You can add any data refresh logic here if needed
    await Future.delayed(Duration(seconds: 1)); // Simulate network delay
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      home: Scaffold(
        body: RefreshIndicator(
          onRefresh: _refreshData,
          child: _pages[_selectedIndex],
        ),
        bottomNavigationBar: _buildBottomNavigationBar(),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        child: BottomNavigationBar(
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.call),
              label: 'Call History',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.work), label: 'All Jobs'),
            BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: 'Customers',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.more_horiz),
              label: 'More',
            ),
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: Colors.deepPurple.shade300,
          unselectedItemColor: Colors.grey,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          elevation: 10,
          backgroundColor: _isDarkMode ? Colors.grey[900] : Colors.white,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          selectedFontSize: 12,
          unselectedFontSize: 12,
        ),
      ),
    );
  }
}

// Modifications for the DashboardPage class to create a more compact UI

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    User? user = UserService().getUser;
    final now = DateTime.now();
    final formattedDate = DateFormat('EEEE, MMMM d').format(now);
    final size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFF7F9FC),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Premium App Bar with Gradient - Reduced height
            SliverToBoxAdapter(
              child: _buildPremiumHeader(context, user!.name, formattedDate),
            ),

            // Stats Cards - Reduced size
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                ), // Reduced padding
                child: _buildStatsCards(context),
              ),
            ),

            // Quick Access Section - Reduced height
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  16.0,
                  20.0,
                  16.0,
                  8.0,
                ), // Reduced padding
                child: _buildModernSectionHeader(
                  context,
                  'Quick Actions',
                  'Manage your business essentials',
                  Icons.bolt_rounded,
                ),
              ),
            ),

            // Quick Access Grid - No change, already reduced
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                ), // Reduced padding
                child: _buildPremiumQuickActions(context),
              ),
            ),

            // Upcoming Jobs Section - Reduced height
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  16.0,
                  20.0,
                  16.0,
                  4.0,
                ), // Reduced padding
                child: _buildModernSectionHeader(
                  context,
                  'Upcoming Jobs',
                  'Your schedule for today',
                  Icons.calendar_today_rounded,
                ),
              ),
            ),

            // Jobs List - Reduced card size
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                16.0,
                8.0,
                16.0,
                20.0,
              ), // Reduced padding
              sliver: _buildPremiumJobsList(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumHeader(BuildContext context, String name, String date) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20), // Reduced padding
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors:
              isDark
                  ? [const Color(0xFF1E3A8A), const Color(0xFF312E81)]
                  : [const Color(0xFF4F46E5), const Color(0xFF7C3AED)],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20), // Reduced radius
          bottomRight: Radius.circular(20), // Reduced radius
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8), // Reduced offset
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Bar with Notification and Profile
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Dashboard',
                style: GoogleFonts.poppins(
                  fontSize: 20, // Reduced font size
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5, // Reduced letter spacing
                ),
              ),
              Row(
                children: [
                  // Notification Icon with Badge
                  IntegratedNotificationWidget(), // Just this one line!
                  // Profile Picture
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProfilePage(),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(10),
                      splashColor: Colors.indigo.withOpacity(0.2),
                      highlightColor: Colors.indigo.withOpacity(0.1),
                      child: Container(
                        height: 36,
                        width: 36,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : 'U',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo.shade800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 6), // Reduced spacing
          // Welcome Message
          Text(
            'Welcome back, $name!',
            style: GoogleFonts.poppins(
              fontSize: 16, // Reduced font size
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2), // Reduced spacing
          Text(
            date,
            style: GoogleFonts.poppins(
              fontSize: 12, // Reduced font size
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Get jobs from UserService
    final jobs = UserService().getJobs;

    // Get calls from UserService
    final calls = UserService().getAllCall?.calls ?? [];

    // Calculate job stats
    int pendingJobs =
        jobs
            .where(
              (job) =>
                  job?.status == 'SCHEDULED' ||
                  job?.status == 'IN_PROGRESS' ||
                  job.status == 'IN_REVIEW',
            )
            .length;

    // Get current date to filter calls for today
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(Duration(days: 1));

    // Filter calls made today
    int callsToday =
        calls.where((call) {
          try {
            final callDate = DateTime.fromMillisecondsSinceEpoch(
              int.parse(call!.startTimestamp),
            );
            return callDate.isAfter(today.subtract(Duration(seconds: 1))) &&
                callDate.isBefore(tomorrow);
          } catch (e) {
            return false;
          }
        }).length;

    return Padding(
      padding: const EdgeInsets.only(top: 16), // Reduced top padding
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TotalCallPage()),
                );
              },
              child: _buildStatCard(
                context,
                isDark ? const Color(0xFF2A2D3E) : Colors.white,
                Icons.call_rounded,
                const Color(0xFF4CAF50),
                callsToday.toString(),
                'Calls Today',
                'Today\'s activity',
              ),
            ),
          ),
          const SizedBox(width: 12), // Reduced spacing
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) =>
                            JobsPage(initialTabIndex: 1), // 1 = Pending tab
                  ),
                );
              },
              child: _buildStatCard(
                context,
                isDark ? const Color(0xFF2A2D3E) : Colors.white,
                Icons.pending_actions_rounded,
                const Color(0xFFFFA000),
                pendingJobs.toString(),
                'Pending Jobs',
                'Needs attention',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    Color backgroundColor,
    IconData icon,
    Color iconColor,
    String value,
    String title,
    String subtitle,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(12), // Reduced padding
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16), // Reduced radius
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10, // Reduced blur
            offset: const Offset(0, 3), // Reduced offset
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8), // Reduced padding
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10), // Reduced radius
                ),
                child: Icon(
                  icon,
                  size: 18, // Reduced icon size
                  color: iconColor,
                ),
              ),
              const Spacer(),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 20, // Reduced font size
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10), // Reduced spacing
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12, // Reduced font size
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: GoogleFonts.poppins(
              fontSize: 10, // Reduced font size
              color: isDark ? Colors.white60 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernSectionHeader(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6), // Reduced padding
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF303030) : const Color(0xFFEEF2FF),
            borderRadius: BorderRadius.circular(8), // Reduced radius
          ),
          child: Icon(
            icon,
            size: 16, // Reduced icon size
            color: isDark ? const Color(0xFF6366F1) : const Color(0xFF4F46E5),
          ),
        ),
        const SizedBox(width: 10), // Reduced spacing
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16, // Reduced font size
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
                letterSpacing: 0.2, // Reduced letter spacing
              ),
            ),
            Text(
              subtitle,
              style: GoogleFonts.poppins(
                fontSize: 10, // Reduced font size
                color: isDark ? Colors.white60 : Colors.black54,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Quick Actions grid and card - kept as is since already optimized

  Widget _buildPremiumJobsList(BuildContext context) {
    final scheduledJobs = UserService().upcomingSceduledJobs;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (scheduledJobs.isEmpty) {
      return SliverToBoxAdapter(child: _buildEmptyJobsCard(context));
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final job = scheduledJobs[index];
        return _buildPremiumJobCard(context, job);
      }, childCount: scheduledJobs.length),
    );
  }

  Widget _buildEmptyJobsCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 160, // Reduced height
      margin: const EdgeInsets.only(bottom: 16), // Reduced margin
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2D3E) : Colors.white,
        borderRadius: BorderRadius.circular(16), // Reduced radius
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10, // Reduced blur
            offset: const Offset(0, 3), // Reduced offset
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12), // Reduced padding
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.calendar_month_rounded,
              size: 24, // Reduced icon size
              color: const Color(0xFF6366F1),
            ),
          ),
          const SizedBox(height: 12), // Reduced spacing
          Text(
            'No scheduled jobs',
            style: GoogleFonts.poppins(
              fontSize: 14, // Reduced font size
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 6), // Reduced spacing
          Text(
            'Tap "New Job" to create your first job',
            style: GoogleFonts.poppins(
              fontSize: 12, // Reduced font size
              color: isDark ? Colors.white60 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
  // Add this to your DashboardPage class - this method is already in your code
  // but we just need to make sure it's included in the class

  // IMPORTANT: Keep the existing _buildPremiumQuickActions method from your code
  // This is the method you already have that's working with the reduced size buttons
  Widget _buildPremiumQuickActions(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio:
          1.8, // Increased aspect ratio makes buttons smaller height-wise
      children: [
        _buildActionCard(
          context,
          'New Job',
          'Create job tickets',
          Icons.work_rounded,
          const Color(0xFF6366F1),
          () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddNewJobPage()),
            );
          },
        ),
        _buildActionCard(
          context,
          'Add Customer',
          'Manage clients',
          Icons.person_add_alt_rounded,
          const Color(0xFF8B5CF6),
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => AddCustomerPage(
                      onCustomerAdded: (Map<String, String> customer) {
                        // Handle customer addition logic
                      },
                    ),
              ),
            );
          },
        ),
        _buildActionCard(
          context,
          'Estimate',
          'Create quotes',
          Icons.description_rounded,
          const Color(0xFF14B8A6),
          () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const EstimatePage()),
            );
          },
        ),
        _buildActionCard(
          context,
          'Invoice',
          'Billing & payments',
          Icons.receipt_long_rounded,
          const Color(0xFFEF4444),
          () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => InvoicePage()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Reducing size by 40%
    final double paddingSize = 12.0; // Reduced from 20
    final double iconContainerPadding = 7.0; // Reduced from 12
    final double iconSize = 14.0; // Reduced from 24
    final double borderRadius = 12.0; // Reduced from 20
    final double titleFontSize = 12.0; // Increased from 10
    final double subtitleFontSize = 10.0; // Increased from 8

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        padding: EdgeInsets.all(paddingSize),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2D3E) : Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8, // Reduced from 15
              offset: const Offset(0, 3), // Reduced from (0, 5)
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Prevents overflow
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(iconContainerPadding),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8), // Reduced from 14
              ),
              child: Icon(icon, size: iconSize, color: color),
            ),
            const Spacer(),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: titleFontSize,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 1), // Reduced spacing
            Text(
              subtitle,
              style: GoogleFonts.poppins(
                fontSize: subtitleFontSize,
                color: isDark ? Colors.white60 : Colors.black54,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumJobCard(BuildContext context, dynamic job) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Format date nicely if possible
    String formattedDate = '';
    String formattedTime = '';
    try {
      final dateTime = DateTime.parse(job.date);
      formattedDate = DateFormat('MMM d, yyyy').format(dateTime);
      formattedTime = DateFormat('h:mm a').format(dateTime);
    } catch (e) {
      formattedDate = job.date?.toString() ?? '';
      formattedTime = '';
    }

    // Get random status for demo purposes
    final statuses = ['Confirmed', 'Pending', 'In Progress'];
    final statusColors = [
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
      const Color(0xFF3B82F6),
    ];
    final random = DateTime.now().millisecond % 3;
    final status = statuses[random];
    final statusColor = statusColors[random];

    return Container(
      margin: const EdgeInsets.only(bottom: 12), // Reduced margin
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2D3E) : Colors.white,
        borderRadius: BorderRadius.circular(16), // Reduced radius
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10, // Reduced blur
            offset: const Offset(0, 3), // Reduced offset
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16), // Reduced radius
        child: Material(
          color: Colors.transparent,
          child: Theme(
            data: Theme.of(context).copyWith(
              dividerColor: Colors.transparent,
              colorScheme: ColorScheme.fromSwatch().copyWith(
                secondary: statusColor,
              ),
            ),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(
                horizontal: 16, // Reduced padding
                vertical: 10, // Reduced padding
              ),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              childrenPadding: const EdgeInsets.fromLTRB(
                16,
                0,
                16,
                16,
              ), // Reduced padding
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Status pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10, // Reduced padding
                          vertical: 4, // Reduced padding
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(
                            8,
                          ), // Reduced radius
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 6, // Reduced icon size
                              color: statusColor,
                            ),
                            const SizedBox(width: 4), // Reduced spacing
                            Text(
                              status,
                              style: GoogleFonts.poppins(
                                fontSize: 10, // Reduced font size
                                fontWeight: FontWeight.w500,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Time
                      Text(
                        formattedTime,
                        style: GoogleFonts.poppins(
                          fontSize: 11, // Reduced font size
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8), // Reduced spacing

                  Text(
                    job.title?.toString() ?? 'Untitled Job',
                    style: GoogleFonts.poppins(
                      fontSize: 14, // Reduced font size
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 2), // Reduced spacing
                  // Customer row
                  Row(
                    children: [
                      const Icon(
                        Icons.person_rounded,
                        size: 12, // Reduced icon size
                        color: Color(0xFF64748B),
                      ),
                      const SizedBox(width: 4), // Reduced spacing
                      Text(
                        job.customer?.toString() ?? 'No Customer',
                        style: GoogleFonts.poppins(
                          fontSize: 12, // Reduced font size
                          color:
                              isDark ? Colors.white70 : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              children: [
                const Divider(height: 20), // Reduced height
                // Details grid
                Row(
                  children: [
                    Expanded(
                      child: _buildJobDetailItem(
                        context,
                        Icons.calendar_today_rounded,
                        'Date',
                        formattedDate,
                        const Color(0xFF3B82F6),
                      ),
                    ),
                    const SizedBox(width: 12), // Reduced spacing
                    Expanded(
                      child: _buildJobDetailItem(
                        context,
                        Icons.assignment_ind_rounded,
                        'Assigned To',
                        job.assignTo?.toString() ?? 'Unassigned',
                        const Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12), // Reduced spacing
                // Description
                _buildJobDetailItem(
                  context,
                  Icons.description_rounded,
                  'Description',
                  job.description?.toString() ?? 'No description available',
                  const Color(0xFF10B981),
                  fullWidth: true,
                ),

                const SizedBox(height: 12), // Reduced spacing
                // Contact info
                _buildJobDetailItem(
                  context,
                  Icons.email_rounded,
                  'Contact',
                  job.email?.toString() ?? 'No contact information',
                  const Color(0xFFF59E0B),
                  fullWidth: true,
                ),

                const SizedBox(height: 12), // Reduced spacing
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(
                          Icons.phone_rounded,
                          size: 14,
                        ),
                        label: const Text(
                          'Call',
                          style: TextStyle(fontSize: 12),
                        ),
                        onPressed: () async {
                          final Uri callUri = Uri(scheme: 'tel', path: '+911234567890'); // Replace with your number
                          if (await canLaunchUrl(callUri)) {
                            await launchUrl(callUri);
                          } else {
                            throw 'Could not launch $callUri';
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(
                          Icons.email_rounded,
                          size: 14,
                        ),
                        label: const Text(
                          'Email',
                          style: TextStyle(fontSize: 12),
                        ),
                        onPressed: () async {
                          final Uri emailUri = Uri(
                            scheme: 'mailto',
                            path: 'example@email.com', // Replace with your email
                            query: 'subject=Hello&body=Hi, I wanted to reach out to you.', // Optional
                          );
                          if (await canLaunchUrl(emailUri)) {
                            await launchUrl(emailUri);
                          } else {
                            throw 'Could not launch $emailUri';
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isDark ? Colors.white : const Color(0xFF3B82F6),
                          side: BorderSide(
                            color: isDark
                                ? Colors.white30
                                : const Color(0xFF3B82F6).withOpacity(0.5),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                  ],
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildJobDetailItem(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    Color iconColor, {
    bool fullWidth = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(10), // Reduced padding
      decoration: BoxDecoration(
        color: isDark ? Colors.black12 : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10), // Reduced radius
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4), // Reduced padding
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6), // Reduced radius
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 12, // Reduced icon size
                ),
              ),
              const SizedBox(width: 6), // Reduced spacing
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 10, // Reduced font size
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6), // Reduced spacing
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: fullWidth ? 12 : 11, // Reduced font size
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : Colors.black87,
            ),
            maxLines: fullWidth ? 3 : 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme
        .of(context)
        .brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
      isDarkMode ? const Color(0xFF121212) : const Color(0xFFF7F9FC),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Premium Header
            SliverToBoxAdapter(child: _buildProfileHeader(context)),

            // Settings Categories
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 10),
              sliver: SliverToBoxAdapter(
                child: _buildSectionTitle(context, 'Account Settings'),
              ),
            ),

            // Account Settings
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildSettingCard(
                    context,
                    Icons.settings_rounded,
                    'Settings',
                    'App preferences and configuration',
                    const Color(0xFF64748B),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SettingsPage(),
                        ),
                      );
                    },
                  ),
                  _buildSettingCard(
                    context,
                    Icons.person_rounded,
                    'Profile',
                    'Manage your personal information',
                    const Color(0xFF6366F1),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfilePage(),
                        ),
                      );
                    },
                  ),
                  _buildSettingCard(
                    context,
                    Icons.credit_card_rounded,
                    'Billing',
                    'Subscription and payment details',
                    const Color(0xFF10B981),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => BillingPage()),
                      );
                    },
                  ),
                ]),
              ),
            ),

            // Preferences Category
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 10),
              sliver: SliverToBoxAdapter(
                child: _buildSectionTitle(context, 'Business Tools'),
              ),
            ),

            // Business Tools
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // _buildSettingCard(
                  //   context,
                  //   Icons.people_alt_rounded,
                  //   'Active Agents',
                  //   'Manage your team members',
                  //   const Color(0xFFF59E0B),
                  //   onTap: () {
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(
                  //         builder: (context) => const AgentDashboard(),
                  //       ),
                  //     );
                  //   },
                  // ),
                  _buildSettingCard(
                    context,
                    Icons.email_rounded,
                    'Email Settings',
                    'Configure email templates and notifications',
                    const Color(0xFFEF4444),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => EmailPage()),
                      );
                    },
                  ),
                ]),
              ),
            ),
            // Appearance Category
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 10),
              sliver: SliverToBoxAdapter(
                child: _buildSectionTitle(context, 'Appearance'),
              ),
            ),

            // Dark Mode
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(child: _buildThemeToggleCard(context)),
            ),

            // Logout Section
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 40),
              sliver: SliverToBoxAdapter(child: _buildLogoutButton(context)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    final isDarkMode = Theme
        .of(context)
        .brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E2E) : Colors.white,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Page Title
          Row(
            children: [
              Text(
                'Profile',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Profile Content
          Row(
            children: [
              // Avatar
              Container(
                height: 80,
                width: 80,
                decoration: BoxDecoration(
                  color:
                  isDarkMode
                      ? const Color(0xFF6366F1)
                      : const Color(0xFF4F46E5),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDarkMode ? Colors.white24 : Colors.white,
                    width: 4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    UserService().getUser?.name.isNotEmpty ?? false
                        ? UserService().getUser!.name
                        .split(' ')
                        .map((e) => e[0])
                        .take(2)
                        .join()
                        .toUpperCase()
                        : 'U',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 20),

              // User Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      UserService().getUser?.name ?? 'User',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      UserService().getUser?.email ?? 'user@example.com',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: isDarkMode ? Colors.white70 : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Pro Account',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF10B981),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final isDarkMode = Theme
        .of(context)
        .brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white : Colors.black87,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingCard(BuildContext context,
      IconData icon,
      String title,
      String subtitle,
      Color iconColor, {
        VoidCallback? onTap,
      }) {
    final isDarkMode = Theme
        .of(context)
        .brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icon
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 22, color: iconColor),
                ),

                const SizedBox(width: 16),

                // Text Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: isDarkMode ? Colors.white60 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),

                // Arrow
                Icon(
                  Icons.chevron_right_rounded,
                  color: isDarkMode ? Colors.white38 : Colors.black26,
                  size: 26,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThemeToggleCard(BuildContext context) {
    final isDarkMode = Theme
        .of(context)
        .brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: SwitchListTile(
          secondary: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              size: 22,
              color: const Color(0xFF6366F1),
            ),
          ),
          title: Text(
            'Dark Mode',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          subtitle: Text(
            isDarkMode ? 'Switch to light theme' : 'Switch to dark theme',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: isDarkMode ? Colors.white60 : Colors.black54,
            ),
          ),
          value: isDarkMode,
          activeColor: const Color(0xFF6366F1),
          onChanged: (value) {
            final mainScreenState =
            context.findAncestorStateOfType<_MainScreenState>();
            mainScreenState?._toggleDarkMode(value);
          },
        ),
      ),
    );
  }



  static const kAccent = Color(0xFF6366F1); // your accent color

  Widget _buildLogoutButton(BuildContext context) {
    final isDarkMode = Theme
        .of(context)
        .brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF111827) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: kAccent.withOpacity(0.18),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _logout(context), // (logic unchanged)
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Leading icon pill
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: kAccent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    size: 22,
                    color: kAccent,
                  ),
                ),
                const SizedBox(width: 16),
                // Title + subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Logout',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: kAccent,
                        ),
                      ),
                      Text(
                        'Sign out from your account',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: isDarkMode ? Colors.white60 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: isDarkMode ? Colors.white60 : Colors.black45,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _logout(BuildContext context) async {
    // Confirmation dialog (logic unchanged)
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) =>
          AlertDialog(
            backgroundColor:
            Theme
                .of(context)
                .brightness == Brightness.dark
                ? const Color(0xFF0F172A)
                : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: kAccent.withOpacity(0.18)),
            ),
            titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            contentPadding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: kAccent.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                      Icons.logout_rounded, color: kAccent, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  'Logout',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: Theme
                        .of(context)
                        .brightness == Brightness.dark
                        ? Colors.white
                        : const Color(0xFF111827),
                  ),
                ),
              ],
            ),
            content: Text(
              'Are you sure you want to logout?',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Theme
                    .of(context)
                    .brightness == Brightness.dark
                    ? Colors.white70
                    : Colors.black87,
              ),
            ),
            actions: [
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: kAccent.withOpacity(0.5)),
                  foregroundColor: kAccent,
                  padding: const EdgeInsets.symmetric(
                      vertical: 12, horizontal: 18),
                  textStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kAccent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                      vertical: 12, horizontal: 18),
                  textStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Logout'),
              ),
            ],
          ),
    ) ??
        false;

    if (!shouldLogout) return;

    // Loading dialog (logic unchanged)
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
      const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(kAccent),
        ),
      ),
    );

    try {
<<<<<<< HEAD
      await UserService().logout();
=======
      await Provider.of<AuthProvider>(context, listen: false).logout();
>>>>>>> phase1task

      // Close loading dialog
      Navigator.of(context, rootNavigator: true).pop();

      // Navigate to login (logic unchanged)
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
      );
    } catch (e) {
      // Close loading dialog
      Navigator.of(context, rootNavigator: true).pop();

      // Error snackbar (logic unchanged)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error logging out. Please try again.',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
