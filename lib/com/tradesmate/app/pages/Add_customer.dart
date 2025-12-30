import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api-integration/get-customer-details.dart';
<<<<<<< HEAD
=======
import '../api-integration/get-business-details.dart';
>>>>>>> phase1task
import '../components/HomePage.dart';
import '../models/customer.dart';
import '../service/user_service.dart';

class AddCustomerPage extends StatefulWidget {
  final void Function(Map<String, String>)? onCustomerAdded;

  const AddCustomerPage({super.key, this.onCustomerAdded});

  @override
  _AddCustomerPageState createState() => _AddCustomerPageState();
}

class _AddCustomerPageState extends State<AddCustomerPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isSubmitting = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Define colors as constants
  final Color _primaryColor = Color(0xFF6C63FF);
  final Color _secondaryColor = Color(0xFF8A80FF);
  final Color _accentColor = Color(0xFF3A0CA3);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
      });

<<<<<<< HEAD
=======
      // Check if business ID is available, if not fetch it
      if (UserService().businessId.isEmpty) {
        print('Business ID not found, fetching businesses...');
        
        try {
          final businesses = await getAllBusinesses();
          
          if (businesses.isEmpty) {
            setState(() {
              _isSubmitting = false;
            });
            
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.white),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'No business found for your account. Please contact support.',
                      ),
                    ),
                  ],
                ),
                backgroundColor: Colors.orange.shade800,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: EdgeInsets.all(10),
                duration: Duration(seconds: 4),
              ),
            );
            return;
          }
          
          print('✅ Business fetched: ${businesses.first.name}');
        } catch (e) {
          setState(() {
            _isSubmitting = false;
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.white),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text('Failed to fetch business information. Please try again.'),
                  ),
                ],
              ),
              backgroundColor: Colors.redAccent.shade200,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              margin: EdgeInsets.all(10),
            ),
          );
          return;
        }
      }

>>>>>>> phase1task
      if (UserService().agentId != null) {
        // Create customer data for callback
        Map<String, String> customerData = {
          'name': _nameController.text,
          'email': _emailController.text,
          'phone': _phoneController.text,
          'address': _addressController.text,
          'notes': _notesController.text,
        };

        // callback function if provided
        widget.onCustomerAdded?.call(customerData);

        // customer object for API
        Customer customer = Customer(
          name: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          address: _addressController.text,
          notes: _notesController.text,
          agentId: UserService().agentId ?? "",
        );

        // API to add customer
        var response = await addCustomer(customer);

        setState(() {
          _isSubmitting = false;
        });

        if (response != null) {
          String agentId = UserService().agentId ?? "";
          await getAllCustomers(agentId);

          // Haptic feedback
          HapticFeedback.mediumImpact();

          // success popup
          _showSuccessDialog();

          // navigate to HomePage after successful submission
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              pageBuilder:
                  (context, animation, secondaryAnimation) =>
                      const MainScreen(),
              transitionsBuilder: (
                context,
                animation,
                secondaryAnimation,
                child,
              ) {
                const begin = Offset(1.0, 0.0);
                const end = Offset.zero;
                const curve = Curves.easeInOutCubic;
                var tween = Tween(
                  begin: begin,
                  end: end,
                ).chain(CurveTween(curve: curve));
                var offsetAnimation = animation.drive(tween);
                return SlideTransition(position: offsetAnimation, child: child);
              },
              transitionDuration: const Duration(milliseconds: 500),
            ),
          );
        } else {
          // error message if API fails
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.white),
                  SizedBox(width: 10),
                  Text('Failed to add customer. Please try again.'),
                ],
              ),
              backgroundColor: Colors.redAccent.shade200,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              margin: EdgeInsets.all(10),
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        setState(() {
          _isSubmitting = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.white),
                SizedBox(width: 10),
                Text('Agent ID not found'),
              ],
            ),
            backgroundColor: Colors.orange.shade800,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            margin: EdgeInsets.all(10),
          ),
        );
      }
    }
  }

  // success dialog
  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor:
              Theme.of(context).brightness == Brightness.dark
                  ? Color(0xFF1D1D3B)
                  : Colors.white,
          title: Row(
            children: [
              Icon(Icons.check_circle_outline, color: _primaryColor, size: 28),
              SizedBox(width: 10),
              Text(
                "Success!",
                style: TextStyle(
                  color: _primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Customer added successfully.",
                style: TextStyle(
                  fontSize: 16,
                  color:
                      Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : Colors.black87,
                ),
              ),
              SizedBox(height: 10),
              Text(
                "You can now manage this customer from your dashboard.",
                style: TextStyle(
                  fontSize: 14,
                  color:
                      Theme.of(context).brightness == Brightness.dark
                          ? Colors.white70
                          : Colors.black54,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                backgroundColor: _primaryColor.withOpacity(0.15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                "OK",
                style: TextStyle(
                  color: _primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
          actionsPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: isDarkMode ? Color(0xFF121232) : Color(0xFFF9F8FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: _accentColor,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Add Customer',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black87,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors:
                isDarkMode
                    ? [Color(0xFF121232), Color(0xFF1E1E42)]
                    : [Color(0xFFF9F8FF), Color(0xFFF0EEFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SafeArea(
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
              child: Column(
<<<<<<< HEAD
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 15),
=======
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- NEW: Business ID Debug Info ---
                  if (UserService().businessId.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.business_center, color: Colors.blue.shade700, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Connected Business ID:',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue.shade900,
                                  ),
                                ),
                                Text(
                                  UserService().businessId,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontFamily: 'monospace',
                                    color: Colors.blue.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  // ------------------------------------

                  _buildSectionTitle('Customer Information'),
>>>>>>> phase1task
                  Text(
                    'New Customer',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.black87,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Enter the details to add a new customer to your portfolio',
                    style: TextStyle(
                      fontSize: 16,
                      color: isDarkMode ? Colors.white70 : Colors.black54,
                    ),
                  ),
                  SizedBox(height: 30),
                  Container(
                    decoration: BoxDecoration(
                      color: isDarkMode ? Color(0xFF1D1D3B) : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color:
                              isDarkMode
                                  ? _primaryColor.withOpacity(0.15)
                                  : _primaryColor.withOpacity(0.12),
                          blurRadius: 20,
                          spreadRadius: 2,
                          offset: Offset(0, 5),
                        ),
                      ],
                      border: Border.all(
                        color:
                            isDarkMode
                                ? _primaryColor.withOpacity(0.1)
                                : _primaryColor.withOpacity(0.05),
                        width: 1.5,
                      ),
                    ),
                    padding: EdgeInsets.all(25),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Basic Information',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _accentColor,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Divider(
                            height: 30,
                            color: isDarkMode ? Colors.white12 : Colors.black12,
                          ),
                          SizedBox(height: 5),
                          _buildAnimatedTextField(
                            controller: _nameController,
                            label: 'Customer Name',
                            icon: Icons.person_outline_rounded,
                            isDarkMode: isDarkMode,
                          ),
                          SizedBox(height: 20),
                          _buildAnimatedTextField(
                            controller: _emailController,
                            label: 'Email Address',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            isDarkMode: isDarkMode,
                          ),
                          SizedBox(height: 20),
                          _buildAnimatedTextField(
                            controller: _phoneController,
                            label: 'Phone Number',
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            isDarkMode: isDarkMode,
                          ),
                          SizedBox(height: 30),
                          Text(
                            'Additional Details',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _accentColor,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Divider(
                            height: 30,
                            color: isDarkMode ? Colors.white12 : Colors.black12,
                          ),
                          SizedBox(height: 5),
                          _buildAnimatedMultilineField(
                            controller: _addressController,
                            label: 'Address',
                            icon: Icons.location_on_outlined,
                            isDarkMode: isDarkMode,
                          ),
                          SizedBox(height: 20),
                          _buildAnimatedMultilineField(
                            controller: _notesController,
                            label: 'Notes',
                            icon: Icons.note_alt_outlined,
                            isDarkMode: isDarkMode,
                            required: false,
                          ),
                          SizedBox(height: 30),
                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: _isSubmitting ? null : _submitForm,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _primaryColor,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: _primaryColor
                                    .withOpacity(0.5),
                                elevation: 5,
                                shadowColor: _primaryColor.withOpacity(0.4),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child:
                                  _isSubmitting
                                      ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 3,
                                            ),
                                          ),
                                          SizedBox(width: 12),
                                          Text(
                                            'Processing...',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      )
                                      : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.add_circle_outline,
                                            size: 22,
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            'Add Customer',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ],
                                      ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

<<<<<<< HEAD
=======
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: _primaryColor.withOpacity(0.8),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

>>>>>>> phase1task
  Widget _buildAnimatedTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    required bool isDarkMode,
    bool required = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(
        color: isDarkMode ? Colors.white : Colors.black87,
        fontSize: 16,
      ),
      cursorColor: _primaryColor,
      cursorWidth: 1.5,
      cursorRadius: Radius.circular(4),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: isDarkMode ? Colors.white60 : Colors.black54,
          fontSize: 16,
        ),
        prefixIcon: Icon(icon, color: _primaryColor, size: 22),
        prefixIconConstraints: BoxConstraints(minWidth: 50),
        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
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
          borderSide: BorderSide(color: _primaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        filled: true,
        fillColor: isDarkMode ? Color(0xFF252548) : Color(0xFFF2F0FF),
        errorStyle: TextStyle(fontSize: 14),
      ),
      validator: (value) {
        if (required && (value == null || value.isEmpty)) {
          return 'Please enter $label';
        }
        if (label == 'Email Address' && value!.isNotEmpty) {
          bool isValid = RegExp(
            r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
          ).hasMatch(value);
          if (!isValid) {
            return 'Please enter a valid email address';
          }
        }
        if (label == 'Phone Number' && value!.isNotEmpty) {
          bool isValid = RegExp(
            r'^\+?[0-9]{10,14}$',
          ).hasMatch(value.replaceAll(RegExp(r'\s+'), ''));
          if (!isValid) {
            return 'Please enter a valid phone number';
          }
        }
        return null;
      },
    );
  }

  Widget _buildAnimatedMultilineField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDarkMode,
    bool required = true,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: 3,
      style: TextStyle(
        color: isDarkMode ? Colors.white : Colors.black87,
        fontSize: 16,
      ),
      cursorColor: _primaryColor,
      cursorWidth: 1.5,
      cursorRadius: Radius.circular(4),
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: true,
        labelStyle: TextStyle(
          color: isDarkMode ? Colors.white60 : Colors.black54,
          fontSize: 16,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(top: 15, left: 15, right: 15),
          child: Icon(icon, color: _primaryColor, size: 22),
        ),
        prefixIconConstraints: BoxConstraints(minWidth: 50, minHeight: 50),
        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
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
          borderSide: BorderSide(color: _primaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        filled: true,
        fillColor: isDarkMode ? Color(0xFF252548) : Color(0xFFF2F0FF),
        errorStyle: TextStyle(fontSize: 14),
      ),
      validator: (value) {
        if (required && (value == null || value.isEmpty)) {
          return 'Please enter $label';
        }
        return null;
      },
    );
  }
}
