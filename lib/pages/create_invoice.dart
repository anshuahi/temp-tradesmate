import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tradesmate_flutter/components/invoice_pdf_generator.dart';
import 'package:tradesmate_flutter/api-integration/get-customer-details.dart';
import 'package:tradesmate_flutter/models/customer.dart';
import 'package:tradesmate_flutter/service/user_service.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:tradesmate_flutter/models/invoice.dart';
import 'package:tradesmate_flutter/api-integration/get-all-invoice.dart';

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
          backgroundColor: Colors.red.shade700,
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
          backgroundColor: Colors.red.shade700,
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
          backgroundColor: Colors.red.shade700,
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
          backgroundColor: Colors.red.shade700,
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
          backgroundColor: Colors.green.shade700,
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
              primary: Color(0xFF6750A4), // Purple primary color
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

  void _saveInvoice() async {
    // Check if form is valid
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill in all required fields'),
          backgroundColor: Colors.red.shade700,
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
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    try {
      // Get agent ID from user service
      String agentId = UserService().user?.agent_id ?? "";
      if (agentId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Agent ID not found. Please log in again.'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        return;
      }

      // Create invoice object using the standardized model
      final invoice = Invoice(
        invoiceNumber: _invoiceNumberController.text,
        customerName: _customerNameController.text,
        customerEmail: _customerEmailController.text,
        customerAddress: _customerAddressController.text,
        companyName: 'Nice Heating and Air', // Set company name
        companyAddress: '123 Business St, Business City, 12345',
        companyPhone: '(123) 456-7890',
        companyEmail: 'info@tradesmate.com',
        companyInitials: 'TM',
        invoiceDate: _invoiceDate,
        dueDate: _dueDate,
        items: _items,
        notes: _notesController.text,
        agentId: agentId,
      );

      // Call API to save invoice
      final result = await addInvoice(invoice);

      if (result != null) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invoice saved successfully'),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );

        // Optional: Navigate back or to invoice list
        // Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save invoice'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _generatePDF() async {
    // Check if form is valid
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill in all required fields'),
          backgroundColor: Colors.red.shade700,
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
          backgroundColor: Colors.red.shade700,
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
          backgroundColor: Colors.green.shade700,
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
                  style: TextStyle(color: Color(0xFF6750A4)),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  pdfGenerator.generateAndPrint();
                },
                child: Text('Print',
                  style: TextStyle(color: Color(0xFF6750A4)),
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
          backgroundColor: Colors.red.shade700,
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
                color: Color(0xFF6750A4),
                size: 16,
              ),
              label: Text(
                _isUsingExistingCustomer ? 'Enter Manually' : 'Use Existing',
                style: TextStyle(
                  color: Color(0xFF6750A4),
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
                color: Color(0xFF6750A4),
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
                prefixIcon: Icon(Icons.business, color: Color(0xFF6750A4)),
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
                  borderSide: BorderSide(color: Color(0xFF6750A4), width: 2),
                ),
                filled: true,
                fillColor: isDarkMode ? Colors.grey.shade800 : Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
              icon: Icon(Icons.arrow_drop_down, color: Color(0xFF6750A4)),
              elevation: 8,
              isExpanded: true,
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black87,
                fontSize: 16,
              ),
              dropdownColor: isDarkMode ? Colors.grey.shade800 : Colors.white,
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
                        color: Color(0xFF6750A4),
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
              Icon(Icons.account_circle, color: Color(0xFF6750A4), size: 20),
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
        Icon(icon, color: Color(0xFF6750A4), size: 16),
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
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Color(0xFF6750A4); // Purple primary color
    final accentColor = Color(0xFFC9B7FD); // Light purple accent
    final cardColor = isDarkMode ? Colors.grey.shade800 : Colors.white;
    final backgroundColor = isDarkMode ? Colors.grey.shade900 : Color(0xFFF9F9F9);
    final textColor = isDarkMode ? Colors.white.withOpacity(0.9) : Colors.black87;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDarkMode ? Colors.grey.shade900 : Colors.white,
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
                icon: Icon(Icons.save, color: primaryColor),
                onPressed: _saveInvoice,
                tooltip: 'Save Invoice',
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: IconButton(
                icon: Icon(Icons.picture_as_pdf, color: primaryColor),
                onPressed: _generatePDF,
                tooltip: 'Generate PDF',
              ),
            ),
          ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: LayoutBuilder(
            builder: (context, constraints) {
              return Form(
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
                        padding: EdgeInsets.all(20.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'INVOICE',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Create a professional invoice',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              height: 60,
                              width: 140,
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
                                    fontSize: 18,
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

                    // Customer and invoice details - made responsive
                    constraints.maxWidth > 600
                        ? _buildWideLayout(isDarkMode, primaryColor, cardColor)
                        : _buildNarrowLayout(isDarkMode, primaryColor, cardColor),

                    SizedBox(height: 24),

                    // Items section
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      color: cardColor,
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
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
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16),
                            // Responsive item input fields
                            constraints.maxWidth > 600
                                ? _buildWideItemInput(isDarkMode, primaryColor)
                                : _buildNarrowItemInput(isDarkMode, primaryColor),

                            SizedBox(height: 20),
                            if (_items.isNotEmpty) ...[
                              // Item headers
                              Container(
                                decoration: BoxDecoration(
                                  color: isDarkMode ? Colors.grey.shade700.withOpacity(0.5) : primaryColor.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        'Description',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: isDarkMode ? Colors.white : primaryColor,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 70,
                                      child: Text(
                                        'Quantity',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: isDarkMode ? Colors.white : primaryColor,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'Unit Price',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: isDarkMode ? Colors.white : primaryColor,
                                        ),
                                        textAlign: TextAlign.right,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        'Total',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: isDarkMode ? Colors.white : primaryColor,
                                        ),
                                        textAlign: TextAlign.right,
                                      ),
                                    ),
                                    SizedBox(width: 40),
                                  ],
                                ),
                              ),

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
                                  return Container(
                                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: Text(
                                            item.description,
                                            style: TextStyle(
                                              color: textColor,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        SizedBox(
                                          width: 50,
                                          child: Text(
                                            item.quantity.toString(),
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: textColor,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            _currencyFormat.format(item.unitPrice),
                                            textAlign: TextAlign.right,
                                            style: TextStyle(
                                              color: textColor,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            _currencyFormat.format(item.total),
                                            textAlign: TextAlign.right,
                                            style: TextStyle(
                                              color: textColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 40,
                                          child: IconButton(
                                            icon: Icon(
                                              Icons.delete_outline,
                                              color: Colors.red.shade400,
                                              size: 20,
                                            ),
                                            onPressed: () => _removeItem(index),
                                            padding: EdgeInsets.zero,
                                            constraints: BoxConstraints(),
                                            splashRadius: 24,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),

                              // Summary section
                              Container(
                                margin: EdgeInsets.only(top: 20),
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: isDarkMode ? Colors.grey.shade700.withOpacity(0.3) : Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDarkMode ? Colors.grey.shade600 : Colors.grey.shade200,
                                    width: 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Spacer(),
                                        Container(
                                          width: 120,
                                          child: Text(
                                            'Subtotal: ',
                                            style: TextStyle(
                                              color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade700,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            textAlign: TextAlign.right,
                                          ),
                                        ),
                                        Container(
                                          width: 120,
                                          child: Text(
                                            'Tax (10%): ',
                                            style: TextStyle(
                                              color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade700,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            textAlign: TextAlign.right,
                                          ),
                                        ),
                                        Container(
                                          width: 60,
                                          child: Text(
                                            _currencyFormat.format(_tax),
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: textColor,
                                            ),
                                            textAlign: TextAlign.right,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Divider(
                                      color: isDarkMode ? Colors.grey.shade600 : Colors.grey.shade300,
                                      height: 24,
                                      thickness: 1,
                                    ),
                                    Row(
                                      children: [
                                        Spacer(),
                                        Container(
                                          width: 120,
                                          child: Text(
                                            'Total: ',
                                            style: TextStyle(
                                              color: isDarkMode ? Colors.white : Colors.black,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                            textAlign: TextAlign.right,
                                          ),
                                        ),
                                        Container(
                                          width: 120,
                                          child: Text(
                                            _currencyFormat.format(_total),
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: primaryColor,
                                              fontSize: 16,
                                            ),
                                            textAlign: TextAlign.right,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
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
                        padding: EdgeInsets.all(20.0),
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
                                    fontSize: 18,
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
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white, backgroundColor: primaryColor,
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
              );
            }
        ),
      ),
    );
  }

  // Wide layout for customer and invoice info (on larger screens)
  Widget _buildWideLayout(bool isDarkMode, Color primaryColor, Color cardColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Customer details card
        Expanded(
          flex: 1,
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: cardColor,
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.person, color: primaryColor, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Bill To',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white.withOpacity(0.9) : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  // Customer selection
                  _buildCustomerDropdown(isDarkMode),
                  if (!_isUsingExistingCustomer) ...[
                    SizedBox(height: 16),
                    _buildCustomerInputFields(isDarkMode, primaryColor),
                  ],
                ],
              ),
            ),
          ),
        ),

        SizedBox(width: 16),

        // Invoice details card
        Expanded(
          flex: 1,
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: cardColor,
            child: Padding(
              padding: EdgeInsets.all(20.0),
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
                  SizedBox(height: 16),
                  _buildInvoiceInputFields(isDarkMode, primaryColor),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Narrow layout for customer and invoice info (on smaller screens)
  Widget _buildNarrowLayout(bool isDarkMode, Color primaryColor, Color cardColor) {
    return Column(
      children: [
        // Customer details card
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: cardColor,
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.person, color: primaryColor, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Bill To',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white.withOpacity(0.9) : Colors.black87,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                // Customer selection
                _buildCustomerDropdown(isDarkMode),
                if (!_isUsingExistingCustomer) ...[
                  SizedBox(height: 16),
                  _buildCustomerInputFields(isDarkMode, primaryColor),
                ],
              ],
            ),
          ),
        ),

        SizedBox(height: 16),

        // Invoice details card
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: cardColor,
          child: Padding(
            padding: EdgeInsets.all(20.0),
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
                SizedBox(height: 16),
                _buildInvoiceInputFields(isDarkMode, primaryColor),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Customer manual input fields
  Widget _buildCustomerInputFields(bool isDarkMode, Color primaryColor) {
    return Column(
      children: [
        TextFormField(
          controller: _customerNameController,
          decoration: InputDecoration(
            labelText: 'Customer Name',
            prefixIcon: Icon(Icons.person_outline, color: primaryColor),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
            filled: true,
            fillColor: isDarkMode ? Colors.grey.shade800 : Colors.white,
          ),
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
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
            prefixIcon: Icon(Icons.email_outlined, color: primaryColor),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
            filled: true,
            fillColor: isDarkMode ? Colors.grey.shade800 : Colors.white,
          ),
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter customer email';
            }
            // Simple email validation
            if (!value.contains('@') || !value.contains('.')) {
              return 'Please enter a valid email';
            }
            return null;
          },
        ),
        SizedBox(height: 12),
        TextFormField(
          controller: _customerAddressController,
          decoration: InputDecoration(
            labelText: 'Customer Address',
            prefixIcon: Icon(Icons.location_on_outlined, color: primaryColor),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
            filled: true,
            fillColor: isDarkMode ? Colors.grey.shade800 : Colors.white,
          ),
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
          maxLines: 2,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter customer address';
            }
            return null;
          },
        ),
      ],
    );
  }

  // Invoice input fields
  Widget _buildInvoiceInputFields(bool isDarkMode, Color primaryColor) {
    return Column(
      children: [
        TextFormField(
          controller: _invoiceNumberController,
          decoration: InputDecoration(
            labelText: 'Invoice Number',
            prefixIcon: Icon(Icons.numbers, color: primaryColor),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
            filled: true,
            fillColor: isDarkMode ? Colors.grey.shade800 : Colors.white,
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
        // Date picker fields
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _selectDate(context, true),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Invoice Date',
                    prefixIcon: Icon(Icons.calendar_today, color: primaryColor),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
                    ),
                    contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 12),
                    filled: true,
                    fillColor: isDarkMode ? Colors.grey.shade800 : Colors.white,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('MM/dd/yyyy').format(_invoiceDate),
                        style: TextStyle(
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      Icon(Icons.arrow_drop_down, color: primaryColor),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: InkWell(
                onTap: () => _selectDate(context, false),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Due Date',
                    prefixIcon: Icon(Icons.calendar_today, color: primaryColor),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
                    ),
                    contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 12),
                    filled: true,
                    fillColor: isDarkMode ? Colors.grey.shade800 : Colors.white,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('MM/dd/yyyy').format(_dueDate),
                        style: TextStyle(
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      Icon(Icons.arrow_drop_down, color: primaryColor),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Wide layout for item input fields (on larger screens)
  Widget _buildWideItemInput(bool isDarkMode, Color primaryColor) {
    return Row(
      children: [
        // Description
        Expanded(
          flex: 3,
          child: TextFormField(
            controller: _descriptionController,
            decoration: InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: primaryColor, width: 2),
              ),
              filled: true,
              fillColor: isDarkMode ? Colors.grey.shade800 : Colors.white,
            ),
            style: TextStyle(
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
        ),
        SizedBox(width: 10),
        // Quantity
        SizedBox(
          width: 100,
          child: TextFormField(
            controller: _quantityController,
            decoration: InputDecoration(
              labelText: 'Qty',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: primaryColor, width: 2),
              ),
              filled: true,
              fillColor: isDarkMode ? Colors.grey.shade800 : Colors.white,
            ),
            style: TextStyle(
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
            keyboardType: TextInputType.number,
          ),
        ),
        SizedBox(width: 10),
        // Unit price
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: _unitPriceController,
            decoration: InputDecoration(
              labelText: 'Unit Price',
              prefixText: '\$',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: primaryColor, width: 2),
              ),
              filled: true,
              fillColor: isDarkMode ? Colors.grey.shade800 : Colors.white,
            ),
            style: TextStyle(
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
          ),
        ),
        SizedBox(width: 10),
        // Add button
        SizedBox(
          width: 50,
          height: 56,
          child: ElevatedButton(
            onPressed: _addItem,
            child: Icon(Icons.add, color: Colors.white),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }

  // Narrow layout for item input fields (on smaller screens)
  Widget _buildNarrowItemInput(bool isDarkMode, Color primaryColor) {
    return Column(
      children: [
        // Description
        TextFormField(
          controller: _descriptionController,
          decoration: InputDecoration(
            labelText: 'Description',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
            filled: true,
            fillColor: isDarkMode ? Colors.grey.shade800 : Colors.white,
          ),
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        SizedBox(height: 10),
        Row(
          children: [
            // Quantity
            Expanded(
              child: TextFormField(
                controller: _quantityController,
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: primaryColor, width: 2),
                  ),
                  filled: true,
                  fillColor: isDarkMode ? Colors.grey.shade800 : Colors.white,
                ),
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            SizedBox(width: 10),
            // Unit price
            Expanded(
              child: TextFormField(
                controller: _unitPriceController,
                decoration: InputDecoration(
                  labelText: 'Unit Price',
                  prefixText: '\$',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: primaryColor, width: 2),
                  ),
                  filled: true,
                  fillColor: isDarkMode ? Colors.grey.shade800 : Colors.white,
                ),
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        // Add button
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: _addItem,
            icon: Icon(Icons.add, color: Colors.white),
            label: Text(
              'Add Item',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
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