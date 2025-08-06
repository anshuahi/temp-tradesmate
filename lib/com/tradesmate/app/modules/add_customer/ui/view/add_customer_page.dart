import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../service/user_service.dart';
import '../../domain/entities/customer.dart' show Customer;
import '../bloc/add_customer_bloc.dart';
import '../bloc/events/add_customer_event.dart';
import '../bloc/states/add_customer_state.dart';

class AddCustomerPage extends StatefulWidget {
  const AddCustomerPage({super.key});

  @override
  State<AddCustomerPage> createState() => _AddCustomerPageState();
}

class _AddCustomerPageState extends State<AddCustomerPage>
    with SingleTickerProviderStateMixin {
  late AddCustomerBloc addCustomerBloc;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String? _agentId;

  final Color _primaryColor = Color(0xFF6C63FF);
  final Color _accentColor = Color(0xFF3A0CA3);

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    super.initState();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      if (UserService().user?.agent_id != null) {
        _agentId = UserService().user?.agent_id;
        final customer = Customer(
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          email: _emailController.text.trim(),
          address: _addressController.text.trim(),
          notes: _notesController.text.trim(),
          agentId: _agentId!,
        );
        context.read<AddCustomerBloc>().add(
          SubmitCustomerFormEvent(customer: customer),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
      body: BlocBuilder<AddCustomerBloc, AddCustomerState>(
        builder: (context, state) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: SafeArea(
              child: SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 15),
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
                              color:
                                  isDarkMode ? Colors.white12 : Colors.black12,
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
                              color:
                                  isDarkMode ? Colors.white12 : Colors.black12,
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
                                onPressed:
                                    (state.status == AddCustomerStatus.submit)
                                        ? null
                                        : _submit,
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
                                    state.status == AddCustomerStatus.submit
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
          );
        },
      ),
    );
  }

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

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
