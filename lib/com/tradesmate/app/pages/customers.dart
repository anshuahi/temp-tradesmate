import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../components/HomePage.dart';
import '../models/customer.dart';
import '../models/job.dart';
import '../service/user_service.dart';
<<<<<<< HEAD
=======
import '../api-integration/get-customer-details.dart';
>>>>>>> phase1task
import 'Add_customer.dart';
import 'editCustomerPage.dart'; // Add this import for Job model

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  String _searchQuery = '';
<<<<<<< HEAD
  late List<Customer> customers;
=======
  List<Customer> customers = [];
  bool _isLoading = true;
>>>>>>> phase1task
  int? _selectedCustomerIndex;
  String _selectedTab = 'Contact'; // Track selected tab

  // Modern color palette
  final Color _primaryColor = const Color(0xFF6C5CE7);
  final Color _accentColor = const Color(0xFFFF9FF3);
  final Color _tertiaryColor = const Color(0xFF00CEC9);
  final Color _callColor = const Color(0xFF00B894);
  final Color _messageColor = const Color(0xFF0984E3);

  @override
  void initState() {
    super.initState();
<<<<<<< HEAD
    customers = UserService().getCustomers;
=======
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final fetchedCustomers = await getAllCustomers(UserService().agentId);
      setState(() {
        customers = fetchedCustomers;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        customers = UserService().getCustomers;
        _isLoading = false;
      });
    }
>>>>>>> phase1task
  }

  List<Customer> get filteredCustomers {
    if (_searchQuery.isEmpty) {
      return customers;
    } else {
      return customers
          .where(
            (customer) =>
                customer.name.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ||
                customer.email.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ||
                customer.phone.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ),
          )
          .toList();
    }
  }

  // Function to make a phone call
  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      throw 'Could not launch $launchUri';
    }
  }

  Future<void> _sendMessage(String phoneNumber) async {
    final Uri smsUri = Uri(
      scheme: 'sms',
      path: phoneNumber,
      // Optionally add a pre-filled message
      // queryParameters: {'body': 'Hello, this is a message from [Your App Name]'},
    );

    try {
      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri);
      } else {
        // Handle the case where SMS is not available
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open messaging app')),
          );
        }
      }
    } catch (e) {
      // Handle any errors
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error opening messaging app: $e')),
        );
      }
    }
  }

  // Function to navigate to edit customer page
  void _navigateToEditCustomer(Customer customer) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditCustomerPage(customer: customer),
      ),
    ).then((result) {
      // If customer was edited successfully, refresh the list
      if (result == true) {
        setState(() {
          customers = UserService().getCustomers;
          _selectedCustomerIndex = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDarkMode ? const Color(0xFF10101E) : const Color(0xFFF7F8FC);
    final cardColor = isDarkMode ? const Color(0xFF1A1B36) : Colors.white;
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final secondaryTextColor = isDarkMode ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Background design elements
            Positioned(
              top: -100,
              right: -100,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      _primaryColor.withOpacity(0.2),
                      _primaryColor.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),

            Positioned(
              bottom: -80,
              left: -80,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      _accentColor.withOpacity(0.2),
                      _accentColor.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),

            // Main content
            Column(
              children: [
                _buildTopBar(context, isDarkMode, textColor),
                // _buildFiltersBar(isDarkMode),
                _buildSearchBar(isDarkMode),
                _buildCustomerCount(textColor, secondaryTextColor, isDarkMode),
                Expanded(
                  child: Stack(
                    children: [
                      // Customer list
<<<<<<< HEAD
                      filteredCustomers.isEmpty
                          ? _buildEmptyState(isDarkMode)
                          : _buildCustomerList(
                            isDarkMode,
                            cardColor,
                            textColor,
                          ),
=======
                      _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : filteredCustomers.isEmpty
                              ? _buildEmptyState(isDarkMode)
                              : _buildCustomerList(
                                isDarkMode,
                                cardColor,
                                textColor,
                              ),
>>>>>>> phase1task

                      // Selected customer details panel (slides in from right)
                      if (_selectedCustomerIndex != null)
                        _buildCustomerDetailsPanel(
                          filteredCustomers[_selectedCustomerIndex!],
                          isDarkMode,
                          cardColor,
                          textColor,
                        ),
                    ],
                  ),
                ),
              ],
            ),
<<<<<<< HEAD

            // Floating action button (add customer)
=======
>>>>>>> phase1task
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, bool isDarkMode, Color textColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color:
                        isDarkMode
                            ? Colors.grey.shade800.withOpacity(0.8)
                            : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    LucideIcons.arrowLeft,
                    color: isDarkMode ? Colors.white : Colors.black,
                    size: 18,
                  ),
                ),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => MainScreen()),
                  );
                },
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customers',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  Text(
                    'Manage your customer relationships',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color:
                          isDarkMode
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              _buildActionCircle(
                LucideIcons.userPlus,
                _accentColor,
                isDarkMode,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => AddCustomerPage(
                            onCustomerAdded: (Map<String, String> customer) {},
                          ),
                    ),
                  ).then((_) {
<<<<<<< HEAD
                    setState(() {
                      customers = UserService().getCustomers;
                    });
=======
                    _loadCustomers();
>>>>>>> phase1task
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCircle(
    IconData icon,
    Color color,
    bool isDarkMode,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color:
              isDarkMode ? Colors.grey.shade800.withOpacity(0.8) : Colors.white,
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }

  Widget _buildFiltersBar(bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      height: 40,
      decoration: BoxDecoration(
        color:
            isDarkMode
                ? Colors.grey.shade800.withOpacity(0.3)
                : Colors.grey.shade200.withOpacity(0.5),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _primaryColor,
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: _primaryColor.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                'All',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              alignment: Alignment.center,
              child: Text(
                'Active',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDarkMode ? Colors.white60 : Colors.black54,
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              alignment: Alignment.center,
              child: Text(
                'Recent',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDarkMode ? Colors.white60 : Colors.black54,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1A1B36) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
              _selectedCustomerIndex = null;
            });
          },
          style: GoogleFonts.poppins(
            color: isDarkMode ? Colors.white : Colors.black87,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: 'Search customers',
            hintStyle: GoogleFonts.poppins(
              color: isDarkMode ? Colors.grey.shade500 : Colors.grey.shade500,
              fontSize: 14,
            ),
            prefixIcon: Icon(
              LucideIcons.search,
              color: isDarkMode ? Colors.grey.shade500 : Colors.grey.shade500,
              size: 18,
            ),
            suffixIcon:
                _searchQuery.isNotEmpty
                    ? IconButton(
                      icon: Icon(
                        LucideIcons.x,
                        color:
                            isDarkMode
                                ? Colors.grey.shade500
                                : Colors.grey.shade500,
                        size: 16,
                      ),
                      onPressed: () {
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                    : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerCount(
    Color textColor,
    Color secondaryTextColor,
    bool isDarkMode,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${filteredCustomers.length} ',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _primaryColor,
                  ),
                ),
                TextSpan(
                  text:
                      filteredCustomers.length == 1 ? 'customer' : 'customers',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              Text(
                'Sort by: ',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color:
                      isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              Text(
                'Name',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: isDarkMode ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Icon(
                LucideIcons.chevronDown,
                size: 16,
                color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDarkMode) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(LucideIcons.users, size: 60, color: _primaryColor),
          ),
          const SizedBox(height: 24),
          Text(
            _searchQuery.isEmpty ? 'No customers yet' : 'No matching customers',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              _searchQuery.isEmpty
                  ? 'Add your first customer to get started with your business'
                  : 'Try a different search term or clear filters',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 32),
          if (_searchQuery.isEmpty)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => AddCustomerPage(
                          onCustomerAdded: (Map<String, String> customer) {},
                        ),
                  ),
                );
              },
              icon: const Icon(LucideIcons.userPlus, size: 18),
              label: Text(
                'Add Customer',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCustomerList(bool isDarkMode, Color cardColor, Color textColor) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80, top: 8),
      itemCount: filteredCustomers.length,
      itemBuilder: (context, index) {
        return _buildCustomerCard(
          filteredCustomers[index],
          context,
          isDarkMode,
          cardColor,
          textColor,
          index,
        );
      },
    );
  }

  Widget _buildCustomerCard(
    Customer customer,
    BuildContext context,
    bool isDarkMode,
    Color cardColor,
    Color textColor,
    int index,
  ) {
    // Get initials for avatar
    final initials =
        customer.name.isNotEmpty
            ? customer.name
                .split(' ')
                .map((e) => e.isNotEmpty ? e[0] : '')
                .join('')
            : '?';

    // Determine if this customer is selected
    final isSelected = _selectedCustomerIndex == index;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: EdgeInsets.fromLTRB(16, 0, 16, 8),
      decoration: BoxDecoration(
        color:
            isSelected
                ? _primaryColor.withOpacity(0.1)
                : (isDarkMode ? cardColor : Colors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? _primaryColor : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            setState(() {
              if (_selectedCustomerIndex == index) {
                _selectedCustomerIndex = null;
              } else {
                _selectedCustomerIndex = index;
              }
            });
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Avatar with status indicator
                Stack(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: _getAvatarColors(index),
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: _getAvatarColors(index)[0].withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          initials.length > 2
                              ? initials.substring(0, 2)
                              : initials,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    if (index % 3 == 0) // Arbitrary condition for demo purposes
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Color(0xFF4CD964),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDarkMode ? cardColor : Colors.white,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                // Customer details
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.name,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? _primaryColor : textColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          customer.phone,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color:
                                isDarkMode
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),

                // Quick actions
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildQuickActionButton(
                      LucideIcons.phoneCall,
                      _callColor,
                      isDarkMode,
                      () {
                        // Call action
                        _makePhoneCall(customer.phone);
                      },
                    ),
                    const SizedBox(width: 8),
                    _buildQuickActionButton(
                      LucideIcons.messageSquare,
                      _messageColor,
                      isDarkMode,
                      () {
                        // Message action
                        _sendMessage(customer.phone);
                      },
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

  List<Color> _getAvatarColors(int index) {
    // Multiple gradient options
    List<List<Color>> gradients = [
      [const Color(0xFF6C5CE7), const Color(0xFF8E44AD)], // Purple
      [const Color(0xFF00CEC9), const Color(0xFF2980B9)], // Teal to Blue
      [const Color(0xFFFF9FF3), const Color(0xFFE84393)], // Pink
      [const Color(0xFFFD79A8), const Color(0xFFE84393)], // Rose
      [const Color(0xFF0984E3), const Color(0xFF6C5CE7)], // Blue to Purple
    ];

    return gradients[index % gradients.length];
  }

  Widget _buildQuickActionButton(
    IconData icon,
    Color color,
    bool isDarkMode,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }

  Widget _buildCustomerDetailsPanel(
    Customer customer,
    bool isDarkMode,
    Color cardColor,
    Color textColor,
  ) {
    // Get screen size
    final Size screenSize = MediaQuery.of(context).size;

    // Get initials for avatar
    final initials =
        customer.name.isNotEmpty
            ? customer.name
                .split(' ')
                .map((e) => e.isNotEmpty ? e[0] : '')
                .join('')
            : '?';

    // Create empty list for jobs since we're not using getJobsByCustomer
    final List<Job> customerJobs = [];

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      right: 0,
      top: 0,
      bottom: 0,
      width: screenSize.width * 0.85,
      child: GestureDetector(
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity! > 500) {
            setState(() {
              _selectedCustomerIndex = null;
            });
          }
        },
        child: Card(
          margin: EdgeInsets.zero,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              bottomLeft: Radius.circular(24),
            ),
          ),
          color: isDarkMode ? const Color(0xFF1A1B36) : Colors.white,
          elevation: 10,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header section with close button
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Customer Details',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          LucideIcons.x,
                          size: 16,
                          color: isDarkMode ? Colors.white70 : Colors.black87,
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          _selectedCustomerIndex = null;
                        });
                      },
                    ),
                  ],
                ),
              ),

              // Customer profile section
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: _getAvatarColors(_selectedCustomerIndex!),
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: _getAvatarColors(
                              _selectedCustomerIndex!,
                            )[0].withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          initials.length > 2
                              ? initials.substring(0, 2)
                              : initials,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 22,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customer.name,
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _tertiaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Active Customer',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: _tertiaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Tab bar for contact details and jobs
              Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                height: 45,
                decoration: BoxDecoration(
                  color:
                      isDarkMode
                          ? Colors.black.withOpacity(0.2)
                          : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedTab = 'Contact';
                          });
                        },
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color:
                                _selectedTab == 'Contact'
                                    ? _primaryColor
                                    : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow:
                                _selectedTab == 'Contact'
                                    ? [
                                      BoxShadow(
                                        color: _primaryColor.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                    : null,
                          ),
                          child: Text(
                            'Contact',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color:
                                  _selectedTab == 'Contact'
                                      ? Colors.white
                                      : (isDarkMode
                                          ? Colors.white60
                                          : Colors.black54),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Expanded(
                    //   child: GestureDetector(
                    //     onTap: () {
                    //       setState(() {
                    //         _selectedTab = 'Jobs';
                    //       });
                    //     },
                    //     child: Container(
                    //       alignment: Alignment.center,
                    //       decoration: BoxDecoration(
                    //         color:
                    //             _selectedTab == 'Jobs'
                    //                 ? _primaryColor
                    //                 : Colors.transparent,
                    //         borderRadius: BorderRadius.circular(12),
                    //         boxShadow:
                    //             _selectedTab == 'Jobs'
                    //                 ? [
                    //                   BoxShadow(
                    //                     color: _primaryColor.withOpacity(0.3),
                    //                     blurRadius: 8,
                    //                     offset: const Offset(0, 2),
                    //                   ),
                    //                 ]
                    //                 : null,
                    //       ),
                    //       child: Text(
                    //         'Jobs',
                    //         style: GoogleFonts.poppins(
                    //           fontSize: 14,
                    //           fontWeight: FontWeight.w600,
                    //           color:
                    //               _selectedTab == 'Jobs'
                    //                   ? Colors.white
                    //                   : (isDarkMode
                    //                       ? Colors.white60
                    //                       : Colors.black54),
                    //         ),
                    //       ),
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),

              // Content based on selected tab
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child:
                        _selectedTab == 'Contact'
                            ? _buildContactTab(customer, isDarkMode, textColor)
                            : _buildJobsTab(
                              customer,
                              customerJobs,
                              isDarkMode,
                              textColor,
                            ),
                  ),
                ),
              ),

              // Action buttons
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color:
                      isDarkMode
                          ? Colors.black.withOpacity(0.2)
                          : Colors.grey.shade50,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    bottomLeft: Radius.circular(24),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildActionButton(
                      'Call',
                      LucideIcons.phoneCall,
                      _callColor,
                      isDarkMode,
                      () {
                        // Call functionality
                        _makePhoneCall(customer.phone);
                      },
                    ),

                    _buildActionButton(
                      'Edit',
                      LucideIcons.edit,
                      _primaryColor,
                      isDarkMode,
                      () {
                        _navigateToEditCustomer(customer);
                      },
                    ),
                    _buildActionButton(
                      'Delete',
                      LucideIcons.trash2,
                      Colors.red.shade400,
                      isDarkMode,
                      () {
                        // Delete functionality
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Contact Tab Content
  Widget _buildContactTab(Customer customer, bool isDarkMode, Color textColor) {
    return ListView(
      children: [
        _buildContactInfoItem(
          'Phone Number',
          customer.phone,
          LucideIcons.phone,
          _callColor,
          isDarkMode,
          textColor,
        ),
        const SizedBox(height: 16),
        _buildContactInfoItem(
          'Email',
          customer.email,
          LucideIcons.mail,
          _tertiaryColor,
          isDarkMode,
          textColor,
        ),
        const SizedBox(height: 16),
        _buildContactInfoItem(
          'Address',
          customer.address,
          LucideIcons.mapPin,
          _accentColor,
          isDarkMode,
          textColor,
        ),
        const SizedBox(height: 24),
        // Text(
        //   'Recent Activity',
        //   style: GoogleFonts.poppins(
        //     fontSize: 16,
        //     fontWeight: FontWeight.w600,
        //     color: textColor,
        //   ),
        // ),
        const SizedBox(height: 12),
        // _buildActivityItem(
        //   'Invoice sent',
        //   'Yesterday at 2:30 PM',
        //   LucideIcons.fileText,
        //   _primaryColor,
        //   isDarkMode,
        // ),
        // const SizedBox(height: 12),
        // _buildActivityItem(
        //   'Phone call',
        //   'Jan 15, 2023 at 10:45 AM',
        //   LucideIcons.phoneCall,
        //   _callColor,
        //   isDarkMode,
        // ),
      ],
    );
  }

  // Jobs Tab Content
  Widget _buildJobsTab(
    Customer customer,
    List<Job> jobs,
    bool isDarkMode,
    Color textColor,
  ) {
    // Just display the jobs provided or empty state
    return jobs.isEmpty
        ? _buildEmptyJobsState(isDarkMode)
        : ListView.builder(
          itemCount: jobs.length,
          itemBuilder: (context, index) {
            return _buildJobItem(jobs[index], isDarkMode, textColor);
          },
        );
  }

  Widget _buildEmptyJobsState(bool isDarkMode) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(LucideIcons.briefcase, size: 40, color: _primaryColor),
          ),
          const SizedBox(height: 16),
          Text(
            'No jobs yet',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create a new job for this customer',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
              //textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              // Navigate to create job
            },
            icon: const Icon(LucideIcons.plusCircle, size: 16),
            label: Text(
              'New Job',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobItem(Job job, bool isDarkMode, Color textColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.black.withOpacity(0.2) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _getJobStatusColor(job.status).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  job.title,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getJobStatusColor(job.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  job.status,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _getJobStatusColor(job.status),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                LucideIcons.calendarDays,
                size: 14,
                color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
              const SizedBox(width: 6),
              Text(
                job.date,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color:
                      isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              const SizedBox(width: 16),
              Icon(
                LucideIcons.dollarSign,
                size: 14,
                color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
              const SizedBox(width: 6),
              Text(
                '\${job.amount}',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          if (job.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              job.description,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade700,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Color _getJobStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'in progress':
        return _primaryColor;
      case 'scheduled':
        return _tertiaryColor;
      case 'cancelled':
        return Colors.red.shade400;
      default:
        return Colors.grey;
    }
  }

  Widget _buildContactInfoItem(
    String label,
    String value,
    IconData icon,
    Color color,
    bool isDarkMode,
    Color textColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.black.withOpacity(0.2) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: isDarkMode ? Colors.white60 : Colors.grey.shade600,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              LucideIcons.copy,
              size: 16,
              color: isDarkMode ? Colors.white60 : Colors.grey.shade600,
            ),
            onPressed: () {
              // Copy to clipboard
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(
    String title,
    String time,
    IconData icon,
    Color color,
    bool isDarkMode,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              Text(
                time,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: isDarkMode ? Colors.white60 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    String label,
    IconData icon,
    Color color,
    bool isDarkMode,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: isDarkMode ? Colors.white70 : Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
