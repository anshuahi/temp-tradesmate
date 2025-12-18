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
import '../service/local_storage_service.dart';
import 'Add_customer.dart';
import 'billingpage.dart';

const Color kPrimaryColor = Color(0xFF7B61FF);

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
  final TextEditingController _notesController = TextEditingController();

  DateTime _invoiceDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(Duration(days: 30));
  List<InvoiceItem> _items = [];
  final _currencyFormat = NumberFormat.currency(symbol: '\$');

  bool _isLoadingCustomers = true;
  List<Customer> _customers = [];
  Customer? _selectedCustomer;
  String? _customerId;

  @override
  void initState() {
    super.initState();
    _invoiceNumberController.text = 'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(0, 10)}';
    _loadCustomers();
  }

  double get _subtotal => _items.fold(0, (sum, item) => sum + item.total);
  double get _tax => _subtotal * 0.1;
  double get _total => _subtotal + _tax;

  Future<void> _loadCustomers() async {
    if (!mounted) return;

    setState(() {
      _isLoadingCustomers = true;
    });

    try {
      String agentId = UserService().user?.agent_id ?? "";
      if (agentId.isNotEmpty) {
        final customersList = await getAllCustomers(agentId);
        if (!mounted) return;
        setState(() {
          _customers = customersList;
          _isLoadingCustomers = false;
        });
      } else {
        if (!mounted) return;
        setState(() {
          _isLoadingCustomers = false;
        });
      }
    } catch (e) {
      print("Error loading customers: $e");
      if (!mounted) return;
      setState(() {
        _isLoadingCustomers = false;
      });
    }
  }

  void _navigateToAddCustomer() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddCustomerPage(
          onCustomerAdded: (Map<String, String> customer) {},
        ),
      ),
    ).then((_) {
      _loadCustomers();
    });
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerEmailController.dispose();
    _customerAddressController.dispose();
    _invoiceNumberController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveInvoice() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill in all required fields', style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Add at least one item to generate invoice', style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // ✅ CRITICAL FIX: Validate that "Test" customer is not selected
    if (_selectedCustomer == null ||
        _customerNameController.text.isEmpty ||
        _customerNameController.text.toLowerCase() == 'test') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select a valid customer. "Test" is only a default customer and cannot be used for billing.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    try {
      String agentId = UserService().user?.agent_id ?? "local_agent";

      // ✅ FIX: Use the ACTUAL selected customer's data
      final invoice = Invoice(
        invoiceNumber: _invoiceNumberController.text,
        customerName: _selectedCustomer!.name, // ✅ Use selected customer's actual name
        customerEmail: _selectedCustomer!.email, // ✅ Use selected customer's actual email
        customerAddress: _selectedCustomer!.address, // ✅ Use selected customer's actual address
        companyName: 'TradesMate',
        companyAddress: '123 Business St, Business City, 12345',
        companyPhone: '(123) 456-7890',
        companyEmail: 'info@tradesmate.com',
        companyInitials: 'TM',
        invoiceDate: _invoiceDate,
        dueDate: _dueDate,
        items: _items,
        notes: _notesController.text,
        agentId: agentId,
        status: 'Pending',
      );

      await LocalStorageService().addInvoice(invoice);

      // ✅ NEW: Show success popup with options
      _showSuccessDialog(invoice);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e', style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ✅ NEW METHOD: Success popup with PDF and Billing options
  void _showSuccessDialog(Invoice invoice) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 48,
              ),
              SizedBox(height: 12),
              Text(
                'Document Saved Successfully',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          content: Text(
            'Your invoice has been created successfully. What would you like to do next?',
            style: GoogleFonts.poppins(fontSize: 14),
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: EdgeInsets.all(16),
          actions: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Option 1: Open PDF
                ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.of(dialogContext).pop(); // Close dialog

                    // Small delay then generate PDF
                    await Future.delayed(Duration(milliseconds: 300));

                    try {
                      final pdfGenerator = InvoicePdfGenerator(
                        customerName: _selectedCustomer!.name,
                        customerEmail: _selectedCustomer!.email,
                        customerAddress: _selectedCustomer!.address,
                        invoiceNumber: _invoiceNumberController.text,
                        invoiceDate: _invoiceDate,
                        dueDate: _dueDate,
                        items: _items,
                        notes: _notesController.text,
                        companyName: 'TradesMate',
                        companyAddress: '123 Business St, Business City, 12345',
                        companyPhone: '(123) 456-7890',
                        companyEmail: 'info@tradesmate.com',
                        companyLogo: 'assets/images/logo.jpg',
                      );

                      // Call without context - invoice generator doesn't take parameters
                      await pdfGenerator.generateAndView();
                    } catch (e) {
                      print('PDF Generation Error: $e');
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error opening PDF: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  icon: Icon(Icons.picture_as_pdf, size: 20),
                  label: Text(
                    'Open PDF',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                SizedBox(height: 12),

                // Option 2: Go to Billing Page
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(); // Close dialog

                    // Navigate to Billing Page - use push instead of replacement so user can come back
                    Future.delayed(Duration(milliseconds: 100), () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => BillingPage(),
                        ),
                      );
                    });
                  },
                  icon: Icon(Icons.receipt_long, size: 20),
                  label: Text(
                    'Go to Billing',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _generatePDF() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please fill in all required fields', style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Add at least one item to generate invoice', style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // ✅ FIX: Validate customer selection before PDF generation
    if (_selectedCustomer == null || _customerNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select a customer first',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      // ✅ FIX: Use actual selected customer data
      final pdfGenerator = InvoicePdfGenerator(
        customerName: _selectedCustomer!.name, // ✅ Use selected customer's actual name
        customerEmail: _selectedCustomer!.email, // ✅ Use selected customer's actual email
        customerAddress: _selectedCustomer!.address, // ✅ Use selected customer's actual address
        invoiceNumber: _invoiceNumberController.text,
        invoiceDate: _invoiceDate,
        dueDate: _dueDate,
        items: _items,
        notes: _notesController.text,
        companyName: 'TradesMate',
        companyAddress: '123 Business St, Business City, 12345',
        companyPhone: '(123) 456-7890',
        companyEmail: 'info@tradesmate.com',
        companyLogo: 'assets/images/logo.jpg',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invoice generated successfully', style: GoogleFonts.poppins()),
          backgroundColor: Colors.green,
        ),
      );

      showDialog(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: Text('Your Invoice is Ready', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            content: Text('What would you like to do with your invoice?', style: GoogleFonts.poppins()),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            actions: [
              TextButton(
                onPressed: () async {
                  Navigator.of(dialogContext).pop();
                  // Add delay before PDF generation
                  await Future.delayed(Duration(milliseconds: 200));
                  await pdfGenerator.generateAndView();
                },
                child: Text('Open PDF', style: GoogleFonts.poppins(color: kPrimaryColor)),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  pdfGenerator.generateAndPrint();
                },
                child: Text('Print', style: GoogleFonts.poppins(color: kPrimaryColor)),
              ),
            ],
          );
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error generating PDF: $e', style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text('New Invoice', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: Icon(Icons.picture_as_pdf),
            onPressed: _generatePDF,
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                color: Colors.white,
                padding: EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 70,
                      child: _buildSimpleCustomerField(),
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _invoiceNumberController,
                      decoration: InputDecoration(
                        labelText: 'Invoice Number',
                        prefixIcon: Icon(Icons.tag, color: kPrimaryColor),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.grey[50],
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      validator: (value) => value!.isEmpty ? 'Required' : null,
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _selectDate(context, true),
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.grey[50],
                              ),
                              child: Row(
                                children: [
                                  Icon(LucideIcons.calendar, color: kPrimaryColor, size: 20),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text('Invoice Date', style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[600])),
                                        Text(DateFormat('MMM dd, yyyy').format(_invoiceDate), style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _selectDate(context, false),
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.grey[50],
                              ),
                              child: Row(
                                children: [
                                  Icon(LucideIcons.calendarClock, color: kPrimaryColor, size: 20),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text('Due Date', style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[600])),
                                        Text(DateFormat('MMM dd, yyyy').format(_dueDate), style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                height: 60,
                color: kPrimaryColor,
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Items (${_items.length})', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16)),
                    Text('\$${_total.toStringAsFixed(2)}', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
              ),
              Expanded(
                child: _items.isEmpty ? _buildEmptyState() : _buildItemsList(),
              ),
              SafeArea(
                top: false,
                child: Container(
                  padding: EdgeInsets.all(16),
                  color: Colors.white,
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _showAddItemDialog,
                          icon: Icon(Icons.add),
                          label: Text('Add Item'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[600],
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: _saveInvoice,
                          icon: Icon(Icons.save),
                          label: Text('Save Invoice'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
  }

  Widget _buildSimpleCustomerField() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: _isLoadingCustomers
          ? ListTile(
        dense: true,
        leading: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
        title: Text('Loading customers...', style: GoogleFonts.poppins(fontSize: 14)),
      )
          : _selectedCustomer != null
          ? ListTile(
        dense: true,
        leading: CircleAvatar(
          radius: 16,
          backgroundColor: kPrimaryColor,
          child: Text(
            _selectedCustomer!.name.isNotEmpty ? _selectedCustomer!.name[0].toUpperCase() : '?',
            style: TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
        title: Text(
          _selectedCustomer!.name, // ✅ This will now show the correct name
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          _selectedCustomer!.email.isNotEmpty ? _selectedCustomer!.email : (_selectedCustomer!.phone ?? 'No contact'),
          style: GoogleFonts.poppins(fontSize: 12),
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          icon: Icon(Icons.edit, color: kPrimaryColor, size: 20),
          onPressed: () {
            setState(() {
              _selectedCustomer = null;
              _customerId = null;
              _customerNameController.clear();
              _customerEmailController.clear();
              _customerAddressController.clear();
            });
          },
        ),
      )
          : ListTile(
        dense: true,
        leading: Icon(LucideIcons.user, color: kPrimaryColor, size: 20),
        title: DropdownButtonFormField<String>(
          value: _customerId,
          decoration: InputDecoration(
            hintText: 'Select or add customer',
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          validator: (value) {
            if (_selectedCustomer == null && _customerNameController.text.isEmpty) {
              return 'Please select a customer';
            }
            return null;
          },
          isExpanded: true,
          items: [
            if (_customers.isEmpty)
              DropdownMenuItem(
                enabled: false,
                value: 'no_customers',
                child: Text('No customers found', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500])),
              ),
            ..._customers.map((customer) {
              return DropdownMenuItem(
                value: customer.id,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(customer.name, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                    if (customer.email.isNotEmpty || customer.phone != null)
                      Text(
                        customer.email.isNotEmpty ? customer.email : (customer.phone ?? ''),
                        style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              );
            }).toList(),
            if (_customers.isNotEmpty)
              DropdownMenuItem(
                value: 'add_new',
                child: Row(
                  children: [
                    Icon(Icons.add, color: kPrimaryColor, size: 16),
                    SizedBox(width: 8),
                    Text('Add New Customer', style: GoogleFonts.poppins(color: kPrimaryColor, fontSize: 14)),
                  ],
                ),
              ),
          ],
          onChanged: (value) {
            if (value == 'add_new') {
              _navigateToAddCustomer();
            } else if (value != null && value != 'no_customers') {
              // ✅ CRITICAL FIX: Properly bind the selected customer
              final selectedCust = _customers.firstWhere(
                    (c) => c.id == value,
                orElse: () => _customers.first,
              );
              setState(() {
                _customerId = value;
                _selectedCustomer = selectedCust;
                _customerNameController.text = selectedCust.name;
                _customerEmailController.text = selectedCust.email;
                _customerAddressController.text = selectedCust.address;
              });
            }
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.fileText, size: 64, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text('No items added yet', style: GoogleFonts.poppins(fontSize: 18, color: Colors.grey[600])),
          SizedBox(height: 8),
          Text('Tap "Add Item" to get started', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _buildItemsList() {
    return ListView.separated(
      padding: EdgeInsets.all(16),
      itemCount: _items.length,
      separatorBuilder: (context, index) => SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = _items[index];
        return Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: Offset(0, 2))],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.description, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16), maxLines: 2, overflow: TextOverflow.ellipsis),
                    SizedBox(height: 4),
                    Text('${item.quantity} × \$${item.unitPrice.toStringAsFixed(2)}', style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 14)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('\$${item.total.toStringAsFixed(2)}', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: kPrimaryColor)),
                  SizedBox(height: 4),
                  GestureDetector(
                    onTap: () => setState(() => _items.removeAt(index)),
                    child: Container(
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(4)),
                      child: Icon(LucideIcons.trash2, size: 16, color: Colors.red),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddItemDialog() {
    final descController = TextEditingController();
    final qtyController = TextEditingController();
    final priceController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;
        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)))),
                  SizedBox(height: 20),
                  Text('Add New Item', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(height: 20),
                  TextFormField(
                    controller: descController,
                    decoration: InputDecoration(
                      labelText: 'Item Description',
                      prefixIcon: Icon(LucideIcons.package, color: kPrimaryColor),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: qtyController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Qty',
                            prefixIcon: Icon(LucideIcons.hash, color: kPrimaryColor),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: Colors.grey[50],
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: priceController,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: 'Price',
                            prefixIcon: Icon(LucideIcons.dollarSign, color: kPrimaryColor),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: Colors.grey[50],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (descController.text.isEmpty || qtyController.text.isEmpty || priceController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please fill all fields'), backgroundColor: Colors.red));
                          return;
                        }

                        try {
                          final qty = int.parse(qtyController.text);
                          final price = double.parse(priceController.text);

                          if (qty <= 0 || price <= 0) throw Exception('Values must be positive');

                          final newItem = InvoiceItem(description: descController.text, quantity: qty, unitPrice: price);

                          setState(() => _items.add(newItem));
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Item added successfully'), backgroundColor: Colors.green));
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please enter valid numbers'), backgroundColor: Colors.red));
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Add Item', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _selectDate(BuildContext context, bool isInvoiceDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isInvoiceDate ? _invoiceDate : _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: kPrimaryColor, onPrimary: Colors.white, surface: Colors.white, onSurface: Colors.black87),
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
}