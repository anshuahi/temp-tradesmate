import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../api-integration/get-all-estimate.dart';
import '../api-integration/get-customer-details.dart';
import '../components/estimate_pdf_generator.dart';
import '../models/customer.dart';
import '../models/estimate.dart';
import '../service/user_service.dart';
import 'Add_customer.dart';

class EstimatePage extends StatefulWidget {
  const EstimatePage({Key? key}) : super(key: key);

  @override
  _EstimatePageState createState() => _EstimatePageState();
}

// Color constant for the app
const Color kPrimaryColor = Color(0xFF7B61FF);

class _EstimatePageState extends State<EstimatePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _jobTypeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  DateTime _estimateDate = DateTime.now();
  DateTime _validUntilDate = DateTime.now().add(Duration(days: 30));

  List<EstimateItem> _items = [];
  bool _isAddingItem = false;
  final TextEditingController _itemDescriptionController =
      TextEditingController();
  final TextEditingController _itemQuantityController = TextEditingController();
  final TextEditingController _itemUnitPriceController =
      TextEditingController();

  // Customer selection variables
  bool _isLoadingCustomers = true;
  List<Customer> _customers = [];
  Customer? _selectedCustomer;
  String? _customerId;

  double get _subtotal => _items.fold(0, (sum, item) => sum + item.total);
  double get _tax => _subtotal * 0.1; // 10% tax rate
  double get _total => _subtotal + _tax;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  // Load customers from API
  Future<void> _loadCustomers() async {
    setState(() {
      _isLoadingCustomers = true;
    });

    try {
      String agentId = UserService().user?.agent_id ?? "";
      if (agentId.isNotEmpty) {
        final customersList = await getAllCustomers(agentId);
        setState(() {
          _customers = customersList;
          _isLoadingCustomers = false;
        });
      } else {
        setState(() {
          _isLoadingCustomers = false;
        });
      }
    } catch (e) {
      print("Error loading customers: $e");
      setState(() {
        _isLoadingCustomers = false;
      });
    }
  }

  // Navigate to add customer page
  void _navigateToAddCustomer() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => AddCustomerPage(
              onCustomerAdded: (Map<String, String> customer) {
                // Handle customer addition logic here
              },
            ),
      ),
    ).then((_) {
      // Refresh customer list after adding new customer
      _loadCustomers();
    });
  }

  void _saveEstimate() async {
    // Check if form is valid
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please fill in all required fields',
            style: GoogleFonts.poppins(),
          ),
        ),
      );
      return;
    }

    // Check if we have at least one item
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Add at least one item to save estimate',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 20),
                Text('Saving estimate...', style: GoogleFonts.poppins()),
              ],
            ),
          ),
        );
      },
    );

    try {
      // Get agent ID from user service
      String agentId = UserService().user?.agent_id ?? "";
      if (agentId.isEmpty) {
        throw Exception("Agent ID not found");
      }

      // Create the estimate object
      final estimate = Estimate(
        estimateDate: _estimateDate,
        validUntilDate: _validUntilDate,
        customerName: _customerNameController.text,
        customerId: _selectedCustomer?.id,
        jobType: _jobTypeController.text,
        jobDescription: _descriptionController.text,
        items: _items,
        notes: _notesController.text,
        // Hardcoded values - in a real app, you'd get these from user settings
        companyName: 'TradesMate',
        companyAddress: '123 Business St, Business City, 12345',
        companyPhone: '(123) 456-7890',
        companyEmail: 'info@tradesmate.com',
        companyLogo: 'assets/images/logo.jpg',
        agentId: agentId,
      );

      // Call the API to add the estimate
      final result = await addEstimate(estimate);

      // Close the loading dialog
      Navigator.of(context).pop();

      if (result != null) {
        // Success - show message and optionally navigate away
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Estimate saved successfully',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.green,
          ),
        );

        // Optionally navigate back or to estimates list
        // Navigator.of(context).pop();
      } else {
        // Failed
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to save estimate. Please try again.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      // Close the loading dialog
      Navigator.of(context).pop();

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error saving estimate: $e',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _jobTypeController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    _itemDescriptionController.dispose();
    _itemQuantityController.dispose();
    _itemUnitPriceController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isEstimateDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isEstimateDate ? _estimateDate : _validUntilDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        if (isEstimateDate) {
          _estimateDate = picked;
        } else {
          _validUntilDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
        elevation: 0,
        title: Text(
          'Create Estimate',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.picture_as_pdf, color: kPrimaryColor),
            onPressed: _generateEstimatePDF,
            tooltip: 'Generate PDF',
          ),
          TextButton.icon(
            onPressed: _saveEstimate,
            icon: Icon(Icons.save_outlined, color: kPrimaryColor),
            label: Text(
              'Save',
              style: GoogleFonts.poppins(
                color: kPrimaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Customer Information'),
              // Replace the old customer info section with the new card
              _isLoadingCustomers
                  ? _buildFormCard(
                    child: const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    isDarkMode: isDark,
                  )
                  : _buildCustomerCard(isDark),
              const SizedBox(height: 24),

              _buildSectionTitle('Estimate Date'),
              // _buildEstimateDateSection(),
              const SizedBox(height: 24),

              _buildSectionTitle('Job Details'),
              _buildJobDetailsSection(),
              const SizedBox(height: 24),

              _buildSectionTitle('Items & Services'),
              const SizedBox(height: 16),
              _buildItemsList(),
              const SizedBox(height: 16),

              if (_isAddingItem) _buildAddItemForm() else _buildAddItemButton(),

              const SizedBox(height: 24),
              if (_items.isNotEmpty) ...[
                _buildPricingSummary(),
                const SizedBox(height: 24),
              ],

              _buildNotesSection(),
              const SizedBox(height: 32),

              Center(
                child: ElevatedButton.icon(
                  onPressed: _generateEstimatePDF,
                  icon: Icon(Icons.picture_as_pdf, color: Colors.white),
                  label: Text(
                    'Generate Estimate PDF',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _generateEstimatePDF() async {
    // Check if form is valid
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please fill in all required fields',
            style: GoogleFonts.poppins(),
          ),
        ),
      );
      return;
    }

    // Check if we have items
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Add at least one item to generate estimate',
            style: GoogleFonts.poppins(),
          ),
        ),
      );
      return;
    }

    try {
      // Create the PDF generator
      final pdfGenerator = EstimatePdfGenerator(
        customerName: _customerNameController.text,
        estimateDate: _estimateDate,
        validUntilDate: _validUntilDate,
        jobType: _jobTypeController.text,
        jobDescription: _descriptionController.text,
        items: _items,
        notes: _notesController.text,
        companyName: 'TradesMate', // Set your company name
        companyAddress: '123 Business St, Business City, 12345',
        companyPhone: '(123) 456-7890',
        companyEmail: 'info@tradesmate.com',
        companyLogo: 'assets/images/logo.jpg',
      );

      // Show a success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Estimate generated successfully',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.green,
        ),
      );

      // Show options dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(
              'Your Estimate is Ready',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
            content: Text(
              'What would you like to do with your estimate?',
              style: GoogleFonts.poppins(),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  pdfGenerator.generateAndView();
                },
                child: Text('Open PDF', style: GoogleFonts.poppins()),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  pdfGenerator.generateAndPrint();
                },
                child: Text('Print', style: GoogleFonts.poppins()),
              ),
            ],
          );
        },
      );
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error generating PDF: $e',
            style: GoogleFonts.poppins(),
          ),
        ),
      );
    }
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
    );
  }

  Widget _buildAddCustomerButton() {
    return ElevatedButton.icon(
      onPressed: _navigateToAddCustomer,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.deepPurple.shade300,
        elevation: 4,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      icon: const Icon(Icons.add, color: Colors.white, size: 16),
      label: Text(
        'Add Customer',
        style: GoogleFonts.inter(
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildCustomerInfoSection({required bool isDarkMode}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Customer',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white70 : Colors.black87,
              ),
            ),
            _buildAddCustomerButton(),
          ],
        ),
        const SizedBox(height: 12),
        _isLoadingCustomers
            ? const Center(
              child: SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
            : DropdownButtonFormField<String>(
              value: _selectedCustomer?.id,
              decoration: InputDecoration(
                hintText: 'Select customer',
                prefixIcon: Icon(
                  Icons.business,
                  color: Colors.deepPurple.shade300,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
              ),
              icon: Icon(
                Icons.arrow_drop_down,
                color: Colors.deepPurple.shade300,
              ),
              elevation: 16,
              isExpanded: true,
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black87,
                fontSize: 16,
              ),
              dropdownColor: isDarkMode ? Colors.grey[850] : Colors.white,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a customer';
                }
                return null;
              },
              onChanged: (String? newValue) {
                setState(() {
                  if (newValue != null) {
                    // Find the customer with the matching ID
                    _selectedCustomer = _customers.firstWhere(
                      (customer) => customer.id == newValue,
                      orElse: () => _customers.first,
                    );
                    _customerNameController.text = _selectedCustomer!.name;
                  }
                });
              },
              items: [
                // Divider when we have customers
                if (_customers.isNotEmpty)
                  DropdownMenuItem<String>(
                    enabled: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'Existing Customers:',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color:
                                  isDarkMode
                                      ? Colors.grey[300]
                                      : Colors.grey[800],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                // Customer items
                ..._customers.map((Customer customer) {
                  return DropdownMenuItem<String>(
                    value: customer.id,
                    child: Row(
                      children: [
                        Icon(
                          Icons.business,
                          color: Colors.deepPurple.shade300,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            customer.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
      ],
    );
  }

  // Build detail row for customer info (similar to customers page)
  Widget _buildDetailRow(IconData icon, String detail, bool isDarkMode) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF7B61FF), size: 16),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            detail,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: isDarkMode ? Colors.white70 : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  // Build customer card with expandable details
  Widget _buildCustomerCard(bool isDarkMode) {
    if (_selectedCustomer == null) {
      return _buildFormCard(
        child: _buildCustomerDropdown(isDarkMode),
        isDarkMode: isDarkMode,
      );
    }

    // If a customer is selected, show an expandable card with details
    final mainColor = const Color(0xFF7B61FF);
    final cardColor = isDarkMode ? Colors.grey[850] : Colors.white;

    // Get customer initials for avatar
    final initials =
        _selectedCustomer!.name.isNotEmpty
            ? _selectedCustomer!.name
                .split(' ')
                .map((e) => e.isNotEmpty ? e[0] : '')
                .join('')
            : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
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
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: true,
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            childrenPadding: EdgeInsets.zero,
            iconColor: isDarkMode ? Colors.white70 : Colors.black87,
            collapsedIconColor: isDarkMode ? Colors.white54 : Colors.black54,
            title: Row(
              children: [
                CircleAvatar(
                  backgroundColor: mainColor,
                  radius: 24,
                  child: Text(
                    initials.length > 2 ? initials.substring(0, 2) : initials,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedCustomer!.name,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Customer',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: isDarkMode ? Colors.white54 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.edit, color: mainColor, size: 20),
                  onPressed: () {
                    // Clear selection to allow picking a different customer
                    setState(() {
                      _selectedCustomer = null;
                      _customerId = null;
                      _customerNameController.text = "";
                      print("Customer selection cleared.");
                    });
                  },
                ),
              ],
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(height: 24),
                    _buildDetailRow(
                      LucideIcons.phone,
                      _selectedCustomer?.phone ?? "N/A",
                      isDarkMode,
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      LucideIcons.mail,
                      _selectedCustomer?.email ?? "N/A",
                      isDarkMode,
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      LucideIcons.mapPin,
                      _selectedCustomer?.address ?? "N/A",
                      isDarkMode,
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

  // Add this helper method for form cards
  Widget _buildFormCard({required Widget child, required bool isDarkMode}) {
    return Card(
      color: isDarkMode ? Colors.grey[900] : Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(padding: const EdgeInsets.all(12.0), child: child),
    );
  }

  // Update the customer dropdown method
  Widget _buildCustomerDropdown(bool isDarkMode) {
    // Colors defined locally to avoid undefined variables
    final primaryColor = Colors.deepPurple;
    final tertiaryColor = Colors.amber[700];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Customer',
              style: GoogleFonts.poppins(
                color: isDarkMode ? Colors.white70 : Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
            _buildAddCustomerButton(),
          ],
        ),
        const SizedBox(height: 12),
        _isLoadingCustomers
            ? Center(
              child: SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: primaryColor,
                ),
              ),
            )
            : Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.1),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: DropdownButtonFormField<String>(
                value: _selectedCustomer?.id,
                isExpanded: true,
                isDense: false,
                icon: Icon(LucideIcons.chevronDown, color: primaryColor),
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
                    borderSide: BorderSide(color: primaryColor, width: 2),
                  ),
                  prefixIcon: Icon(
                    LucideIcons.users,
                    color: primaryColor,
                    size: 20,
                  ),
                  hintText: 'Select Customer',
                  hintStyle: GoogleFonts.poppins(
                    color:
                        isDarkMode
                            ? Colors.grey.shade500
                            : Colors.grey.shade500,
                  ),
                ),
                dropdownColor: isDarkMode ? Colors.grey.shade900 : Colors.white,
                borderRadius: BorderRadius.circular(12),
                style: GoogleFonts.poppins(
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select a customer';
                  }
                  return null;
                },
                onChanged: (String? newValue) {
                  setState(() {
                    if (newValue != null) {
                      // Find the customer with the matching ID
                      _selectedCustomer = _customers.firstWhere(
                        (customer) => customer.id == newValue,
                        orElse: () => _customers.first,
                      );
                      _customerNameController.text = _selectedCustomer!.name;
                    } else {
                      _selectedCustomer = null;
                    }
                  });
                },
                items: [
                  // If customer list is empty, show a placeholder
                  if (_customers.isEmpty)
                    DropdownMenuItem<String>(
                      enabled: false,
                      value: null,
                      child: Text(
                        'No customers available',
                        style: GoogleFonts.poppins(
                          color:
                              isDarkMode
                                  ? Colors.grey.shade500
                                  : Colors.grey.shade500,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),

                  // Existing customers header (only if we have customers)
                  if (_customers.isNotEmpty)
                    DropdownMenuItem<String>(
                      enabled: false,
                      value: null,
                      child: Text(
                        'Existing Customers:',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color:
                              isDarkMode ? Colors.grey[300] : Colors.grey[800],
                        ),
                      ),
                    ),

                  // Customer items
                  ..._customers.map((Customer customer) {
                    return DropdownMenuItem<String>(
                      value: customer.id,
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: primaryColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                customer.name.isNotEmpty
                                    ? customer.name
                                        .substring(0, 1)
                                        .toUpperCase()
                                    : '?',
                                style: GoogleFonts.poppins(
                                  color: primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              customer.name,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),

                  // Manual entry option
                  if (_customers.isNotEmpty)
                    const DropdownMenuItem(enabled: false, child: Divider()),
                  DropdownMenuItem<String>(
                    value: null,
                    child: Row(
                      children: [
                        Icon(LucideIcons.edit, color: tertiaryColor, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'Enter manually',
                          style: GoogleFonts.poppins(
                            color: tertiaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

        // Manual entry field - shows only when "Enter manually" is selected
        if (_selectedCustomer == null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.1),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextFormField(
                controller: _customerNameController,
                style: GoogleFonts.poppins(
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: isDarkMode ? Colors.grey.shade900 : Colors.white,
                  hintText: 'Customer name',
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
                    borderSide: BorderSide(color: primaryColor, width: 2),
                  ),
                  prefixIcon: Icon(
                    LucideIcons.user,
                    color: primaryColor,
                    size: 20,
                  ),
                ),
                validator: (value) {
                  if (_selectedCustomer == null &&
                      (value == null || value.isEmpty)) {
                    return 'Please enter customer name';
                  }
                  return null;
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEstimateDetailsSection() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          TextFormField(
            // controller: _estimateNumberController,
            style: GoogleFonts.poppins(),
            decoration: InputDecoration(
              labelText: 'Estimate Number',
              labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: Icon(Icons.tag, color: kPrimaryColor),
            ),
            validator:
                (value) =>
                    value!.isEmpty ? 'Please enter estimate number' : null,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'Estimate Date',
                    labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: Icon(
                      Icons.calendar_today,
                      color: kPrimaryColor,
                    ),
                  ),
                  controller: TextEditingController(
                    text: DateFormat('yyyy-MM-dd').format(_estimateDate),
                  ),
                ),
              ),
              IconButton(
                icon: Icon(Icons.calendar_today, color: kPrimaryColor),
                onPressed: () => _selectDate(context, true),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'Valid Until',
                    labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: Icon(Icons.date_range, color: kPrimaryColor),
                  ),
                  controller: TextEditingController(
                    text: DateFormat('yyyy-MM-dd').format(_validUntilDate),
                  ),
                ),
              ),
              IconButton(
                icon: Icon(Icons.calendar_today),
                onPressed: () => _selectDate(context, false),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildJobDetailsSection() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          TextFormField(
            controller: _jobTypeController,
            style: GoogleFonts.poppins(),
            decoration: InputDecoration(
              labelText: 'Job Type',
              labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: Icon(Icons.work_outline, color: kPrimaryColor),
            ),
            validator:
                (value) => value!.isEmpty ? 'Please enter job type' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descriptionController,
            style: GoogleFonts.poppins(),
            decoration: InputDecoration(
              labelText: 'Job Description',
              labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: Icon(
                Icons.description_outlined,
                color: kPrimaryColor,
              ),
            ),
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.2)),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 48,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'No items added yet',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _items.length,
        separatorBuilder:
            (context, index) =>
                Divider(color: Colors.grey.withOpacity(0.2), height: 1),
        itemBuilder: (context, index) {
          final item = _items[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            title: Text(
              item.description,
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${item.quantity} × \$${item.unitPrice.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(color: Colors.grey[600]),
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '\$${item.total.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () {
                    setState(() {
                      _items.removeAt(index);
                    });
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAddItemButton() {
    return ElevatedButton.icon(
      onPressed: () {
        setState(() {
          _isAddingItem = true;
        });
      },
      icon: const Icon(Icons.add, color: Colors.white),
      label: Text(
        'Add Item or Service',
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: kPrimaryColor,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildAddItemForm() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.deepPurpleAccent.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add New Item',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _itemDescriptionController,
            style: GoogleFonts.poppins(),
            decoration: InputDecoration(
              labelText: 'Description',
              labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _itemQuantityController,
                  style: GoogleFonts.poppins(),
                  decoration: InputDecoration(
                    labelText: 'Quantity',
                    labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _itemUnitPriceController,
                  style: GoogleFonts.poppins(),
                  decoration: InputDecoration(
                    labelText: 'Unit Price (\$)',
                    labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixText: '\$ ',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                  setState(() {
                    _isAddingItem = false;
                    _itemDescriptionController.clear();
                    _itemQuantityController.clear();
                    _itemUnitPriceController.clear();
                  });
                },
                child: Text(
                  'Cancel',
                  style: GoogleFonts.poppins(color: Colors.grey[600]),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _addItem,
                child: Text(
                  'Add Item',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurpleAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPricingSummary() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Subtotal',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                currencyFormat.format(_subtotal),
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tax (10%)',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                currencyFormat.format(_tax),
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                currencyFormat.format(_total),
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: kPrimaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12),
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
          Text(
            'Notes & Terms',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _notesController,
            style: GoogleFonts.poppins(),
            decoration: InputDecoration(
              hintText: 'Add any additional notes, terms, or conditions...',
              hintStyle: GoogleFonts.poppins(color: Colors.grey[500]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            maxLines: 4,
          ),
        ],
      ),
    );
  }

  void _addItem() {
    if (_itemDescriptionController.text.isEmpty ||
        _itemQuantityController.text.isEmpty ||
        _itemUnitPriceController.text.isEmpty) {
      // Show error message using ScaffoldMessenger
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please fill in all item fields',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Parse values with error handling
    double? quantity;
    double? unitPrice;

    try {
      quantity = double.parse(_itemQuantityController.text);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Quantity must be a valid number',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Replace any comma with period to handle different locale formats
      String priceText = _itemUnitPriceController.text.replaceAll(',', '.');
      unitPrice = double.parse(priceText);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unit price must be a valid number',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validate positive values
    if (quantity <= 0 || unitPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Quantity and price must be greater than zero',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Create new item
    final newItem = EstimateItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      description: _itemDescriptionController.text,
      quantity: quantity,
      unit: 'pcs', // Default unit
      unitPrice: unitPrice,
    );

    // Add to list
    setState(() {
      _items.add(newItem);
      _isAddingItem = false;

      // Clear form fields
      _itemDescriptionController.clear();
      _itemQuantityController.clear();
      _itemUnitPriceController.clear();
    });

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Item added successfully', style: GoogleFonts.poppins()),
        backgroundColor: Colors.green,
      ),
    );
  }
}
