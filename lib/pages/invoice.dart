import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tradesmate_flutter/components/invoice_pdf_generator.dart';
import 'package:tradesmate_flutter/api-integration/get-customer-details.dart'; // Add this import
import 'package:tradesmate_flutter/models/customer.dart'; // Add this import
import 'package:tradesmate_flutter/service/user_service.dart'; // Add this import
import 'package:lucide_icons/lucide_icons.dart'; // Add this import for icons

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

  // Add customer selection variables
  bool _isLoadingCustomers = true;
  List<Customer> _customers = [];
  Customer? _selectedCustomer;
  bool _isUsingExistingCustomer = false;

  @override
  void initState() {
    super.initState();
    _invoiceNumberController.text =
    'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(0, 10)}';
    _loadCustomers(); // Load customers when the page initializes
  }

  // Add method to load customers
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
    // First check if fields are empty
    if (_descriptionController.text.isEmpty ||
        _quantityController.text.isEmpty ||
        _unitPriceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill in all item fields'),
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
          content: Text('Quantity must be a valid whole number'),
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
          content: Text('Unit price must be a valid number'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validate positive values
    if (quantity <= 0 || unitPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Quantity and price must be greater than zero'),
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

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Item added successfully'),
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
        SnackBar(content: Text('Please fill in all required fields')),
      );
      return;
    }

    // Check if we have items
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Add at least one item to generate invoice')),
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
        companyLogo: 'assets/images/logo.jpg',
      );

      // Show a success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invoice generated successfully'),
          backgroundColor: Colors.green,
        ),
      );

      // Show options dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Your Invoice is Ready'),
            content: Text('What would you like to do with your invoice?'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  pdfGenerator.generateAndView();
                },
                child: Text('Open PDF'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  pdfGenerator.generateAndPrint();
                },
                child: Text('Print'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating PDF: $e')),
      );
    }
  }

  // Add customer dropdown widget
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
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: isDarkMode ? Colors.white70 : Colors.black87,
              ),
            ),
            TextButton.icon(
              icon: Icon(
                _isUsingExistingCustomer ? Icons.add : Icons.people,
                color: Colors.deepPurple.shade300,
                size: 16,
              ),
              label: Text(
                _isUsingExistingCustomer ? 'Enter Manually' : 'Use Existing',
                style: TextStyle(
                  color: Colors.deepPurple.shade300,
                  fontWeight: FontWeight.w500,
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
              ? const Center(
            child: SizedBox(
              height: 24,
              width: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            ),
          )
              : DropdownButtonFormField<String>(
            value: _selectedCustomer?.id,
            decoration: InputDecoration(
              hintText: 'Select customer',
              prefixIcon: Icon(Icons.business, color: Colors.deepPurple.shade300),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            ),
            icon: Icon(Icons.arrow_drop_down, color: Colors.deepPurple.shade300),
            elevation: 16,
            isExpanded: true,
            style: TextStyle(
              color: isDarkMode ? Colors.white : Colors.black87,
              fontSize: 16,
            ),
            dropdownColor: isDarkMode ? Colors.grey[850] : Colors.white,
            validator: (value) {
              if (_isUsingExistingCustomer && (value == null || value.isEmpty)) {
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
                  // Populate the customer fields
                  _customerNameController.text = _selectedCustomer!.name;
                  _customerEmailController.text = _selectedCustomer!.email;
                  _customerAddressController.text = _selectedCustomer!.address;
                }
              });
            },
            items: [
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
          if (_selectedCustomer != null)
            _buildCustomerDetails(isDarkMode),
        ],
      ],
    );
  }

  // Add method to display customer details
  Widget _buildCustomerDetails(bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[850] : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Customer Details',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isDarkMode ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          _buildDetailRow(LucideIcons.phone, _selectedCustomer!.phone, isDarkMode),
          const SizedBox(height: 4),
          _buildDetailRow(LucideIcons.mail, _selectedCustomer!.email, isDarkMode),
          const SizedBox(height: 4),
          _buildDetailRow(LucideIcons.mapPin, _selectedCustomer!.address, isDarkMode),
        ],
      ),
    );
  }

  // Add method to build detail row for customer info
  Widget _buildDetailRow(IconData icon, String detail, bool isDarkMode) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.deepPurple.shade300, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            detail,
            style: TextStyle(
              fontSize: 14,
              color: isDarkMode ? Colors.white70 : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Invoice Generator'),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _generatePDF,
            tooltip: 'Generate PDF',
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
                  // Header row with responsive layout
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'INVOICE',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(
                        height: 50,
                        width: 150,
                        child: Placeholder(color: Colors.grey, strokeWidth: 1),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  // Customer and invoice details - made responsive
                  constraints.maxWidth > 600
                      ? _buildWideLayout()
                      : _buildNarrowLayout(),

                  SizedBox(height: 30),
                  Text(
                    'Items',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          // Responsive item input fields
                          constraints.maxWidth > 600
                              ? _buildWideItemInput()
                              : _buildNarrowItemInput(),

                          SizedBox(height: 16),
                          if (_items.isNotEmpty) ...[
                            // Item headers
                            Container(
                              decoration: BoxDecoration(
                                color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              padding: EdgeInsets.all(8.0),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      'Description',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 60,
                                    child: Text(
                                      'Quantity',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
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
                                      ),
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                  SizedBox(width: 40),
                                ],
                              ),
                            ),
                            // Item list
                            ListView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: _items.length,
                              itemBuilder: (context, index) {
                                final item = _items[index];
                                return Container(
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                  padding: EdgeInsets.symmetric(vertical: 8.0),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: Text(
                                          item.description,
                                          style: TextStyle(
                                            color: isDarkMode ? Colors.white : Colors.black87,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 60,
                                        child: Text(
                                          item.quantity.toString(),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: isDarkMode ? Colors.white : Colors.black87,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          _currencyFormat.format(item.unitPrice),
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            color: isDarkMode ? Colors.white : Colors.black87,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          _currencyFormat.format(item.total),
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            color: isDarkMode ? Colors.white : Colors.black87,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 40,
                                        child: IconButton(
                                          icon: Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                            size: 20,
                                          ),
                                          onPressed: () => _removeItem(index),
                                          padding: EdgeInsets.zero,
                                          constraints: BoxConstraints(),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            Divider(
                              color: isDarkMode ? Colors.grey[600] : Colors.grey[300],
                            ),
                            Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Spacer(),
                                      Container(
                                        width: 100,
                                        child: Text(
                                          'Subtotal: ',
                                          style: TextStyle(
                                            color: isDarkMode ? Colors.white : Colors.black87,
                                          ),
                                          textAlign: TextAlign.right,
                                        ),
                                      ),
                                      Container(
                                        width: 100,
                                        child: Text(
                                          _currencyFormat.format(_subtotal),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: isDarkMode ? Colors.white : Colors.black87,
                                          ),
                                          textAlign: TextAlign.right,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Spacer(),
                                      Container(
                                        width: 100,
                                        child: Text(
                                          'Tax (10%): ',
                                          style: TextStyle(
                                            color: isDarkMode ? Colors.white : Colors.black87,
                                          ),
                                          textAlign: TextAlign.right,
                                        ),
                                      ),
                                      Container(
                                        width: 100,
                                        child: Text(
                                          _currencyFormat.format(_tax),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: isDarkMode ? Colors.white : Colors.black87,
                                          ),
                                          textAlign: TextAlign.right,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Spacer(),
                                      Container(
                                        width: 100,
                                        child: Text(
                                          'Total: ',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: isDarkMode ? Colors.white : Colors.black87,
                                          ),
                                          textAlign: TextAlign.right,
                                        ),
                                      ),
                                      Container(
                                        width: 100,
                                        child: Text(
                                          _currencyFormat.format(_total),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            color: isDarkMode ? Colors.white : Colors.black87,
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
                  SizedBox(height: 20),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Notes',
                      border: OutlineInputBorder(),
                      hintText: 'Enter any additional notes here...',
                    ),
                  ),
                  SizedBox(height: 20),
                  Center(
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.picture_as_pdf),
                      label: Text('Generate Invoice PDF'),
                      onPressed: _generatePDF,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Customer and invoice info for wide screens
  Widget _buildWideLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildCustomerInfo()),
        SizedBox(width: 20),
        Expanded(child: _buildInvoiceInfo()),
      ],
    );
  }

  // Customer and invoice info for narrow screens
  Widget _buildNarrowLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCustomerInfo(),
        SizedBox(height: 20),
        _buildInvoiceInfo(),
      ],
    );
  }

  // Modified customer information block to include customer selection
  Widget _buildCustomerInfo() {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bill To:',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        SizedBox(height: 8),

        // Add the customer dropdown here
        _buildCustomerDropdown(isDarkMode),
        SizedBox(height: 16),

        // Only show these fields if not using existing customer
        if (!_isUsingExistingCustomer) ...[
          TextFormField(
            controller: _customerNameController,
            decoration: InputDecoration(
              labelText: 'Customer Name',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter customer name';
              }
              return null;
            },
          ),
          SizedBox(height: 8),
          TextFormField(
            controller: _customerEmailController,
            decoration: InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter email';
              }
              return null;
            },
          ),
          SizedBox(height: 8),
          TextFormField(
            controller: _customerAddressController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Address',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter address';
              }
              return null;
            },
          ),
        ],
      ],
    );
  }

  // Invoice information block
  Widget _buildInvoiceInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _invoiceNumberController,
          decoration: InputDecoration(
            labelText: 'Invoice Number',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter invoice number';
            }
            return null;
          },
        ),
        SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Invoice Date',
                  border: OutlineInputBorder(),
                ),
                controller: TextEditingController(
                  text: DateFormat('yyyy-MM-dd').format(_invoiceDate),
                ),
              ),
            ),
            IconButton(
              icon: Icon(Icons.calendar_today),
              onPressed: () => _selectDate(context, true),
            ),
          ],
        ),
        SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Due Date',
                  border: OutlineInputBorder(),
                ),
                controller: TextEditingController(
                  text: DateFormat('yyyy-MM-dd').format(_dueDate),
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
    );
  }

  // Wide layout for item input
  Widget _buildWideItemInput() {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: TextFormField(
            controller: _descriptionController,
            decoration: InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: TextFormField(
            controller: _quantityController,
            decoration: InputDecoration(
              labelText: 'Quantity',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: TextFormField(
            controller: _unitPriceController,
            decoration: InputDecoration(
              labelText: 'Unit Price',
              border: OutlineInputBorder(),
              prefixText: '\$',
            ),
            keyboardType: TextInputType.number,
          ),
        ),
        SizedBox(width: 8),
        ElevatedButton(
          onPressed: _addItem,
          child: Icon(Icons.add),
          style: ElevatedButton.styleFrom(padding: EdgeInsets.all(16)),
        ),
      ],
    );
  }

  // Narrow layout for item input optimized for mobile
  Widget _buildNarrowItemInput() {
    return Column(
      children: [
        TextFormField(
          controller: _descriptionController,
          decoration: InputDecoration(
            labelText: 'Description',
            border: OutlineInputBorder(),
          ),
        ),
        SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _quantityController,
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                controller: _unitPriceController,
                decoration: InputDecoration(
                  labelText: 'Unit Price',
                  border: OutlineInputBorder(),
                  prefixText: '\$',
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _addItem,
            icon: Icon(Icons.add),
            label: Text('Add Item'),
            style: ElevatedButton.styleFrom(padding: EdgeInsets.all(12)),
          ),
        ),
      ],
    );
  }
}