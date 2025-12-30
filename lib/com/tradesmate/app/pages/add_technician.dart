import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';

<<<<<<< HEAD
=======
import '../api-integration/get-business-details.dart';
>>>>>>> phase1task
import '../api-integration/get-technician-details.dart';
import '../components/HomePage.dart';
import '../models/technician.dart';
import '../service/user_service.dart';

class AddTechnicianPage extends StatefulWidget {
  const AddTechnicianPage({super.key});

  @override
  _AddTechnicianPageState createState() => _AddTechnicianPageState();
}

class _AddTechnicianPageState extends State<AddTechnicianPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _specializationController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _experienceController = TextEditingController();
  final _hourlyRateController = TextEditingController();

  bool _isSubmitting = false;

  // Animation controllers
  bool _nameFocused = false;
  bool _contactFocused = false;
  bool _specializationFocused = false;
  bool _emailFocused = false;
  bool _addressFocused = false;
  bool _experienceFocused = false;
  bool _hourlyRateFocused = false;

  // Premium modern color palette to match other pages
  final Color _primaryColor = const Color(0xFF6C5CE7);
  final Color _accentColor = const Color(0xFFFF9FF3);
  final Color _tertiaryColor = const Color(0xFF00CEC9);

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _specializationController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _experienceController.dispose();
    _hourlyRateController.dispose();
    super.dispose();
  }

  Future<void> _saveTechnician() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
<<<<<<< HEAD
      if (UserService().agentId != null) {
        Technician newTechnician = Technician(
          name: _nameController.text,
          contact: _contactController.text,
          specialization: _specializationController.text,
          email: _emailController.text,
          address: _addressController.text,
          experience: int.parse(_experienceController.text),
          hourlyRate: double.parse(_hourlyRateController.text),
          agent_id: UserService().agentId ?? "",
        );

        final success = await TechnicianService.addTechnician(newTechnician);

        setState(() {
          _isSubmitting = false;
        });

        if (success) {
          // Refresh the list of technicians
          String agentId = UserService().agentId ?? "";
          await TechnicianService.getAllTechnicians(agentId);

          // Show success dialog
          _showSuccessDialog();

          // Navigate back to main screen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainScreen()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to add technician. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Agent_id not found'),
=======
      // 1. Check if business ID is available, if not fetch it
      if (UserService().businessId.isEmpty) {
        print('Business ID not found, fetching businesses...');
        try {
          final businesses = await getAllBusinesses();
          if (businesses.isEmpty) {
            setState(() => _isSubmitting = false);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No business found for your account. Please create one in admin.'),
                backgroundColor: Colors.red,
              ),
            );
            return;
          }
        } catch (e) {
          setState(() => _isSubmitting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to fetch business information.'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      }

      // 2. Check if agent_id is available (can be empty string if not yet fetched)
      // For now, if it's an empty string, we might want to default to something or show warning
      // but the API works with businessId now.
      
      Technician newTechnician = Technician(
        name: _nameController.text,
        contact: _contactController.text,
        specialization: _specializationController.text,
        email: _emailController.text,
        address: _addressController.text,
        experience: int.parse(_experienceController.text),
        hourlyRate: double.parse(_hourlyRateController.text),
        agent_id: UserService().agentId ?? "",
      );

      final success = await TechnicianService.addTechnician(newTechnician);

      setState(() {
        _isSubmitting = false;
      });

      if (success) {
        // Refresh the list of technicians
        String agentId = UserService().agentId ?? "";
        await TechnicianService.getAllTechnicians(agentId);

        // Show success dialog
        _showSuccessDialog();

        // Navigate back to main screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to add technician. Please try again.'),
>>>>>>> phase1task
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Success dialog method
  void _showSuccessDialog() {
    showDialog(
      context: context,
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
                // Success animation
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
                  "Technician added successfully.",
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
                    "OK",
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
                              'Add New Technician',
                              style: GoogleFonts.poppins(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color:
                                    isDarkMode ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Fill in the details below to add a new technician',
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

                      // Basic information section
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
                                    LucideIcons.userCircle,
                                    color: _primaryColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Basic Information',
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
                              controller: _nameController,
                              label: 'Full Name',
                              icon: LucideIcons.user,
                              isDarkMode: isDarkMode,
                              focused: _nameFocused,
                              onFocusChange: (hasFocus) {
                                setState(() {
                                  _nameFocused = hasFocus;
                                });
                              },
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildAnimatedTextField(
                                    controller: _contactController,
                                    label: 'Contact Number',
                                    icon: LucideIcons.phone,
                                    isDarkMode: isDarkMode,
                                    keyboardType: TextInputType.phone,
                                    focused: _contactFocused,
                                    onFocusChange: (hasFocus) {
                                      setState(() {
                                        _contactFocused = hasFocus;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildAnimatedTextField(
                              controller: _emailController,
                              label: 'Email Address',
                              icon: LucideIcons.mail,
                              isDarkMode: isDarkMode,
                              keyboardType: TextInputType.emailAddress,
                              focused: _emailFocused,
                              onFocusChange: (hasFocus) {
                                setState(() {
                                  _emailFocused = hasFocus;
                                });
                              },
                            ),
                          ],
                        ),
                      ),

                      // Professional Details section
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
                                    LucideIcons.briefcase,
                                    color: _tertiaryColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Professional Details',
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
                              controller: _specializationController,
                              label: 'Specialization',
                              icon: LucideIcons.hammer,
                              isDarkMode: isDarkMode,
                              focused: _specializationFocused,
                              onFocusChange: (hasFocus) {
                                setState(() {
                                  _specializationFocused = hasFocus;
                                });
                              },
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildAnimatedTextField(
                                    controller: _experienceController,
                                    label: 'Experience (Years)',
                                    icon: LucideIcons.clock,
                                    isDarkMode: isDarkMode,
                                    keyboardType: TextInputType.number,
                                    focused: _experienceFocused,
                                    onFocusChange: (hasFocus) {
                                      setState(() {
                                        _experienceFocused = hasFocus;
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildAnimatedTextField(
                                    controller: _hourlyRateController,
                                    label: 'Hourly Rate (\$)',
                                    icon: LucideIcons.dollarSign,
                                    isDarkMode: isDarkMode,
                                    keyboardType: TextInputType.number,
                                    focused: _hourlyRateFocused,
                                    onFocusChange: (hasFocus) {
                                      setState(() {
                                        _hourlyRateFocused = hasFocus;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Address Section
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
                                    LucideIcons.mapPin,
                                    color: _accentColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Address',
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
                              controller: _addressController,
                              label: 'Address',
                              icon: LucideIcons.mapPin,
                              isDarkMode: isDarkMode,
                              maxLines: 3,
                              focused: _addressFocused,
                              onFocusChange: (hasFocus) {
                                setState(() {
                                  _addressFocused = hasFocus;
                                });
                              },
                            ),
                          ],
                        ),
                      ),

                      // Submit Button
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 16),
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _saveTechnician,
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
                                    'Save Technician',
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

  Widget _buildAnimatedTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    Color? iconColor,
    bool isDarkMode = false,
    int maxLines = 1,
    bool focused = false,
    TextInputType keyboardType = TextInputType.text,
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
          keyboardType: keyboardType,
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
            if (label == 'Email Address' &&
                !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
              return 'Please enter a valid email address';
            }
            if (label == 'Experience (Years)' && int.tryParse(value) == null) {
              return 'Please enter a valid number';
            }
            if (label == 'Hourly Rate (\$)' && double.tryParse(value) == null) {
              return 'Please enter a valid rate';
            }
            return null;
          },
        ),
      ),
    );
  }
}
