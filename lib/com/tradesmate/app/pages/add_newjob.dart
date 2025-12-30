import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

<<<<<<< HEAD
=======
import '../api-integration/get-business-details.dart';
>>>>>>> phase1task
import '../api-integration/get-customer-details.dart';
import '../api-integration/get-jobs.dart';
import '../api-integration/get-technician-details.dart';
import '../components/HomePage.dart';
import '../models/customer.dart';
import '../models/job.dart';
import '../models/technician.dart';
import '../service/user_service.dart';
import 'Add_customer.dart';
import 'add_technician.dart';

class AddNewJobPage extends StatefulWidget {
  const AddNewJobPage({super.key});

  @override
  _AddNewJobPageState createState() => _AddNewJobPageState();
}

class _AddNewJobPageState extends State<AddNewJobPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _assignToController = TextEditingController();
  final _customerController = TextEditingController();
  DateTime? _selectedDate = DateTime.now();
  TimeOfDay? _selectedTime = TimeOfDay.now();
  bool _isSubmitting = false;

  String? _selectedAssignee;
  Customer? _selectedCustomer;

  // Premium modern color palette
  final Color _primaryColor = const Color(0xFF6C5CE7);
  final Color _accentColor = const Color(0xFFFF9FF3);
  final Color _tertiaryColor = const Color(0xFF00CEC9);

  // Animation controllers
  bool _titleFocused = false;
  bool _descriptionFocused = false;

  bool _isLoadingCustomers = true;
  List<Customer> _customers = [];

  bool _isLoadingTechnicians = true;
  List<Technician> _technicians = [];
  Technician? _selectedTechnicianObj;

  @override
  void initState() {
    super.initState();
<<<<<<< HEAD
    _loadTechnicians();
    _loadCustomers();
=======
    _initializeData();
  }

  Future<void> _initializeData() async {
    // Ensure businessId is available
    if (UserService().businessId.isEmpty) {
      await getAllBusinesses();
    }
    
    // Once businessId is hopefully available, load customers and technicians
    await Future.wait([
      _loadTechnicians(),
      _loadCustomers(),
    ]);
>>>>>>> phase1task
  }

  void _navigateToAddTechnician() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddTechnicianPage()),
    ).then((_) => _loadTechnicians()); // Reload technicians when returning
  }

  void _navigateToAddCustomer() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => AddCustomerPage(
              onCustomerAdded: (Map<String, String> customer) {
                // Handle customer addition callback if needed
              },
            ),
      ),
    ).then((_) {
      _loadCustomers(); // Reload customers after returning
    });
  }

  Future<void> _loadCustomers() async {
    setState(() {
      _isLoadingCustomers = true;
    });

    try {
<<<<<<< HEAD
      String agentId = UserService().agentId ?? "";
      if (agentId.isNotEmpty) {
        final customersList = await getAllCustomers(agentId);
=======
      if (UserService().businessId.isNotEmpty) {
        final customersList = await getAllCustomers(""); // agentId is unused in API now
>>>>>>> phase1task
        setState(() {
          _customers = customersList;
          _isLoadingCustomers = false;
        });
      } else {
        setState(() {
          _customers = [];
          _isLoadingCustomers = false;
        });
      }
    } catch (e) {
      print("Error loading customers: $e");
      setState(() {
        _customers = [];
        _isLoadingCustomers = false;
      });
    }
  }

  Future<void> _loadTechnicians() async {
    setState(() {
      _isLoadingTechnicians = true;
    });

    try {
<<<<<<< HEAD
      String agentId = UserService().agentId ?? "";
      if (agentId.isNotEmpty) {
        final techniciansList = await TechnicianService.getAllTechnicians(
          agentId,
        );
=======
      if (UserService().businessId.isNotEmpty) {
        final techniciansList = await TechnicianService.getAllTechnicians(""); // agentId is unused in API now
>>>>>>> phase1task

        setState(() {
          _technicians = techniciansList;
          _isLoadingTechnicians = false;
        });
      } else {
<<<<<<< HEAD
        print("No agent ID available");
        setState(() {
          _technicians = []; // Ensure it's an empty list, not null
=======
        print("No business ID available for technicians");
        setState(() {
          _technicians = [];
>>>>>>> phase1task
          _isLoadingTechnicians = false;
        });
      }
    } catch (e) {
      print("Error loading technicians: $e");
<<<<<<< HEAD

      // Make sure to set an empty list to prevent null issues
      setState(() {
        _technicians = []; // Always set to empty list, never null
=======
      setState(() {
        _technicians = [];
>>>>>>> phase1task
        _isLoadingTechnicians = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDarkMode ? const Color(0xFF10101E) : const Color(0xFFF7F8FC);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: _buildAppBar(isDarkMode),
      body: Stack(
        children: [
          // Background design elements (similar to CustomersPage)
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

          // Main Form
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Form title
                      Container(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Create New Job',
                              style: GoogleFonts.poppins(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color:
                                    isDarkMode ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Fill in the details below to schedule a new job',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color:
                                    isDarkMode
                                        ? Colors.grey.shade400
                                        : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Job basics section
                      Container(
                        margin: const EdgeInsets.only(bottom: 24),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color:
                              isDarkMode
                                  ? const Color(0xFF1A1B36)
                                  : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: _primaryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    LucideIcons.clipboardList,
                                    color: _primaryColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Job Details',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        isDarkMode
                                            ? Colors.white
                                            : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _buildAnimatedTextField(
                              controller: _titleController,
                              label: 'Job Title',
                              icon: LucideIcons.tag,
                              isDarkMode: isDarkMode,
                              focused: _titleFocused,
                              onFocusChange: (hasFocus) {
                                setState(() {
                                  _titleFocused = hasFocus;
                                });
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildAnimatedTextField(
                              controller: _descriptionController,
                              label: 'Description',
                              icon: LucideIcons.alignLeft,
                              isDarkMode: isDarkMode,
                              maxLines: 4,
                              focused: _descriptionFocused,
                              onFocusChange: (hasFocus) {
                                setState(() {
                                  _descriptionFocused = hasFocus;
                                });
                              },
                            ),
                          ],
                        ),
                      ),

                      // Schedule section
                      Container(
                        margin: const EdgeInsets.only(bottom: 24),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color:
                              isDarkMode
                                  ? const Color(0xFF1A1B36)
                                  : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: _tertiaryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    LucideIcons.calendarClock,
                                    color: _tertiaryColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Schedule',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        isDarkMode
                                            ? Colors.white
                                            : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _buildDateTimeField(isDarkMode),
                          ],
                        ),
                      ),

                      // Assignment section
                      Container(
                        margin: const EdgeInsets.only(bottom: 24),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color:
                              isDarkMode
                                  ? const Color(0xFF1A1B36)
                                  : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: _accentColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    LucideIcons.users,
                                    color: _accentColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Assignment',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        isDarkMode
                                            ? Colors.white
                                            : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _buildTechnicianCard(isDarkMode),
                            const SizedBox(height: 24),
                            _buildCustomerCard(isDarkMode),
                          ],
                        ),
                      ),

                      // Submit Button
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 16),
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _submitForm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryColor,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                isDarkMode
                                    ? Colors.grey.shade700
                                    : Colors.grey.shade300,
                            minimumSize: const Size(double.infinity, 56),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                            shadowColor: _primaryColor.withOpacity(0.3),
                          ),
                          child:
                              _isSubmitting
                                  ? SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                  : Text(
                                    'Create Job',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                        ),
                      ),

                      // Bottom space for scrolling
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDarkMode) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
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
          Navigator.pop(context);
        },
      ),
      actions: [
        // Help button
        Container(
          margin: const EdgeInsets.only(right: 16),
          child: IconButton(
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
                LucideIcons.helpCircle,
                color: _tertiaryColor,
                size: 18,
              ),
            ),
            onPressed: () {
              // Show help tooltip or dialog
            },
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data:
              Theme.of(context).brightness == Brightness.dark
                  ? ThemeData.dark().copyWith(
                    primaryColor: _primaryColor,
                    colorScheme: ColorScheme.dark(primary: _primaryColor),
                  )
                  : ThemeData.light().copyWith(
                    primaryColor: _primaryColor,
                    colorScheme: ColorScheme.light(primary: _primaryColor),
                  ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext builder) {
        bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

        // Get current time and adjust minutes to be divisible by 5
        final now = DateTime.now();
        final adjustedMinute = (now.minute ~/ 5) * 5;

        // Create a DateTime with minutes adjusted to be divisible by the interval
        final adjustedDateTime = DateTime(
          2023,
          1,
          1,
          _selectedTime?.hour ?? now.hour,
          _selectedTime != null
              ? (_selectedTime!.minute ~/ 5) * 5
              : adjustedMinute,
        );

        return Container(
          height:
              MediaQuery.of(context).copyWith().size.height /
              2.5, // Slightly taller
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF1A1B36) : Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2), // More visible shadow
                blurRadius: 15,
                offset: const Offset(0, -5),
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            children: [
              // Handle bar with better visibility
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color:
                        isDarkMode
                            ? Colors.grey.shade600
                            : Colors.grey.shade400, // More visible handle
                    borderRadius: BorderRadius.circular(2.5),
                  ),
                ),
              ),

              // Header with clearer buttons
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(
                          color: _primaryColor,
                          fontWeight: FontWeight.w500,
                          fontSize: 16, // Slightly larger text
                        ),
                      ),
                    ),
                    Text(
                      'Select Time',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 18, // Larger header
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Done',
                        style: GoogleFonts.poppins(
                          color: _primaryColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 16, // Slightly larger text
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Time picker with enhanced visibility
              Expanded(
                child: Container(
                  color:
                      isDarkMode
                          ? const Color(0xFF1A1B36)
                          : Colors.white, // Explicit background
                  child: CupertinoTheme(
                    data: CupertinoThemeData(
                      textTheme: CupertinoTextThemeData(
                        dateTimePickerTextStyle: TextStyle(
                          color: isDarkMode ? Colors.white : Colors.black87,
                          fontSize: 22, // Larger text size
                        ),
                      ),
                      primaryColor:
                          _primaryColor, // Use your app's primary color
                      brightness:
                          isDarkMode ? Brightness.dark : Brightness.light,
                    ),
                    child: CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.time,
                      initialDateTime: adjustedDateTime,
                      onDateTimeChanged: (DateTime newDateTime) {
                        setState(() {
                          _selectedTime = TimeOfDay(
                            hour: newDateTime.hour,
                            minute: newDateTime.minute,
                          );
                        });
                      },
                      use24hFormat: false,
                      minuteInterval: 5,
                      backgroundColor:
                          Colors.transparent, // Allow theme colors to show
                    ),
                  ),
                ),
              ),

              // Add some bottom padding for better spacing
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate() &&
        _selectedTime != null &&
        _selectedDate != null) {
<<<<<<< HEAD
      // Check if user's agent_id is available
      if (UserService().agentId != null) {
        setState(() {
          _isSubmitting = true;
        });

        try {
          // Use selected assignee value or the text in controller
          String assignTo = _selectedAssignee ?? _assignToController.text;
          String customer = _selectedCustomer?.name ?? _customerController.text;
=======
      
      setState(() {
        _isSubmitting = true;
      });

      // 1. Check if business ID is available, if not fetch it
      if (UserService().businessId.isEmpty) {
        print('Business ID not found, fetching businesses...');
        try {
          final businesses = await getAllBusinesses();
          if (businesses.isEmpty) {
            setState(() => _isSubmitting = false);
            _showErrorSnackBar('No business found for your account. Please create one in admin.');
            return;
          }
        } catch (e) {
          setState(() => _isSubmitting = false);
          _showErrorSnackBar('Failed to fetch business information.');
          return;
        }
      }

      // Check if user's agent_id is available
      if (UserService().agentId != null) {
        try {
          // Use selected assignee value or the text in controller
          String assignTo = _selectedAssignee ?? _assignToController.text;
          String customerName = _selectedCustomer?.name ?? _customerController.text;
>>>>>>> phase1task

          // Create job object for API with date and time
          Job job = Job(
            title: _titleController.text,
            description: _descriptionController.text,
            date:
                "${_selectedDate!.toIso8601String().split('T')[0]}T${_selectedTime != null ? '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}:00' : '00:00:00'}",
            assignTo: assignTo,
<<<<<<< HEAD
            customer: customer,
            agentId: UserService().agentId ?? "",
            email: UserService().user!.email,
=======
            customer: customerName,
            agentId: UserService().agentId ?? "",
            email: UserService().user?.email ?? "",
>>>>>>> phase1task
            status: "SCHEDULED",
            createdAt: DateTime.now().toIso8601String(),
            updatedAt: DateTime.now().toIso8601String(),
          );

<<<<<<< HEAD
          var response = await addJob(job);
=======
          // Pass IDs if they was selected from the dropdowns
          var response = await addJob(
            job, 
            customerId: _selectedCustomer?.id, 
            technicianId: _selectedTechnicianObj?.id
          );
>>>>>>> phase1task

          if (response != null) {
            // Call getAllJobs to refresh the jobs list
            String agentId = UserService().agentId ?? "";
            await getAllJobs(agentId);

            // Show success animation and message
            _showSuccessDialog();
          } else {
            // Show error message with animated container
            _showErrorSnackBar('Failed to add job. Please try again.');
          }
        } catch (e) {
          _showErrorSnackBar('Error: ${e.toString()}');
        } finally {
          setState(() {
            _isSubmitting = false;
          });
        }
      } else {
        _showErrorSnackBar('Agent ID not found');
<<<<<<< HEAD
=======
        setState(() {
          _isSubmitting = false;
        });
>>>>>>> phase1task
      }
    } else {
      if (_selectedTime == null) {
        _showErrorSnackBar('Please select a time for the job');
      }
      if (_selectedDate == null) {
        _showErrorSnackBar('Please select a date for the job');
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDarkMode ? const Color(0xFF1A1B36) : Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Success animation (simple container for now, could be replaced with Lottie)
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: _primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: _primaryColor,
                    size: 50,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  "Success!",
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Your job has been scheduled successfully.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: isDarkMode ? Colors.white70 : Colors.black87,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MainScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    "Go to Dashboard",
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.poppins(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(12),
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

  Widget _buildAddCustomerButton() {
    return TextButton.icon(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => AddCustomerPage(
                  onCustomerAdded: (Map<String, String> customer) {},
                ),
          ),
        ).then((_) => setState(() {})); // Refresh dropdown after adding
      },
      icon: Icon(LucideIcons.userPlus, size: 16, color: _primaryColor),
      label: Text(
        'New Customer',
        style: GoogleFonts.poppins(
          color: _primaryColor,
          fontWeight: FontWeight.w500,
        ),
      ),
      style: TextButton.styleFrom(
        backgroundColor: _primaryColor.withOpacity(0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
    );
  }

  Widget _buildCustomerDropdown(bool isDarkMode) {
    // Add a search controller
    final TextEditingController searchController = TextEditingController();

    // Add state variables to track
    List<Customer> _filteredCustomers = _customers;
    bool _isDropdownOpen = false;

    return StatefulBuilder(
      builder: (context, setState) {
        // Filter function
        void filterCustomers(String query) {
          setState(() {
            if (query.isEmpty) {
              _filteredCustomers = _customers;
            } else {
              _filteredCustomers =
                  _customers
                      .where(
                        (customer) =>
                            customer.name.toLowerCase().contains(
                              query.toLowerCase(),
                            ) ||
                            customer.phone.toLowerCase().contains(
                              query.toLowerCase(),
                            ),
                      )
                      .toList();
            }
          });
        }

        return Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: _primaryColor.withOpacity(0.1),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton2<Customer>(
              value: _selectedCustomer,
              isExpanded: true,
              buttonStyleData: ButtonStyleData(
                height: 56,
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey.shade900 : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        _isDropdownOpen
                            ? _primaryColor
                            : isDarkMode
                            ? Colors.grey.shade800
                            : Colors.grey.shade300,
                    width: _isDropdownOpen ? 2 : 1,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              iconStyleData: IconStyleData(
                icon: Icon(LucideIcons.chevronDown, color: _primaryColor),
              ),
              dropdownStyleData: DropdownStyleData(
                maxHeight: 300,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: isDarkMode ? Colors.grey.shade900 : Colors.white,
                ),
                scrollbarTheme: ScrollbarThemeData(
                  radius: const Radius.circular(40),
                  thickness: MaterialStateProperty.all(6),
                  thumbVisibility: MaterialStateProperty.all(true),
                ),
                offset: const Offset(0, -5),
              ),
              menuItemStyleData: MenuItemStyleData(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                height: 56,
              ),
              onMenuStateChange: (isOpen) {
                setState(() {
                  _isDropdownOpen = isOpen;
                  // Clear search when closing
                  if (!isOpen) {
                    searchController.clear();
                    _filteredCustomers = _customers;
                  }
                });
              },
              hint: Row(
                children: [
                  Icon(LucideIcons.users, color: _primaryColor, size: 20),
                  const SizedBox(width: 12),
                  Text(
                    'Select Customer',
                    style: GoogleFonts.poppins(
                      color:
                          isDarkMode
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              style: GoogleFonts.poppins(
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
              onChanged: (Customer? newValue) {
                this.setState(() {
                  _selectedCustomer = newValue;
                  if (newValue != null) {
                    _customerController.text = newValue.name;
                  }
                });
              },
              dropdownSearchData: DropdownSearchData(
                searchController: searchController,
                searchInnerWidgetHeight: 60,
                searchInnerWidget: Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: TextFormField(
                    controller: searchController,
                    onChanged: filterCustomers,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      hintText: 'Search for customer...',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        color:
                            isDarkMode
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color:
                              isDarkMode
                                  ? Colors.grey.shade700
                                  : Colors.grey.shade300,
                        ),
                      ),
                      suffixIcon: Icon(
                        LucideIcons.search,
                        color: _primaryColor,
                        size: 18,
                      ),
                      filled: true,
                      fillColor:
                          isDarkMode
                              ? Colors.grey.shade800
                              : Colors.grey.shade100,
                    ),
                  ),
                ),
                searchMatchFn: (item, searchValue) {
                  if (searchValue.isEmpty) return true;

                  final Customer customer = item.value as Customer;
                  return customer.name.toLowerCase().contains(
                        searchValue.toLowerCase(),
                      ) ||
                      customer.phone.toLowerCase().contains(
                        searchValue.toLowerCase(),
                      );
                },
              ),
              items:
                  _filteredCustomers.isEmpty
                      ? [
                        // If no customers match search, show one item
                        DropdownMenuItem<Customer>(
                          enabled: false,
                          value: null,
                          child: Text(
                            'No customers found',
                            style: GoogleFonts.poppins(
                              color:
                                  isDarkMode
                                      ? Colors.grey.shade500
                                      : Colors.grey.shade500,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ]
                      : [
                        // Customer items
                        ..._filteredCustomers.map((customer) {
                          return DropdownMenuItem<Customer>(
                            value: customer,
                            child: Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: _getAvatarColor(
                                      customer.name,
                                    ).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: Text(
                                      _getInitials(customer.name),
                                      style: GoogleFonts.poppins(
                                        color: _getAvatarColor(customer.name),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        customer.name,
                                        style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w500,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (customer.phone.isNotEmpty)
                                        Text(
                                          customer.phone,
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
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
                              ],
                            ),
                          );
                        }).toList(),
                      ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCustomerCard(bool isDarkMode) {
    if (_selectedCustomer == null) {
      return Container(
        margin: const EdgeInsets.only(bottom: 24),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1A1B36) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Customer',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
                // Use a more compact button style
                TextButton.icon(
                  onPressed: _navigateToAddCustomer,
                  icon: Icon(
                    LucideIcons.userPlus,
                    size: 14, // Smaller icon
                    color: _primaryColor,
                  ),
                  label: Text(
                    'New Customer',
                    style: GoogleFonts.poppins(
                      color: _primaryColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 12, // Smaller text
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: _primaryColor.withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        8,
                      ), // Smaller border radius
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ), // Tighter padding
                    minimumSize: Size.zero, // Remove minimum size constraints
                    tapTargetSize:
                        MaterialTapTargetSize
                            .shrinkWrap, // More compact tap target
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _isLoadingCustomers
                ? const Center(
                  child: SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
                : _buildCustomerDropdown(isDarkMode),
          ],
        ),
      );
    }

    // If a customer is selected, show an expanded card with details
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1A1B36) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(LucideIcons.users, color: _primaryColor, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Customer',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(LucideIcons.edit, color: _primaryColor, size: 20),
                onPressed: () {
                  // Clear selection to allow picking a different customer
                  setState(() {
                    _selectedCustomer = null;
                    _customerController.text = "";
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Customer profile section
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: _getAvatarColor(
                    _selectedCustomer!.name,
                  ).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    _getInitials(_selectedCustomer!.name),
                    style: GoogleFonts.poppins(
                      color: _getAvatarColor(_selectedCustomer!.name),
                      fontWeight: FontWeight.bold,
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
                      _selectedCustomer!.name,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Customer',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color:
                            isDarkMode
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),

          // Contact details
          if (_selectedCustomer!.phone.isNotEmpty)
            _buildDetailRow(
              LucideIcons.phone,
              _selectedCustomer!.phone,
              isDarkMode,
            ),

          if (_selectedCustomer!.email.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildDetailRow(
              LucideIcons.mail,
              _selectedCustomer!.email,
              isDarkMode,
            ),
          ],

          if (_selectedCustomer!.address.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildDetailRow(
              LucideIcons.mapPin,
              _selectedCustomer!.address,
              isDarkMode,
            ),
          ],

          if (_selectedCustomer!.notes != null &&
              _selectedCustomer!.notes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildDetailRow(
              LucideIcons.fileText,
              _selectedCustomer!.notes!,
              isDarkMode,
            ),
          ],
        ],
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';

    final names = name.split(' ').where((part) => part.isNotEmpty).toList();

    if (names.isEmpty) return '?';
    if (names.length == 1) return names[0][0].toUpperCase();
    return '${names[0][0]}${names[1][0]}'.toUpperCase();
  }

  Color _getAvatarColor(String name) {
    // Generate consistent colors based on name
    final colors = [
      _primaryColor,
      _accentColor,
      _tertiaryColor,
      const Color(0xFFFF6B6B),
      const Color(0xFF4CD97B),
      const Color(0xFFFFA62B),
    ];

    int hashCode = name.hashCode;
    return colors[hashCode.abs() % colors.length];
  }

  Widget _buildAssignToDropdown(bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Assign To',
              style: GoogleFonts.poppins(
                color: isDarkMode ? Colors.white70 : Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
            TextButton.icon(
              onPressed: _navigateToAddTechnician,
              icon: Icon(LucideIcons.userPlus, size: 16, color: _accentColor),
              label: Text(
                'Add Technician',
                style: GoogleFonts.poppins(
                  color: _accentColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              style: TextButton.styleFrom(
                backgroundColor: _accentColor.withOpacity(0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _isLoadingTechnicians
            ? const Center(
              child: SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
            : Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: _accentColor.withOpacity(0.1),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: DropdownButtonFormField<String>(
                value: _selectedAssignee,
                icon: Icon(LucideIcons.chevronDown, color: _accentColor),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: isDarkMode ? Colors.grey.shade900 : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color:
                          isDarkMode
                              ? Colors.grey.shade800
                              : Colors.grey.shade300,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color:
                          isDarkMode
                              ? Colors.grey.shade800
                              : Colors.grey.shade300,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: _accentColor, width: 2),
                  ),
                  prefixIcon: Icon(
                    LucideIcons.userCog,
                    color: _accentColor,
                    size: 20,
                  ),
                  labelText: 'Select Assignee',
                  labelStyle: GoogleFonts.poppins(
                    color:
                        isDarkMode
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                dropdownColor: isDarkMode ? Colors.grey.shade900 : Colors.white,
                borderRadius: BorderRadius.circular(12),
                style: GoogleFonts.poppins(
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedAssignee = newValue;

                    // Find and store the selected technician object
                    if (newValue != null && newValue != 'Myself') {
                      _selectedTechnicianObj = _technicians.firstWhere(
                        (tech) => "${tech.name}_${tech.id}" == newValue,
                        orElse: () => _technicians.first,
                      );
                    } else {
                      _selectedTechnicianObj = null;
                    }
                  });
                },
                items: [
                  // Myself option
                  DropdownMenuItem(
                    value: 'Myself',
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _accentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            LucideIcons.user,
                            size: 16,
                            color: _accentColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Myself',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_technicians.isNotEmpty)
                    const DropdownMenuItem(enabled: false, child: Divider()),
                  // Dynamic technician items with unique IDs
                  ..._technicians
                      .map(
                        (tech) => DropdownMenuItem(
                          // Use a unique identifier as the value
                          value: "${tech.name}_${tech.id}",
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: _tertiaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  LucideIcons.hardHat,
                                  size: 16,
                                  color: _tertiaryColor,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(tech.name, style: GoogleFonts.poppins()),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ],
              ),
            ),
      ],
    );
  }

  Widget _buildTechnicianCard(bool isDarkMode) {
    if (_selectedTechnicianObj == null || _selectedAssignee == 'Myself') {
      return _buildAssignToDropdown(isDarkMode);
    }

    // If a technician is selected, show more details
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1A1B36) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(LucideIcons.users, color: _accentColor, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Assignment',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(LucideIcons.edit, color: _accentColor, size: 20),
                onPressed: () {
                  // Clear selection to allow picking a different technician
                  setState(() {
                    _selectedTechnicianObj = null;
                    _selectedAssignee = null;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Technician profile section
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: _getAvatarColor(
                    _selectedTechnicianObj!.name,
                  ).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    _getInitials(_selectedTechnicianObj!.name),
                    style: GoogleFonts.poppins(
                      color: _getAvatarColor(_selectedTechnicianObj!.name),
                      fontWeight: FontWeight.bold,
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
                      _selectedTechnicianObj!.name,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          LucideIcons.book,
                          size: 14,
                          color:
                              isDarkMode
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _selectedTechnicianObj!.specialization ??
                              'Technician',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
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
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),

          // Contact details
          if (_selectedTechnicianObj!.contact != null &&
              _selectedTechnicianObj!.contact!.isNotEmpty)
            _buildDetailRow(
              LucideIcons.phone,
              _selectedTechnicianObj!.contact!,
              isDarkMode,
            ),

          if (_selectedTechnicianObj!.email != null &&
              _selectedTechnicianObj!.email!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildDetailRow(
              LucideIcons.mail,
              _selectedTechnicianObj!.email!,
              isDarkMode,
            ),
          ],

          if (_selectedTechnicianObj!.experience != null) ...[
            const SizedBox(height: 12),
            _buildDetailRow(
              LucideIcons.briefcase,
              '${_selectedTechnicianObj!.experience} years experience',
              isDarkMode,
            ),
          ],

          if (_selectedTechnicianObj!.hourlyRate != null) ...[
            const SizedBox(height: 12),
            _buildDetailRow(
              LucideIcons.dollarSign,
              'Rate: \$${_selectedTechnicianObj!.hourlyRate!.toStringAsFixed(2)}/hr',
              isDarkMode,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String detail, bool isDarkMode) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _accentColor, size: 16),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            detail,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: isDarkMode ? Colors.white70 : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    Color? iconColor,
    bool isDarkMode = false,
    int maxLines = 1,
    bool focused = false,
    void Function(bool)? onFocusChange,
  }) {
    return Focus(
      onFocusChange: onFocusChange,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: (focused ? (iconColor ?? _primaryColor) : Colors.black)
                  .withOpacity(focused ? 0.15 : 0.05),
              blurRadius: focused ? 10 : 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextFormField(
          controller: controller,
          maxLines: maxLines,
          style: GoogleFonts.poppins(
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: isDarkMode ? Colors.grey.shade900 : Colors.white,
            labelText: label,
            labelStyle: GoogleFonts.poppins(
              color:
                  focused
                      ? (iconColor ?? _primaryColor)
                      : (isDarkMode
                          ? Colors.grey.shade400
                          : Colors.grey.shade600),
            ),
            contentPadding: const EdgeInsets.all(16),
            prefixIcon: Icon(
              icon,
              color:
                  focused
                      ? (iconColor ?? _primaryColor)
                      : (isDarkMode
                          ? Colors.grey.shade400
                          : Colors.grey.shade600),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade300,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade300,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: iconColor ?? _primaryColor,
                width: 2,
              ),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter $label';
            }
            return null;
          },
        ),
      ),
    );
  }

  Widget _buildDateTimeField(bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date & Time',
          style: GoogleFonts.poppins(
            color: isDarkMode ? Colors.white70 : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: _tertiaryColor.withOpacity(0.1),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextFormField(
                  readOnly: true,
                  onTap: () => _selectDate(context),
                  style: GoogleFonts.poppins(
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: isDarkMode ? Colors.grey.shade900 : Colors.white,
                    hintText: 'Select Date',
                    hintStyle: GoogleFonts.poppins(
                      color:
                          isDarkMode
                              ? Colors.grey.shade500
                              : Colors.grey.shade500,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color:
                            isDarkMode
                                ? Colors.grey.shade800
                                : Colors.grey.shade300,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color:
                            isDarkMode
                                ? Colors.grey.shade800
                                : Colors.grey.shade300,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: _tertiaryColor, width: 2),
                    ),
                    prefixIcon: Icon(
                      LucideIcons.calendar,
                      color: _tertiaryColor,
                      size: 20,
                    ),
                    suffixIcon:
                        _selectedDate != null
                            ? Icon(
                              LucideIcons.check,
                              color: Colors.green,
                              size: 18,
                            )
                            : null,
                  ),
                  controller: TextEditingController(
                    text:
                        _selectedDate != null
                            ? DateFormat(
                              'EEE, MMM d, yyyy',
                            ).format(_selectedDate!)
                            : '',
                  ),
                  validator: (value) {
                    if (_selectedDate == null) {
                      return 'Please select a date';
                    }
                    return null;
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: _tertiaryColor.withOpacity(0.1),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextFormField(
                  readOnly: true,
                  onTap: () => _selectTime(context),
                  style: GoogleFonts.poppins(
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: isDarkMode ? Colors.grey.shade900 : Colors.white,
                    hintText: 'Select Time',
                    hintStyle: GoogleFonts.poppins(
                      color:
                          isDarkMode
                              ? Colors.grey.shade500
                              : Colors.grey.shade500,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color:
                            isDarkMode
                                ? Colors.grey.shade800
                                : Colors.grey.shade300,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color:
                            isDarkMode
                                ? Colors.grey.shade800
                                : Colors.grey.shade300,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: _tertiaryColor, width: 2),
                    ),
                    prefixIcon: Icon(
                      LucideIcons.clock,
                      color: _tertiaryColor,
                      size: 20,
                    ),
                    suffixIcon:
                        _selectedTime != null
                            ? Icon(
                              LucideIcons.check,
                              color: Colors.green,
                              size: 18,
                            )
                            : null,
                  ),
                  controller: TextEditingController(
                    text:
                        _selectedTime != null
                            ? _selectedTime!.format(context)
                            : '',
                  ),
                  validator: (value) {
                    if (_selectedTime == null) {
                      return 'Please select a time';
                    }
                    return null;
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
