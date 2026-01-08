import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/business_provider.dart';

class EditBusinessScreen extends StatefulWidget {
  const EditBusinessScreen({Key? key}) : super(key: key);

  @override
  State<EditBusinessScreen> createState() => _EditBusinessScreenState();
}

class _EditBusinessScreenState extends State<EditBusinessScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _displayNameController;
  late TextEditingController _legalNameController;
  late TextEditingController _descriptionController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressLine1Controller;
  late TextEditingController _addressLine2Controller;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _zipController;

  String? _selectedTradeType;
  bool _isLoading = false;

  final Map<String, dynamic> _changedFields = {};

  @override
  void initState() {
    super.initState();
    final business = Provider.of<BusinessProvider>(context, listen: false).activeBusiness;

    _displayNameController = TextEditingController(text: business?.name ?? '');
    _legalNameController = TextEditingController(text: business?.legalName ?? '');
    _descriptionController = TextEditingController(text: business?.description ?? '');
    _emailController = TextEditingController(text: business?.businessEmail ?? '');
    _phoneController = TextEditingController(text: business?.businessPhone ?? '');
    _addressLine1Controller = TextEditingController(text: business?.addressLine1 ?? '');
    _addressLine2Controller = TextEditingController(text: business?.addressLine2 ?? '');
    _cityController = TextEditingController(text: business?.city ?? '');
    _stateController = TextEditingController(text: business?.stateCode ?? '');
    _zipController = TextEditingController(text: business?.zipCode ?? '');
    _selectedTradeType = business?.tradeType;

    _displayNameController.addListener(_trackChanges);
    _legalNameController.addListener(_trackChanges);
    _descriptionController.addListener(_trackChanges);
    _emailController.addListener(_trackChanges);
    _phoneController.addListener(_trackChanges);
    _addressLine1Controller.addListener(_trackChanges);
    _addressLine2Controller.addListener(_trackChanges);
    _cityController.addListener(_trackChanges);
    _stateController.addListener(_trackChanges);
    _zipController.addListener(_trackChanges);
  }

  void _trackChanges() {
    final business = Provider.of<BusinessProvider>(context, listen: false).activeBusiness;
    if (business == null) return;

    _changedFields.clear();

    if (_displayNameController.text != (business.name ?? '')) {
      _changedFields['name'] = _displayNameController.text;
    }
    if (_legalNameController.text != (business.legalName ?? '')) {
      _changedFields['legal_name'] = _legalNameController.text;
    }
    if (_descriptionController.text != (business.description ?? '')) {
      _changedFields['description'] = _descriptionController.text;
    }
    if (_emailController.text != (business.businessEmail ?? '')) {
      _changedFields['business_email'] = _emailController.text;
    }
    if (_phoneController.text != (business.businessPhone ?? '')) {
      _changedFields['business_phone'] = _phoneController.text;
    }
    if (_addressLine1Controller.text != (business.addressLine1 ?? '')) {
      _changedFields['address_line1'] = _addressLine1Controller.text;
    }
    if (_addressLine2Controller.text != (business.addressLine2 ?? '')) {
      _changedFields['address_line2'] = _addressLine2Controller.text;
    }
    if (_cityController.text != (business.city ?? '')) {
      _changedFields['city'] = _cityController.text;
    }
    if (_stateController.text != (business.stateCode ?? '')) {
      _changedFields['state_code'] = _stateController.text;
    }
    if (_zipController.text != (business.zipCode ?? '')) {
      _changedFields['zip_code'] = _zipController.text;
    }
    if (_selectedTradeType != business.tradeType) {
      _changedFields['trade_type'] = _selectedTradeType;
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _legalNameController.dispose();
    _descriptionController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    super.dispose();
  }

  Future<void> _saveBusiness() async {
    if (!_formKey.currentState!.validate()) return;
    _trackChanges();

    if (_changedFields.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No changes to save'),
          backgroundColor: Color(0xFF6B7280),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await Provider.of<BusinessProvider>(context, listen: false).updateBusiness(_changedFields);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Business updated successfully'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 360;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black87, size: screenWidth * 0.06),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit Business',
          style: TextStyle(
            color: Colors.black87,
            fontSize: screenWidth * 0.05,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: EdgeInsets.all(screenWidth * 0.03),
            child: ElevatedButton(
              onPressed: _isLoading ? null : _saveBusiness,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.02),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.06,
                  vertical: screenHeight * 0.01,
                ),
              ),
              child: _isLoading
                  ? SizedBox(
                width: screenWidth * 0.04,
                height: screenWidth * 0.04,
                child: const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : Text(
                'SAVE',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: screenWidth * 0.032,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(screenWidth * 0.04),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('BASIC INFORMATION', screenWidth),
              SizedBox(height: screenHeight * 0.015),
              _buildCard(
                screenWidth,
                screenHeight,
                [
                  _buildTextField(
                    _displayNameController,
                    'Business Name *',
                    Icons.store_outlined,
                    screenWidth,
                    screenHeight,
                    required: true,
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  _buildLabeledField(
                    'Legal Name',
                    _legalNameController,
                    Icons.account_balance_outlined,
                    screenWidth,
                    screenHeight,
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  _buildLabeledDropdown('Trade Type', screenWidth, screenHeight),
                  SizedBox(height: screenHeight * 0.015),
                  _buildDescriptionField(screenWidth, screenHeight),
                ],
              ),
              SizedBox(height: screenHeight * 0.025),
              _buildSectionHeader('CONTACT INFORMATION', screenWidth),
              SizedBox(height: screenHeight * 0.015),
              _buildCard(
                screenWidth,
                screenHeight,
                [
                  _buildLabeledField(
                    'Business Email',
                    _emailController,
                    Icons.email_outlined,
                    screenWidth,
                    screenHeight,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  _buildLabeledField(
                    'Business Phone',
                    _phoneController,
                    Icons.phone_outlined,
                    screenWidth,
                    screenHeight,
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.025),
              _buildSectionHeader('BUSINESS ADDRESS', screenWidth),
              SizedBox(height: screenHeight * 0.015),
              _buildCard(
                screenWidth,
                screenHeight,
                [
                  _buildTextField(
                    _addressLine1Controller,
                    'Address Line 1',
                    Icons.location_on_outlined,
                    screenWidth,
                    screenHeight,
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  _buildTextField(
                    _addressLine2Controller,
                    'Address Line 2',
                    Icons.business_outlined,
                    screenWidth,
                    screenHeight,
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  Row(
                    children: [
                      Expanded(
                        child: _buildLabeledField(
                          'City',
                          _cityController,
                          Icons.location_city_outlined,
                          screenWidth,
                          screenHeight,
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.03),
                      Expanded(
                        child: _buildLabeledField(
                          'State/Code',
                          _stateController,
                          Icons.map_outlined,
                          screenWidth,
                          screenHeight,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.015),
                  _buildTextField(
                    _zipController,
                    'ZIP / Postal Code',
                    Icons.pin_drop_outlined,
                    screenWidth,
                    screenHeight,
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.03),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, double screenWidth) {
    return Text(
      title,
      style: TextStyle(
        fontSize: screenWidth * 0.032,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF6B7280),
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildCard(double screenWidth, double screenHeight, List<Widget> children) {
    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller,
      String hint,
      IconData icon,
      double screenWidth,
      double screenHeight,
      {bool required = false, TextInputType? keyboardType}
      ) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(
        fontSize: screenWidth * 0.04,
        color: Colors.black87,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: const Color(0xFF9CA3AF),
          fontSize: screenWidth * 0.04,
        ),
        prefixIcon: Icon(
          icon,
          size: screenWidth * 0.05,
          color: const Color(0xFF9CA3AF),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.02),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.02),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.02),
          borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
        ),
        filled: true,
        fillColor: const Color(0xFFFAFAFA),
        contentPadding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: screenHeight * 0.018,
        ),
      ),
      validator: required ? (v) => (v == null || v.isEmpty) ? 'Required' : null : null,
      onChanged: (_) => _trackChanges(),
    );
  }

  Widget _buildLabeledField(
      String label,
      TextEditingController controller,
      IconData icon,
      double screenWidth,
      double screenHeight,
      {TextInputType? keyboardType}
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: screenWidth * 0.035,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF6366F1),
          ),
        ),
        SizedBox(height: screenHeight * 0.008),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: TextStyle(
            fontSize: screenWidth * 0.04,
            color: Colors.black87,
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(
              icon,
              size: screenWidth * 0.05,
              color: const Color(0xFF9CA3AF),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.02),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.02),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.02),
              borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
            ),
            filled: true,
            fillColor: const Color(0xFFFAFAFA),
            contentPadding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.04,
              vertical: screenHeight * 0.018,
            ),
          ),
          onChanged: (_) => _trackChanges(),
        ),
      ],
    );
  }

  Widget _buildLabeledDropdown(String label, double screenWidth, double screenHeight) {
    final tradeTypes = [
      {'value': 'plumber', 'label': 'Plumber'},
      {'value': 'electrician', 'label': 'Electrician'},
      {'value': 'hvac', 'label': 'HVAC'},
      {'value': 'locksmith', 'label': 'Locksmith'},
      {'value': 'general_contractor', 'label': 'General Contractor'},
      {'value': 'other', 'label': 'Other'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: screenWidth * 0.035,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF6366F1),
          ),
        ),
        SizedBox(height: screenHeight * 0.008),
        DropdownButtonFormField<String>(
          value: _selectedTradeType,
          style: TextStyle(
            fontSize: screenWidth * 0.04,
            color: Colors.black87,
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(
              Icons.construction_outlined,
              size: screenWidth * 0.05,
              color: const Color(0xFF9CA3AF),
            ),
            suffixIcon: Icon(
              Icons.arrow_drop_down,
              size: screenWidth * 0.06,
              color: const Color(0xFF9CA3AF),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.02),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.02),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.02),
              borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
            ),
            filled: true,
            fillColor: const Color(0xFFFAFAFA),
            contentPadding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.04,
              vertical: screenHeight * 0.018,
            ),
          ),
          items: tradeTypes.map((trade) {
            return DropdownMenuItem<String>(
              value: trade['value'],
              child: Text(
                trade['label']!,
                style: TextStyle(fontSize: screenWidth * 0.04),
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedTradeType = value;
              _trackChanges();
            });
          },
        ),
      ],
    );
  }

  Widget _buildDescriptionField(double screenWidth, double screenHeight) {
    return TextFormField(
      controller: _descriptionController,
      maxLines: 4,
      style: TextStyle(
        fontSize: screenWidth * 0.04,
        color: Colors.black87,
      ),
      decoration: InputDecoration(
        hintText: 'Description',
        hintStyle: TextStyle(
          color: const Color(0xFF9CA3AF),
          fontSize: screenWidth * 0.04,
        ),
        prefixIcon: Padding(
          padding: EdgeInsets.only(bottom: screenHeight * 0.08),
          child: Icon(
            Icons.description_outlined,
            size: screenWidth * 0.05,
            color: const Color(0xFF9CA3AF),
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.02),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.02),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.02),
          borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
        ),
        filled: true,
        fillColor: const Color(0xFFFAFAFA),
        contentPadding: EdgeInsets.all(screenWidth * 0.04),
      ),
      onChanged: (_) => _trackChanges(),
    );
  }
}