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
import '../service/local_storage_service.dart';
import 'Add_customer.dart';

import 'billingpage.dart';

class EstimatePage extends StatefulWidget {
  const EstimatePage({Key? key}) : super(key: key);

  @override
  _EstimatePageState createState() => _EstimatePageState();
}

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
  bool _isLoadingCustomers = true;
  List<Customer> _customers = [];
  Customer? _selectedCustomer;
  String? _customerId;

  double get _subtotal => _items.fold(0, (sum, item) => sum + item.total);
  double get _tax => _subtotal * 0.1;
  double get _total => _subtotal + _tax;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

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

  void _saveEstimate() async {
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
      String agentId = UserService().user?.agent_id ?? "";

      // Generate unique estimate ID
      final estimateId = DateTime.now().millisecondsSinceEpoch.toString();

      // ✅ FIX: Use the ACTUAL selected customer's name, not a hardcoded value
      final estimate = Estimate(
        estimateId: estimateId,
        estimateDate: _estimateDate,
        validUntilDate: _validUntilDate,
        customerName: _selectedCustomer!.name, // ✅ Use selected customer's actual name
        customerId: _selectedCustomer!.id,
        jobType: _jobTypeController.text,
        jobDescription: _descriptionController.text,
        items: _items,
        notes: _notesController.text,
        companyName: 'TradesMate',
        companyAddress: '123 Business St, Business City, 12345',
        companyPhone: '(123) 456-7890',
        companyEmail: 'info@tradesmate.com',
        companyLogo: 'assets/images/logo.jpg',
        agentId: agentId.isEmpty ? "local_agent" : agentId,
        status: 'Pending',
      );

      // Save to local storage
      await LocalStorageService().addEstimate(estimate);

      // ✅ NEW: Show success popup with options
      _showSuccessDialog(estimate);

    } catch (e) {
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

  // ✅ NEW METHOD: Success popup with PDF and Billing options
  void _showSuccessDialog(Estimate estimate) {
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
            'Your estimate has been created successfully. What would you like to do next?',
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
                  onPressed: () {
                    Navigator.of(dialogContext).pop(); // Close dialog

                    // Small delay then generate PDF
                    Future.delayed(Duration(milliseconds: 300), () {
                      try {
                        final pdfGenerator = EstimatePdfGenerator(
                          customerName: _selectedCustomer!.name,
                          estimateDate: _estimateDate,
                          validUntilDate: _validUntilDate,
                          jobType: _jobTypeController.text,
                          jobDescription: _descriptionController.text,
                          items: _items,
                          notes: _notesController.text,
                          companyName: 'TradesMate',
                          companyAddress: '123 Business St, Business City, 12345',
                          companyPhone: '(123) 456-7890',
                          companyEmail: 'info@tradesmate.com',
                          companyLogo: 'assets/images/logo.jpg',
                        );

                        pdfGenerator.generateAndView(context);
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
                    });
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

  @override
  void dispose() {
    _customerNameController.dispose();
    _jobTypeController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _generateEstimatePDF() async {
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
      // ✅ FIX: Use actual selected customer name
      final pdfGenerator = EstimatePdfGenerator(
        customerName: _selectedCustomer!.name, // ✅ Use selected customer's actual name
        estimateDate: _estimateDate,
        validUntilDate: _validUntilDate,
        jobType: _jobTypeController.text,
        jobDescription: _descriptionController.text,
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
          content: Text(
            'Estimate generated successfully',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.green,
        ),
      );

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
                  pdfGenerator.generateAndView(context);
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.of(context).size.height;
    final headerMinHeight = 120.0;
    final itemsHeaderHeight = 60.0;
    final bottomBarHeight = 80.0;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'New Estimate',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.picture_as_pdf),
            onPressed: _generateEstimatePDF,
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: headerMinHeight + 40, maxHeight: headerMinHeight + 60),
                child: Container(
                  color: Colors.white,
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 70,
                        child: _buildSimpleCustomerField(),
                      ),
                      SizedBox(height: 20),
                      TextFormField(
                        controller: _jobTypeController,
                        decoration: InputDecoration(
                          labelText: 'Job Type',
                          prefixIcon: Icon(LucideIcons.wrench, color: kPrimaryColor),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.grey[50],
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        validator: (value) => value!.isEmpty ? 'Required' : null,
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                height: itemsHeaderHeight,
                color: kPrimaryColor,
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Items (${_items.length})',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '\$${_total.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  color: Colors.transparent,
                  child: _items.isEmpty ? _buildEmptyState() : _buildItemsList(),
                ),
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
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: _saveEstimate,
                          icon: Icon(Icons.save),
                          label: Text('Save Estimate'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 14),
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
        leading: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        title: Text(
          'Loading customers...',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
      )
          : _selectedCustomer != null
          ? ListTile(
        dense: true,
        leading: CircleAvatar(
          radius: 16,
          backgroundColor: kPrimaryColor,
          child: Text(
            _selectedCustomer!.name[0].toUpperCase(),
            style: TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
        title: Text(
          _selectedCustomer!.name, // ✅ This will now show the correct name
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          _selectedCustomer!.phone ?? 'No phone',
          style: GoogleFonts.poppins(fontSize: 12),
        ),
        trailing: IconButton(
          icon: Icon(Icons.edit, color: kPrimaryColor, size: 20),
          onPressed: () => setState(() {
            _selectedCustomer = null;
            _customerNameController.clear(); // ✅ Clear the text field
          }),
        ),
      )
          : ListTile(
        dense: true,
        leading: Icon(LucideIcons.user, color: kPrimaryColor, size: 20),
        title: DropdownButtonFormField<String>(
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
          items: [
            ..._customers.map(
                  (customer) => DropdownMenuItem(
                value: customer.id,
                child: Text(
                  customer.name,
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
              ),
            ),
            DropdownMenuItem(
              value: 'add_new',
              child: Row(
                children: [
                  Icon(Icons.add, color: kPrimaryColor, size: 16),
                  SizedBox(width: 8),
                  Text(
                    'Add New Customer',
                    style: GoogleFonts.poppins(
                      color: kPrimaryColor,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
          onChanged: (value) {
            if (value == 'add_new') {
              _navigateToAddCustomer();
            } else if (value != null) {
              // ✅ CRITICAL FIX: Properly bind the selected customer
              final selectedCust = _customers.firstWhere(
                    (c) => c.id == value,
              );
              setState(() {
                _selectedCustomer = selectedCust;
                _customerNameController.text = selectedCust.name;
                _customerId = selectedCust.id;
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
          Icon(LucideIcons.clipboard, size: 64, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            'No items added yet',
            style: GoogleFonts.poppins(fontSize: 18, color: Colors.grey[600]),
          ),
          SizedBox(height: 8),
          Text(
            'Tap "Add Item" to get started',
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500]),
          ),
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
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.description,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${item.quantity} × \$${item.unitPrice.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${item.total.toStringAsFixed(2)}',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: kPrimaryColor,
                    ),
                  ),
                  SizedBox(height: 4),
                  GestureDetector(
                    onTap: () => setState(() => _items.removeAt(index)),
                    child: Container(
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(
                        LucideIcons.trash2,
                        size: 16,
                        color: Colors.red,
                      ),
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
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Add New Item',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 20),
                  TextFormField(
                    controller: descController,
                    decoration: InputDecoration(
                      labelText: 'Item Description',
                      prefixIcon: Icon(
                        LucideIcons.package,
                        color: kPrimaryColor,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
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
                            prefixIcon: Icon(
                              LucideIcons.hash,
                              color: kPrimaryColor,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey[50],
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: priceController,
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Price',
                            prefixIcon: Icon(
                              LucideIcons.dollarSign,
                              color: kPrimaryColor,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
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
                        if (descController.text.isEmpty ||
                            qtyController.text.isEmpty ||
                            priceController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Please fill all fields')),
                          );
                          return;
                        }

                        try {
                          final qty = double.parse(qtyController.text);
                          final price = double.parse(priceController.text);

                          if (qty <= 0 || price <= 0) {
                            throw Exception('Values must be positive');
                          }

                          final newItem = EstimateItem(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            description: descController.text,
                            quantity: qty,
                            unit: 'pcs',
                            unitPrice: price,
                          );

                          setState(() {
                            _items.add(newItem);
                          });

                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Item added successfully'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Please enter valid numbers'),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Add Item',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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
}