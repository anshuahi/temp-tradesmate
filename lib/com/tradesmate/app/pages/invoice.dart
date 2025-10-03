import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';

import '../api-integration/get-all-invoice.dart';
import '../api-integration/get-customer-details.dart';
import '../components/invoice_pdf_generator.dart';
import '../models/customer.dart';
import '../models/invoice.dart';
import '../service/user_service.dart';
import 'Add_customer.dart';

// Color constant for the app
const Color kPrimaryColor = Color(0xFF7B61FF);

class InvoicePage extends StatefulWidget {
  @override
  _InvoicePageState createState() => _InvoicePageState();
}


class _InvoicePageState extends State<InvoicePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _customerEmailController =
      TextEditingController();
  final TextEditingController _customerAddressController =
      TextEditingController();
  final TextEditingController _invoiceNumberController =
      TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _unitPriceController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  DateTime _invoiceDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(Duration(days: 30));
  List<InvoiceItem> _items = [];
  bool _isAddingItem = false;
  final _currencyFormat = NumberFormat.currency(symbol: '\$');

  // Customer selection variables
  bool _isLoadingCustomers = true;
  List<Customer> _customers = [];
  Customer? _selectedCustomer;
  String? _customerId;

  @override
  void initState() {
    super.initState();
    _invoiceNumberController.text =
        'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(0, 10)}';
    _loadCustomers(); // Load customers when the page initializes
  }

  Widget _buildInvoiceDetailsSection() {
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
            controller: _invoiceNumberController,
            style: GoogleFonts.poppins(),
            decoration: InputDecoration(
              labelText: 'Invoice Number',
              labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: Icon(Icons.tag, color: kPrimaryColor),
            ),
            validator:
                (value) =>
                    value!.isEmpty ? 'Please enter invoice number' : null,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'Invoice Date',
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
                    text: DateFormat('yyyy-MM-dd').format(_invoiceDate),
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
                    labelText: 'Due Date',
                    labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: Icon(Icons.date_range, color: kPrimaryColor),
                  ),
                  controller: TextEditingController(
                    text: DateFormat('yyyy-MM-dd').format(_dueDate),
                  ),
                ),
              ),
              IconButton(
                icon: Icon(Icons.calendar_today, color: kPrimaryColor),
                onPressed: () => _selectDate(context, false),
              ),
            ],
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
                '${item.quantity} × ${_currencyFormat.format(item.unitPrice)}',
                style: GoogleFonts.poppins(color: Colors.grey[600]),
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _currencyFormat.format(item.total),
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _removeItem(index),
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
        border: Border.all(color: kPrimaryColor.withOpacity(0.3)),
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
            controller: _descriptionController,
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
                  controller: _quantityController,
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
                  controller: _unitPriceController,
                  style: GoogleFonts.poppins(),
                  decoration: InputDecoration(
                    labelText: 'Unit Price (\$)',
                    labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixText: '\$ ',
                  ),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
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
                    _descriptionController.clear();
                    _quantityController.clear();
                    _unitPriceController.clear();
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
                  backgroundColor: kPrimaryColor,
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
                _currencyFormat.format(_subtotal),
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
                _currencyFormat.format(_tax),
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
                _currencyFormat.format(_total),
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
        elevation: 0,
        title: Text(
          'Create Invoice',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.picture_as_pdf, color: kPrimaryColor),
            onPressed: _generatePDF,
            tooltip: 'Generate PDF',
          ),
          TextButton.icon(
            onPressed: _saveInvoice,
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
              // Customer information section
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

              _buildSectionTitle('Invoice Details'),
              _buildInvoiceDetailsSection(),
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
                  onPressed: _generatePDF,
                  icon: Icon(Icons.picture_as_pdf, color: Colors.white),
                  label: Text(
                    'Generate Invoice PDF',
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
    int? quantity;
    double? unitPrice;

    try {
      quantity = int.parse(_quantityController.text);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Quantity must be a valid whole number',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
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
      _isAddingItem = false;

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Item added successfully',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.green,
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
              primary: kPrimaryColor,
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
          content: Text(
            'Please fill in all required fields',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Check if we have items
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Add at least one item to generate invoice',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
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
                const CircularProgressIndicator(color: kPrimaryColor),
                const SizedBox(width: 20),
                Text('Saving invoice...', style: GoogleFonts.poppins()),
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
        // Close the loading dialog
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Agent ID not found. Please log in again.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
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
        companyName: 'TradesMate',
        // Set company name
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

      // Close the loading dialog
      Navigator.of(context).pop();

      if (result != null) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Invoice saved successfully',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to save invoice',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      // Close the loading dialog
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e', style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _generatePDF() async {
    // Check if form is valid
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please fill in all required fields',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Check if we have items
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Add at least one item to generate invoice',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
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
        companyName: 'TradesMate',
        // Set your company name
        companyAddress: '123 Business St, Business City, 12345',
        companyPhone: '(123) 456-7890',
        companyEmail: 'info@tradesmate.com',
        companyLogo: 'assets/images/logo.jpg',
      );

      // Show a success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Invoice generated successfully',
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
              'Your Invoice is Ready',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
            content: Text(
              'What would you like to do with your invoice?',
              style: GoogleFonts.poppins(),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  pdfGenerator.generateAndView();
                },
                child: Text(
                  'Open PDF',
                  style: GoogleFonts.poppins(color: kPrimaryColor),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  pdfGenerator.generateAndPrint();
                },
                child: Text(
                  'Print',
                  style: GoogleFonts.poppins(color: kPrimaryColor),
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
          content: Text(
            'Error generating PDF: $e',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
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

  // Build detail row for customer info (similar to customers page)
  Widget _buildDetailRow(IconData icon, String detail, bool isDarkMode) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: kPrimaryColor, size: 16),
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

  // Add this helper method for form cards
  Widget _buildFormCard({required Widget child, required bool isDarkMode}) {
    return Card(
      color: isDarkMode ? Colors.grey[850] : Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(padding: const EdgeInsets.all(16.0), child: child),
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
    final mainColor = kPrimaryColor;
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
                      _customerEmailController.text = "";
                      _customerAddressController.text = "";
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

  // Customer dropdown widget
  Widget _buildCustomerDropdown(bool isDarkMode) {
    // Colors defined locally to avoid undefined variables
    final primaryColor = kPrimaryColor;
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
                  if (_selectedCustomer == null &&
                      (_customerNameController.text.isEmpty)) {
                    return 'Please select a customer or enter details manually';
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
                      _customerEmailController.text = _selectedCustomer!.email;
                      _customerAddressController.text =
                          _selectedCustomer!.address;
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

        // Manual entry fields - shows only when "Enter manually" is selected
        if (_selectedCustomer == null) ...[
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

          const SizedBox(height: 12),

          Container(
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
              controller: _customerEmailController,
              keyboardType: TextInputType.emailAddress,
              style: GoogleFonts.poppins(
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: isDarkMode ? Colors.grey.shade900 : Colors.white,
                hintText: 'Customer email',
                hintStyle: GoogleFonts.poppins(
                  color:
                      isDarkMode ? Colors.grey.shade500 : Colors.grey.shade500,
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
                  LucideIcons.mail,
                  color: primaryColor,
                  size: 20,
                ),
              ),
              validator: (value) {
                if (_selectedCustomer == null) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter customer email';
                  }
                  if (!value.contains('@') || !value.contains('.')) {
                    return 'Please enter a valid email';
                  }
                }
                return null;
              },
            ),
          ),

          const SizedBox(height: 12),

          Container(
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
              controller: _customerAddressController,
              maxLines: 2,
              style: GoogleFonts.poppins(
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: isDarkMode ? Colors.grey.shade900 : Colors.white,
                hintText: 'Customer address',
                hintStyle: GoogleFonts.poppins(
                  color:
                      isDarkMode ? Colors.grey.shade500 : Colors.grey.shade500,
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
                  LucideIcons.mapPin,
                  color: primaryColor,
                  size: 20,
                ),
              ),
              validator: (value) {
                if (_selectedCustomer == null &&
                    (value == null || value.isEmpty)) {
                  return 'Please enter customer address';
                }
                return null;
              },
            ),
          ),
        ],
      ],
    );
  }
}
