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

  // Keep all existing backend methods unchanged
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

  void _navigateToAddCustomer() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => AddCustomerPage(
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
      String agentId = UserService().user?.agent_id ?? "";
      if (agentId.isEmpty) {
        throw Exception("Agent ID not found");
      }

      final estimate = Estimate(
        estimateDate: _estimateDate,
        validUntilDate: _validUntilDate,
        customerName: _customerNameController.text,
        customerId: _selectedCustomer?.id,
        jobType: _jobTypeController.text,
        jobDescription: _descriptionController.text,
        items: _items,
        notes: _notesController.text,
        companyName: 'TradesMate',
        companyAddress: '123 Business St, Business City, 12345',
        companyPhone: '(123) 456-7890',
        companyEmail: 'info@tradesmate.com',
        companyLogo: 'assets/images/logo.jpg',
        agentId: agentId,
      );

      final result = await addEstimate(estimate);

      Navigator.of(context).pop();

      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Estimate saved successfully',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(true);
      } else {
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
      Navigator.of(context).pop();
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

    try {
      final pdfGenerator = EstimatePdfGenerator(
        customerName: _customerNameController.text,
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
    // Keep header visually similar but allow flexibility:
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
              // Header area (constrained but not rigid)
              // Increased container height for customer selection and added bigger gap between customer field and job type

              ConstrainedBox(
                constraints: BoxConstraints(minHeight: headerMinHeight + 40, maxHeight: headerMinHeight + 60),
                child: Container(
                  color: Colors.white,
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Customer selection with fixed larger height
                      SizedBox(
                        height: 70, // increased height for customer box
                        child: _buildSimpleCustomerField(),
                      ),

                      // Increased space between customer field and job type
                      SizedBox(height: 20),

                      // Job type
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

              // Items header (fixed height but small)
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

              // Items list (flexible, will expand to available space)
              Expanded(
                child: Container(
                  color: Colors.transparent,
                  child:
                      _items.isEmpty ? _buildEmptyState() : _buildItemsList(),
                ),
              ),

              // Bottom action bar inside SafeArea so it never overlaps system UI or keyboard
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
      child:
          _isLoadingCustomers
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
                  _selectedCustomer!.name,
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
                  onPressed: () => setState(() => _selectedCustomer = null),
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
                      setState(() {
                        _selectedCustomer = _customers.firstWhere(
                          (c) => c.id == value,
                        );
                        _customerNameController.text = _selectedCustomer!.name;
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
          // ensures content scrolls when keyboard is open
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Container(
              // height is flexible because of SingleChildScrollView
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
                  // Handle bar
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

                  // Description field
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

                  // Quantity and Price row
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

                  // Add button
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
                            id:
                                DateTime.now().millisecondsSinceEpoch
                                    .toString(),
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
