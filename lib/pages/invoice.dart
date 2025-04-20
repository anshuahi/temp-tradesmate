import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tradesmate_flutter/components/invoice_pdf_generator.dart';
import 'package:tradesmate_flutter/api-integration/get-customer-details.dart';
import 'package:tradesmate_flutter/models/customer.dart';
import 'package:tradesmate_flutter/service/user_service.dart';
import 'package:lucide_icons/lucide_icons.dart';

// App theme colors - matching with email page
class AppColors {
  static const Color primary = Color(0xFF4F46E5);       // Primary blue
  static const Color secondary = Color(0xFF90CAF9);     // Light blue
  static const Color accent = Color(0xFF64B5F6);        // Medium blue
  static const Color success = Color(0xFF66BB6A);       // Green
  static const Color error = Color(0xFFE53935);         // Red
  static const Color darkBackground = Color(0xFF121212);// Dark mode background
  static const Color darkCard = Color(0xFF1E1E1E);      // Dark mode card
}

class InvoiceItem {
  final String description;
  final int quantity;
  final double unitPrice;

  InvoiceItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
  });

  double get total => quantity * unitPrice;
}

class InvoicePage extends StatefulWidget {
  @override
  _InvoicePageState createState() => _InvoicePageState();
}

class _InvoicePageState extends State<InvoicePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _customerEmailController = TextEditingController();
  final TextEditingController _customerAddressController = TextEditingController();
  final TextEditingController _invoiceNumberController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _unitPriceController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  DateTime _invoiceDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(Duration(days: 30));
  List<InvoiceItem> _items = [];
  final _currencyFormat = NumberFormat.currency(symbol: '\$');

  // Responsive breakpoints
  bool get isSmallScreen => MediaQuery.of(context).size.width < 600;
  bool get isMediumScreen => MediaQuery.of(context).size.width >= 600 && MediaQuery.of(context).size.width < 900;
  bool get isLargeScreen => MediaQuery.of(context).size.width >= 900;

  // Customer selection variables
  bool _isLoadingCustomers = true;
  List<Customer> _customers = [];
  Customer? _selectedCustomer;
  bool _isUsingExistingCustomer = false;
  int? _selectedCustomerIndex;

  @override
  void initState() {
    super.initState();
    _invoiceNumberController.text =
    'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(0, 10)}';
    _loadCustomers(); // Load customers when the page initializes
  }

  // Load customers method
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

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerEmailController.dispose();
    _customerAddressController.dispose();
    _invoiceNumberController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _unitPriceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _addItem() {
    // Check if fields are empty
    if (_descriptionController.text.isEmpty ||
        _quantityController.text.isEmpty ||
        _unitPriceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill in all item fields'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    // Parse values with error handling
    int? quantity;
    double? unitPrice;

    try {
      quantity = int.parse(_quantityController.text);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Quantity must be a valid whole number'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    try {
      // Replace any comma with period to handle different locale formats
      String priceText = _unitPriceController.text.replaceAll(',', '.');
      unitPrice = double.parse(priceText);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unit price must be a valid number'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    // Validate positive values
    if (quantity <= 0 || unitPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Quantity and price must be greater than zero'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    // If all validations pass, add the item
    setState(() {
      _items.add(
        InvoiceItem(
          description: _descriptionController.text,
          quantity: quantity!,
          unitPrice: unitPrice!,
        ),
      );

      // Clear input fields
      _descriptionController.clear();
      _quantityController.clear();
      _unitPriceController.clear();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Item added successfully'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  double get _subtotal => _items.fold(0, (sum, item) => sum + item.total);
  double get _tax => _subtotal * 0.1; // Assuming 10% tax
  double get _total => _subtotal + _tax;

  Future<void> _selectDate(BuildContext context, bool isInvoiceDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isInvoiceDate ? _invoiceDate : _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary, // Primary blue color
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black87,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isInvoiceDate) {
          _invoiceDate = picked;
        } else {
          _dueDate = picked;
        }
      });
    }
  }

  void _generatePDF() async {
    // Check if form is valid
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill in all required fields'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    // Check if we have items
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Add at least one item to generate invoice'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    try {
      // Create the PDF generator
      final pdfGenerator = InvoicePdfGenerator(
        customerName: _customerNameController.text,
        customerEmail: _customerEmailController.text,
        customerAddress: _customerAddressController.text,
        invoiceNumber: _invoiceNumberController.text,
        invoiceDate: _invoiceDate,
        dueDate: _dueDate,
        items: _items,
        notes: _notesController.text,
        companyName: 'TradesMate', // Set your company name
        companyAddress: '123 Business St, Business City, 12345',
        companyPhone: '(123) 456-7890',
        companyEmail: 'info@tradesmate.com',
        companyLogo: 'assets/images/foreground4.jpg',
      );

      // Show a success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invoice generated successfully'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

      // Show options dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Your Invoice is Ready'),
            content: Text('What would you like to do with your invoice?'),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  pdfGenerator.generateAndView();
                },
                child: Text('Open PDF',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  pdfGenerator.generateAndPrint();
                },
                child: Text('Print',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error generating PDF: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  // Customer dropdown widget
  Widget _buildCustomerDropdown(bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Select Existing Customer',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: isDarkMode ? Colors.white.withOpacity(0.9) : Colors.black87,
              ),
            ),
            TextButton.icon(
              icon: Icon(
                _isUsingExistingCustomer ? Icons.add : Icons.people,
                color: AppColors.primary,
                size: 16,
              ),
              label: Text(
                _isUsingExistingCustomer ? 'Enter Manually' : 'Use Existing',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                setState(() {
                  _isUsingExistingCustomer = !_isUsingExistingCustomer;
                  // Clear fields if switching to manual entry
                  if (!_isUsingExistingCustomer) {
                    _selectedCustomer = null;
                    _customerNameController.clear();
                    _customerEmailController.clear();
                    _customerAddressController.clear();
                  }
                });
              },
            ),
          ],
        ),
        if (_isUsingExistingCustomer) ...[
          const SizedBox(height: 12),
          _isLoadingCustomers
              ? Center(
            child: SizedBox(
              height: 24,
              width: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          )
              : Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: DropdownButtonFormField<int>(
              value: _selectedCustomerIndex,
              decoration: InputDecoration(
                hintText: 'Select customer',
                prefixIcon: Icon(Icons.business, color: AppColors.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.primary, width: 2),
                ),
                filled: true,
                fillColor: isDarkMode ? AppColors.darkCard : Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
              icon: Icon(Icons.arrow_drop_down, color: AppColors.primary),
              elevation: 8,
              isExpanded: true,
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black87,
                fontSize: 16,
              ),
              dropdownColor: isDarkMode ? AppColors.darkCard : Colors.white,
              validator: (value) {
                if (_isUsingExistingCustomer && value == null) {
                  return 'Please select a customer';
                }
                return null;
              },
              onChanged: (int? index) {
                // Use print statements for debugging
                print('Selected index: $index');

                if (index != null && index >= 0 && index < _customers.length) {
                  print('Customer at index $index: ${_customers[index].name}');

                  setState(() {
                    _selectedCustomerIndex = index;
                    _selectedCustomer = _customers[index];

                    // Directly use the customer at that index
                    Customer customer = _customers[index];

                    // Update form fields
                    _customerNameController.text = customer.name;
                    _customerEmailController.text = customer.email;
                    _customerAddressController.text = customer.address;

                    print('Updated form fields with customer: ${customer.name}');
                  });
                }
              },
              items: List.generate(_customers.length, (index) {
                Customer customer = _customers[index];
                return DropdownMenuItem<int>(
                  value: index,
                  child: Row(
                    children: [
                      Icon(
                        Icons.business,
                        color: AppColors.primary,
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
              }),
            ),
          ),
          if (_selectedCustomer != null)
            _buildCustomerDetails(isDarkMode),
        ],
      ],
    );
  }

  // Display customer details
  Widget _buildCustomerDetails(bool isDarkMode) {
    // Implement a safety check to ensure _selectedCustomer is not null
    if (_selectedCustomer == null) {
      return SizedBox.shrink();
    }

    // Make a local reference to ensure we're using the right customer
    final customer = _selectedCustomer!;

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey.shade800.withOpacity(0.5) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_circle, color: AppColors.primary, size: 20),
              SizedBox(width: 8),
              Text(
                'Customer Details',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isDarkMode ? Colors.white.withOpacity(0.9) : Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDetailRow(LucideIcons.userCircle, customer.name, isDarkMode),
          const SizedBox(height: 8),
          _buildDetailRow(LucideIcons.phone, customer.phone, isDarkMode),
          const SizedBox(height: 8),
          _buildDetailRow(LucideIcons.mail, customer.email, isDarkMode),
          const SizedBox(height: 8),
          _buildDetailRow(LucideIcons.mapPin, customer.address, isDarkMode),
        ],
      ),
    );
  }
  // Build detail row for customer info
  Widget _buildDetailRow(IconData icon, String detail, bool isDarkMode) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 16),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            detail,
            style: TextStyle(
              fontSize: 14,
              color: isDarkMode ? Colors.white.withOpacity(0.8) : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get the screen size for responsive layout
    final screenSize = MediaQuery.of(context).size;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = AppColors.primary;
    final accentColor = AppColors.secondary;
    final cardColor = isDarkMode ? AppColors.darkCard : Colors.white;
    final backgroundColor = isDarkMode ? AppColors.darkBackground : Color(0xFFF9F9F9);
    final textColor = isDarkMode ? Colors.white.withOpacity(0.9) : Colors.black87;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDarkMode ? AppColors.darkBackground : Colors.white,
        title: Text(
          'Invoice Generator',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: IconButton(
              icon: Icon(Icons.save_alt, color: primaryColor),
              onPressed: _generatePDF,
              tooltip: 'Generate PDF',
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(
          // Dynamic padding based on screen width
            screenSize.width < 600 ? 12.0 :
            screenSize.width < 1200 ? 16.0 :
            24.0
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                color: cardColor,
                child: Padding(
                  padding: EdgeInsets.all(screenSize.width < 600 ? 16.0 : 20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'INVOICE',
                            style: TextStyle(
                              fontSize: screenSize.width < 600 ? 24 : 28,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                              letterSpacing: 1.2,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Create a professional invoice',
                            style: TextStyle(
                              fontSize: screenSize.width < 600 ? 12 : 14,
                              color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        height: 60,
                        width: screenSize.width < 600 ? 120 : 140,
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: primaryColor.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'TradesMate',
                            style: TextStyle(
                              fontSize: screenSize.width < 600 ? 16 : 18,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 24),

              // Customer and invoice details sections
              // Use responsive layout based on screen width
              screenSize.width >= 900
                  ? _buildWideLayout(isDarkMode, primaryColor, cardColor, screenSize)
                  : _buildNarrowLayout(isDarkMode, primaryColor, cardColor, screenSize),

              SizedBox(height: 24),

              // Items section
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                color: cardColor,
                child: Padding(
                  padding: EdgeInsets.all(screenSize.width < 600 ? 16.0 : 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.inventory_2, color: primaryColor, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Items',
                            style: TextStyle(
                              fontSize: screenSize.width < 600 ? 16 : 18,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      // Responsive item input fields
                      screenSize.width >= 600
                          ? _buildWideItemInput(isDarkMode, primaryColor, screenSize)
                          : _buildNarrowItemInput(isDarkMode, primaryColor, screenSize),

                      SizedBox(height: 20),
                      if (_items.isNotEmpty) ...[
                        // Item headers - Responsive layout
                        _buildItemHeaderRow(isDarkMode, primaryColor, screenSize),

                        // Item list with dividers
                        ListView.separated(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: _items.length,
                          separatorBuilder: (context, index) => Divider(
                            color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade200,
                            height: 1,
                          ),
                          itemBuilder: (context, index) {
                            final item = _items[index];
                            return _buildItemRow(item, index, isDarkMode, textColor, screenSize);
                          },
                        ),

                        // Summary section
                        _buildSummarySection(isDarkMode, primaryColor, textColor, screenSize),
                      ],
                    ],
                  ),
                ),
              ),

              SizedBox(height: 24),

              // Notes section
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                color: cardColor,
                child: Padding(
                  padding: EdgeInsets.all(screenSize.width < 600 ? 16.0 : 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.note_alt, color: primaryColor, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Notes',
                            style: TextStyle(
                              fontSize: screenSize.width < 600 ? 16 : 18,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: 'Add notes or terms and conditions...',
                          hintStyle: TextStyle(
                            color: isDarkMode ? Colors.grey.shade500 : Colors.grey.shade400,
                          ),
                          filled: true,
                          fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: primaryColor, width: 2),
                          ),
                          contentPadding: EdgeInsets.all(16),
                        ),
                        style: TextStyle(
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 32),

              // Generate PDF button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _generatePDF,
                  icon: Icon(Icons.picture_as_pdf, size: 20),
                  label: Text(
                    'Generate Invoice PDF',
                    style: TextStyle(
                      fontSize: screenSize.width < 600 ? 14 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: primaryColor,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // Responsive item header row
  Widget _buildItemHeaderRow(bool isDarkMode, Color primaryColor, Size screenSize) {
    return Container(
        decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey.shade700.withOpacity(0.5) : primaryColor.withOpacity(0.05),
    borderRadius: BorderRadius.circular(8),
    ),
    padding: EdgeInsets.symmetric(
    horizontal: screenSize.width < 600 ? 12 : 16,
    vertical: screenSize.width < 600 ? 10 : 12
    ),
    child: Row(
    children: [
    Expanded(
    flex: 3,
    child: Text(
    'Description',
    style: TextStyle(
    fontWeight: FontWeight.bold,
    color: isDarkMode ? Colors.white : primaryColor,
    fontSize: screenSize.width < 600 ? 13 : 14,
    ),
    ),
    ),
    SizedBox(
    width: screenSize.width < 600 ? 50 : 70,
    child: Text(
    'Qty',
    style: TextStyle(
    fontWeight: FontWeight.bold,
    color: isDarkMode ? Colors.white : primaryColor,
    fontSize: screenSize.width < 600 ? 13 : 14,
    ),
    textAlign: TextAlign.center,
    ),
    ),
    Expanded(
    flex: screenSize.width < 600 ? 1 : 2,
    child: Text(
    'Unit Price',
    style: TextStyle(
    fontWeight: FontWeight.bold,
    color: isDarkMode ? Colors.white : primaryColor,
    fontSize: screenSize.width < 600 ? 13 : 14,
    ),
    textAlign: TextAlign.right,
    ),
    ),
    Expanded(
    flex: screenSize.width < 600 ? 1 : 2,
    child: Text(
    'Total',
    style: TextStyle(
    fontWeight: FontWeight.bold,
    color: isDarkMode ? Colors.white : primaryColor,
    fontSize: screenSize.width < 600 ? 13 : 14,
    ),
    textAlign: TextAlign.right,
    ),
    ),
    SizedBox(width: screenSize.width < 600 ? 30 : 40),
      ]
    ),
    );
  }


  // Item row for list
  Widget _buildItemRow(InvoiceItem item, int index, bool isDarkMode, Color textColor, Size screenSize) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: screenSize.width < 600 ? 10 : 14,
        horizontal: screenSize.width < 600 ? 12 : 16,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              item.description,
              style: TextStyle(
                fontSize: screenSize.width < 600 ? 13 : 14,
                color: textColor,
              ),
            ),
          ),
          SizedBox(
            width: screenSize.width < 600 ? 50 : 70,
            child: Text(
              item.quantity.toString(),
              style: TextStyle(
                fontSize: screenSize.width < 600 ? 13 : 14,
                color: textColor,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: screenSize.width < 600 ? 1 : 2,
            child: Text(
              _currencyFormat.format(item.unitPrice),
              style: TextStyle(
                fontSize: screenSize.width < 600 ? 13 : 14,
                color: textColor,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          Expanded(
            flex: screenSize.width < 600 ? 1 : 2,
            child: Text(
              _currencyFormat.format(item.total),
              style: TextStyle(
                fontSize: screenSize.width < 600 ? 13 : 14,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          SizedBox(
            width: screenSize.width < 600 ? 30 : 40,
            child: IconButton(
              icon: Icon(
                Icons.delete_outline,
                color: isDarkMode ? Colors.red.shade300 : Colors.red.shade600,
                size: screenSize.width < 600 ? 18 : 20,
              ),
              padding: EdgeInsets.zero,
              constraints: BoxConstraints(),
              onPressed: () => _removeItem(index),
            ),
          ),
        ],
      ),
    );
  }

  // Summary section with subtotal, tax, and total
  Widget _buildSummarySection(bool isDarkMode, Color primaryColor, Color textColor, Size screenSize) {
    return Container(
      margin: EdgeInsets.only(top: 20),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey.shade800.withOpacity(0.5) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Subtotal',
                style: TextStyle(
                  fontSize: screenSize.width < 600 ? 14 : 15,
                  color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade700,
                ),
              ),
              Text(
                _currencyFormat.format(_subtotal),
                style: TextStyle(
                  fontSize: screenSize.width < 600 ? 14 : 15,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tax (10%)',
                style: TextStyle(
                  fontSize: screenSize.width < 600 ? 14 : 15,
                  color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade700,
                ),
              ),
              Text(
                _currencyFormat.format(_tax),
                style: TextStyle(
                  fontSize: screenSize.width < 600 ? 14 : 15,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ],
          ),
          Divider(
            color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
            height: 24,
            thickness: 1,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: TextStyle(
                  fontSize: screenSize.width < 600 ? 16 : 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              Text(
                _currencyFormat.format(_total),
                style: TextStyle(
                  fontSize: screenSize.width < 600 ? 16 : 18,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Wide layout (for desktop and tablets)
  Widget _buildWideLayout(bool isDarkMode, Color primaryColor, Color cardColor, Size screenSize) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Customer details section
        Expanded(
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: cardColor,
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.person, color: primaryColor, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Customer',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white.withOpacity(0.9) : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  // Customer selection dropdown
                  _buildCustomerDropdown(isDarkMode),
                  SizedBox(height: 20),
                  if (!_isUsingExistingCustomer) ...[
                    TextFormField(
                      controller: _customerNameController,
                      decoration: InputDecoration(
                        labelText: 'Customer Name',
                        labelStyle: TextStyle(
                          color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                        ),
                        prefixIcon: Icon(Icons.person_outline, color: primaryColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: primaryColor, width: 2),
                        ),
                        filled: true,
                        fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                        contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                      ),
                      style: TextStyle(
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                      validator: (value) {
                        if (!_isUsingExistingCustomer && (value == null || value.isEmpty)) {
                          return 'Please enter customer name';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _customerEmailController,
                      decoration: InputDecoration(
                        labelText: 'Customer Email',
                        labelStyle: TextStyle(
                          color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                        ),
                        prefixIcon: Icon(Icons.email_outlined, color: primaryColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: primaryColor, width: 2),
                        ),
                        filled: true,
                        fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                        contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                      ),
                      style: TextStyle(
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                      validator: (value) {
                        if (!_isUsingExistingCustomer && (value == null || value.isEmpty)) {
                          return 'Please enter customer email';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _customerAddressController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'Customer Address',
                        alignLabelWithHint: true,
                        labelStyle: TextStyle(
                          color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                        ),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(top: 12.0, left: 12.0, right: 12.0),
                          child: Icon(Icons.location_on_outlined, color: primaryColor),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: primaryColor, width: 2),
                        ),
                        filled: true,
                        fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                        contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                      ),
                      style: TextStyle(
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                      validator: (value) {
                        if (!_isUsingExistingCustomer && (value == null || value.isEmpty)) {
                          return 'Please enter customer address';
                        }
                        return null;
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: 20),
        // Invoice details section
        Expanded(
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: cardColor,
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.receipt, color: primaryColor, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Invoice Details',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white.withOpacity(0.9) : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  TextFormField(
                    controller: _invoiceNumberController,
                    decoration: InputDecoration(
                      labelText: 'Invoice Number',
                      labelStyle: TextStyle(
                        color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                      ),
                      prefixIcon: Icon(Icons.numbers, color: primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: primaryColor, width: 2),
                      ),
                      filled: true,
                      fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                      contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                    ),
                    style: TextStyle(
                      color: isDarkMode ? Colors.white : Colors.black87,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter invoice number';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16),
                  // Date pickers
                  GestureDetector(
                    onTap: () => _selectDate(context, true),
                    child: AbsorbPointer(
                      child: TextFormField(
                        decoration: InputDecoration(
                          labelText: 'Invoice Date',
                          labelStyle: TextStyle(
                            color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                          ),
                          prefixIcon: Icon(Icons.calendar_today, color: primaryColor),
                          suffixIcon: Icon(Icons.arrow_drop_down, color: primaryColor),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: primaryColor, width: 2),
                          ),
                          filled: true,
                          fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                          contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        ),
                        controller: TextEditingController(
                          text: DateFormat('MMM dd, yyyy').format(_invoiceDate),
                        ),
                        style: TextStyle(
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => _selectDate(context, false),
                    child: AbsorbPointer(
                      child: TextFormField(
                        decoration: InputDecoration(
                          labelText: 'Due Date',
                          labelStyle: TextStyle(
                            color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                          ),
                          prefixIcon: Icon(Icons.event, color: primaryColor),
                          suffixIcon: Icon(Icons.arrow_drop_down, color: primaryColor),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: primaryColor, width: 2),
                          ),
                          filled: true,
                          fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                          contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        ),
                        controller: TextEditingController(
                          text: DateFormat('MMM dd, yyyy').format(_dueDate),
                        ),
                        style: TextStyle(
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Narrow layout (for mobile devices)
  Widget _buildNarrowLayout(bool isDarkMode, Color primaryColor, Color cardColor, Size screenSize) {
    return Column(
      children: [
        // Customer details section
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: cardColor,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.person, color: primaryColor, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Customer',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white.withOpacity(0.9) : Colors.black87,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                // Customer selection dropdown
                _buildCustomerDropdown(isDarkMode),
                SizedBox(height: 16),
                if (!_isUsingExistingCustomer) ...[
                  TextFormField(
                    controller: _customerNameController,
                    decoration: InputDecoration(
                      labelText: 'Customer Name',
                      labelStyle: TextStyle(
                        color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                        fontSize: 14,
                      ),
                      prefixIcon: Icon(Icons.person_outline, color: primaryColor, size: 18),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: primaryColor, width: 2),
                      ),
                      filled: true,
                      fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                      contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                    ),
                    style: TextStyle(
                      color: isDarkMode ? Colors.white : Colors.black87,
                      fontSize: 14,
                    ),
                    validator: (value) {
                      if (!_isUsingExistingCustomer && (value == null || value.isEmpty)) {
                        return 'Please enter customer name';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 12),
                  TextFormField(
                    controller: _customerEmailController,
                    decoration: InputDecoration(
                      labelText: 'Customer Email',
                      labelStyle: TextStyle(
                        color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                        fontSize: 14,
                      ),
                      prefixIcon: Icon(Icons.email_outlined, color: primaryColor, size: 18),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: primaryColor, width: 2),
                      ),
                      filled: true,
                      fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                      contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                    ),
                    style: TextStyle(
                      color: isDarkMode ? Colors.white : Colors.black87,
                      fontSize: 14,
                    ),
                    validator: (value) {
                      if (!_isUsingExistingCustomer && (value == null || value.isEmpty)) {
                        return 'Please enter customer email';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 12),
                  TextFormField(
                    controller: _customerAddressController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Customer Address',
                      alignLabelWithHint: true,
                      labelStyle: TextStyle(
                        color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                        fontSize: 14,
                      ),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(top: 12.0, left: 12.0, right: 12.0),
                        child: Icon(Icons.location_on_outlined, color: primaryColor, size: 18),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: primaryColor, width: 2),
                      ),
                      filled: true,
                      fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                      contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                    ),
                    style: TextStyle(
                      color: isDarkMode ? Colors.white : Colors.black87,
                      fontSize: 14,
                    ),
                    validator: (value) {
                      if (!_isUsingExistingCustomer && (value == null || value.isEmpty)) {
                        return 'Please enter customer address';
                      }
                      return null;
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
        SizedBox(height: 16),
        // Invoice details section
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: cardColor,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.receipt, color: primaryColor, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Invoice Details',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white.withOpacity(0.9) : Colors.black87,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _invoiceNumberController,
                  decoration: InputDecoration(
                    labelText: 'Invoice Number',
                    labelStyle: TextStyle(
                      color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                      fontSize: 14,
                    ),
                    prefixIcon: Icon(Icons.numbers, color: primaryColor, size: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: primaryColor, width: 2),
                    ),
                    filled: true,
                    fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                    contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                  ),
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black87,
                    fontSize: 14,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter invoice number';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 12),
                // Date pickers
                GestureDetector(
                  onTap: () => _selectDate(context, true),
                  child: AbsorbPointer(
                    child: TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Invoice Date',
                        labelStyle: TextStyle(
                          color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                          fontSize: 14,
                        ),
                        prefixIcon: Icon(Icons.calendar_today, color: primaryColor, size: 18),
                        suffixIcon: Icon(Icons.arrow_drop_down, color: primaryColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: primaryColor, width: 2),
                        ),
                        filled: true,
                        fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                        contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                      ),
                      controller: TextEditingController(
                        text: DateFormat('MMM dd, yyyy').format(_invoiceDate),
                      ),
                      style: TextStyle(
                        color: isDarkMode ? Colors.white : Colors.black87,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12),
                GestureDetector(
                  onTap: () => _selectDate(context, false),
                  child: AbsorbPointer(
                    child: TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Due Date',
                        labelStyle: TextStyle(
                          color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                          fontSize: 14,
                        ),
                        prefixIcon: Icon(Icons.event, color: primaryColor, size: 18),
                        suffixIcon: Icon(Icons.arrow_drop_down, color: primaryColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: primaryColor, width: 2),
                        ),
                        filled: true,
                        fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                        contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                      ),
                      controller: TextEditingController(
                        text: DateFormat('MMM dd, yyyy').format(_dueDate),
                      ),
                      style: TextStyle(
                        color: isDarkMode ? Colors.white : Colors.black87,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Wide item input layout (for desktop and tablets)
  Widget _buildWideItemInput(bool isDarkMode, Color primaryColor, Size screenSize) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Description field
        Expanded(
          flex: 3,
          child: TextFormField(
            controller: _descriptionController,
            decoration: InputDecoration(
              labelText: 'Item Description',
              labelStyle: TextStyle(
                color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: primaryColor, width: 2),
              ),
              filled: true,
              fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
              contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            ),
            style: TextStyle(
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
        ),
        SizedBox(width: 12),
        // Quantity field
        SizedBox(
          width: 100,
          child: TextFormField(
            controller: _quantityController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Qty',
              labelStyle: TextStyle(
                color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: primaryColor, width: 2),
              ),
              filled: true,
              fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
              contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            ),
            style: TextStyle(
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
        ),
        SizedBox(width: 12),
        // Unit price field
        SizedBox(
          width: 150,
          child: TextFormField(
            controller: _unitPriceController,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Unit Price',
              labelStyle: TextStyle(
                color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
              ),
              prefixText: '\$ ',
              prefixStyle: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: primaryColor, width: 2),
              ),
              filled: true,
              fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
              contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            ),
            style: TextStyle(
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
        ),
        SizedBox(width: 12),
        // Add button
        ElevatedButton.icon(
          onPressed: _addItem,
          icon: Icon(Icons.add, size: 18),
          label: Text('Add'),
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: primaryColor,
            padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  // Narrow item input layout (for mobile devices)
  Widget _buildNarrowItemInput(bool isDarkMode, Color primaryColor, Size screenSize) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Description field
        TextFormField(
          controller: _descriptionController,
          decoration: InputDecoration(
            labelText: 'Item Description',
            labelStyle: TextStyle(
              color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
              fontSize: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
            filled: true,
            fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
            contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 14),
          ),
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 12),
        // Quantity and price row
        Row(
          children: [
            // Quantity field
            Expanded(
              child: TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  labelStyle: TextStyle(
                    color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                    fontSize: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: primaryColor, width: 2),
                  ),
                  filled: true,
                  fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                  contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                ),
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black87,
                  fontSize: 14,
                ),
              ),
            ),
            SizedBox(width: 12),
            // Unit price field
            Expanded(
              child: TextFormField(
                controller: _unitPriceController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Unit Price',
                  labelStyle: TextStyle(
                    color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
                    fontSize: 14,
                  ),
                  prefixText: '\$ ',
                  prefixStyle: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black87,
                    fontSize: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: primaryColor, width: 2),
                  ),
                  filled: true,
                  fillColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                  contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                ),
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black87,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        // Add button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _addItem,
            icon: Icon(Icons.add, size: 18),
            label: Text('Add Item'),
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: primaryColor,
              padding: EdgeInsets.symmetric(vertical: 14),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}