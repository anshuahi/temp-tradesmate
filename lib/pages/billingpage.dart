import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tradesmate_flutter/models/invoice.dart';
import 'package:tradesmate_flutter/api-integration/get-all-estimate.dart';
import 'package:tradesmate_flutter/api-integration/get-all-invoice.dart';
import 'package:tradesmate_flutter/pages/estimate.dart';
import 'package:tradesmate_flutter/service/user_service.dart';
import 'package:tradesmate_flutter/components/estimate_pdf_generator.dart';
import 'package:tradesmate_flutter/models/estimate.dart';
import 'package:tradesmate_flutter/pages/invoice.dart';
import '../components/invoice_pdf_generator.dart';

class BillingPage extends StatefulWidget {
  const BillingPage({Key? key}) : super(key: key);

  @override
  _BillingPageState createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  bool isInvoiceSelected = true;
  bool isGridView = false;
  final _scrollController = ScrollController();
  bool _isLoading = true;
  String _currentFilter = 'all';

  // Data
  List<Invoice> invoiceData = [];
  List<Estimate> estimateData = [];
  List<dynamic> filteredData = [];

  // Colors
  final primaryColor = Color(0xFF4F46E5);
  final secondaryColor = Color(0xFF7C3AED);
  final successColor = Color(0xFF10B981);
  final warningColor = Color(0xFFF59E0B);
  final dangerColor = Color(0xFFEF4444);

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final agentId = UserService().user?.agent_id ?? "";
      if (agentId.isEmpty) throw Exception('Agent ID not found');

      final invoices = await getAllInvoices(agentId);
      final estimates = await getAllEstimates(agentId);

      setState(() {
        invoiceData = invoices;
        estimateData = estimates;
        _applyFilter();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading data: ${e.toString()}'),
          backgroundColor: dangerColor,
        ),
      );
    }
  }

  void _applyFilter() {
    final data = isInvoiceSelected ? invoiceData : estimateData;

    setState(() {
      filteredData = data.where((item) {
        if (_currentFilter == 'all') return true;

        final status = item.status?.toLowerCase() ?? '';
        final date = isInvoiceSelected
            ? (item as Invoice).invoiceDate
            : (item as Estimate).estimateDate;
        final now = DateTime.now();

        switch (_currentFilter) {
          case 'this_month':
            return date.month == now.month && date.year == now.year;
          case 'last_month':
            final lastMonth = now.month == 1
                ? DateTime(now.year - 1, 12)
                : DateTime(now.year, now.month - 1);
            return date.month == lastMonth.month && date.year == lastMonth.year;
          case 'pending':
            return status.contains('pending');
          case 'paid':
            return status.contains('paid');
          case 'overdue':
            return status.contains('overdue');
          default:
            return true;
        }
      }).toList();
    });
  }

  void _viewPDF(dynamic item) async {
    try {
      if (isInvoiceSelected) {
        final pdfGenerator = InvoicePdfGenerator(
          customerName: item.customerName,
          customerEmail: item.customerEmail,
          customerAddress: item.customerAddress,
          invoiceNumber: item.invoiceNumber,
          invoiceDate: item.invoiceDate,
          dueDate: item.dueDate,
          items: item.items,
          notes: item.notes ?? '',
          companyName: item.companyName ?? 'Nice heating and air',
          companyAddress:
              item.companyAddress ?? '123 Business St, Business City, 12345',
          companyPhone: item.companyPhone ?? '(123) 456-7890',
          companyEmail: item.companyEmail ?? 'info@tradesmate.com',
          companyInitials: item.companyInitials ?? 'TM',
        );
        await pdfGenerator.generateAndView();
      } else {
        final estimateItems =
            item.items
                .map(
                  (item) => EstimateItem(
                    description: item.description,
                    quantity: item.quantity,
                    unitPrice: item.unitPrice,
                    id: '',
                    unit: '',
                  ),
                )
                .toList();

        final pdfGenerator = EstimatePdfGenerator(
          customerName: item.customerName,
          estimateDate: item.estimateDate,
          validUntilDate: item.validUntilDate,
          jobType: item.jobType ?? 'General Service',
          jobDescription: item.jobDescription ?? '',
          items: estimateItems,
          notes: item.notes ?? '',
          taxRate: 0.1,
          companyName: item.companyName ?? 'Nice heating and air',
          companyAddress:
              item.companyAddress ?? '123 Business St, Business City, 12345',
          companyPhone: item.companyPhone ?? '(123) 456-7890',
          companyEmail: item.companyEmail ?? 'info@tradesmate.com',
          estimateId: 'EST-${item.estimateId}',
        );
        await pdfGenerator.generateAndView();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${isInvoiceSelected ? 'Invoice' : 'Estimate'} opened'),
          backgroundColor: successColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: dangerColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return warningColor;
      case 'approved':
      case 'accepted':
      case 'paid':
        return successColor;
      case 'draft':
        return Colors.grey;
      case 'due':
        return warningColor;
      case 'overdue':
        return dangerColor;
      case 'rejected':
      case 'cancelled':
        return dangerColor;
      default:
        return Colors.black;
    }
  }

  Color _getStatusBackgroundColor(String status) {
    return _getStatusColor(status).withOpacity(0.1);
  }

  Widget _buildStatusIndicator(String status) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusBackgroundColor(status),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: GoogleFonts.poppins(
          color: _getStatusColor(status),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildListCard(dynamic item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final itemId =
        isInvoiceSelected
            ? '#INV-${item.invoiceNumber}'
            : '#EST-${item.estimateId ?? "N/A"}';
    final formattedDate = DateFormat(
      'dd MMM, yyyy',
    ).format(isInvoiceSelected ? item.dueDate : item.validUntilDate);
    final daysAgo =
        DateTime.now()
            .difference(isInvoiceSelected ? item.dueDate : item.validUntilDate)
            .inDays;
    final amount = isInvoiceSelected ? item.total : item.total;
    final logoLetter =
        item.customerName.isNotEmpty ? item.customerName[0].toUpperCase() : '?';

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      color: isDark ? Color(0xFF1E1E2E) : Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _viewPDF(item),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryColor, secondaryColor],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        logoLetter,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.customerName,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: isDark ? Colors.white : Color(0xFF1E293B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2),
                        Text(
                          itemId,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: isDark ? Colors.white70 : Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusIndicator(item.status),
                ],
              ),
              SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AMOUNT',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: isDark ? Colors.white60 : Color(0xFF64748B),
                          letterSpacing: 1,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '\$${NumberFormat('#,##0.00').format(amount)}',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: secondaryColor,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        isInvoiceSelected ? 'DUE DATE' : 'VALID UNTIL',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: isDark ? Colors.white60 : Color(0xFF64748B),
                          letterSpacing: 1,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        formattedDate,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Color(0xFF1E293B),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        daysAgo == 0
                            ? 'Today'
                            : daysAgo < 0
                            ? '${-daysAgo} days ahead'
                            : '$daysAgo days ago',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color:
                              daysAgo > 30 &&
                                      (isInvoiceSelected
                                          ? item.status.toLowerCase() != 'paid'
                                          : item.status.toLowerCase() !=
                                              'approved')
                                  ? dangerColor
                                  : isDark
                                  ? Colors.white60
                                  : Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryColor,
                        side: BorderSide(color: primaryColor.withOpacity(0.3)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 8),
                      ),
                      onPressed: () => _viewPDF(item),
                      child: Text(
                        'View',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 8),
                        elevation: 0,
                      ),
                      onPressed: () => _downloadPDF(item),
                      child: Text(
                        'Download',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridCard(dynamic item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final itemId =
        isInvoiceSelected
            ? '#INV-${item.invoiceNumber}'
            : '#EST-${item.estimateId ?? "N/A"}';
    final formattedDate = DateFormat(
      'dd MMM',
    ).format(isInvoiceSelected ? item.dueDate : item.validUntilDate);
    final amount = isInvoiceSelected ? item.total : item.total;
    final logoLetter =
        item.customerName.isNotEmpty ? item.customerName[0].toUpperCase() : '?';

    return Card(
      margin: EdgeInsets.all(4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      color: isDark ? Color(0xFF1E1E2E) : Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _viewPDF(item),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryColor, secondaryColor],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        logoLetter,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.customerName,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: isDark ? Colors.white : Color(0xFF1E293B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Text(
                itemId,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: isDark ? Colors.white70 : Color(0xFF64748B),
                ),
              ),
              SizedBox(height: 4),
              Text(
                '\$${NumberFormat('#,##0.00').format(amount)}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: secondaryColor,
                ),
              ),
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formattedDate,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: isDark ? Colors.white60 : Color(0xFF64748B),
                    ),
                  ),
                  _buildStatusIndicator(item.status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _downloadPDF(dynamic item) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return Dialog(
            backgroundColor: Theme.of(context).cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Generating PDF...',
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                ],
              ),
            ),
          );
        },
      );

      if (isInvoiceSelected) {
        final pdfGenerator = InvoicePdfGenerator(
          customerName: item.customerName,
          customerEmail: item.customerEmail ?? '',
          customerAddress: item.customerAddress ?? '',
          invoiceNumber: item.invoiceNumber,
          invoiceDate: item.invoiceDate,
          dueDate: item.dueDate,
          items: item.items,
          notes: item.notes ?? '',
          companyName: item.companyName ?? 'Nice heating and air',
          companyAddress:
              item.companyAddress ?? '123 Business St, Business City, 12345',
          companyPhone: item.companyPhone ?? '(123) 456-7890',
          companyEmail: item.companyEmail ?? 'info@tradesmate.com',
          companyInitials: item.companyInitials ?? 'TM',
          companyLogo: 'assets/images/logo.jpg',
        );
        await pdfGenerator.generateInvoicePdf();
      } else {
        final estimateItems =
            item.items
                .map(
                  (item) => EstimateItem(
                    description: item.description,
                    quantity: item.quantity,
                    unitPrice: item.unitPrice,
                    id: '',
                    unit: '',
                  ),
                )
                .toList();

        final pdfGenerator = EstimatePdfGenerator(
          customerName: item.customerName,
          estimateDate: item.estimateDate,
          validUntilDate: item.validUntilDate,
          jobType: item.jobType ?? 'General Service',
          jobDescription: item.jobDescription ?? '',
          items: estimateItems,
          notes: item.notes ?? '',
          taxRate: 0.1,
          companyName: item.companyName ?? 'Nice heating and air',
          companyAddress:
              item.companyAddress ?? '123 Business St, Business City, 12345',
          companyPhone: item.companyPhone ?? '(123) 456-7890',
          companyEmail: item.companyEmail ?? 'info@tradesmate.com',
          estimateId: 'EST-${item.estimateId}',
          companyLogo: 'assets/images/logo.jpg',
        );
        await pdfGenerator.generateEstimatePdf();
      }

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${isInvoiceSelected ? 'Invoice' : 'Estimate'} downloaded',
            style: GoogleFonts.poppins(fontSize: 14),
          ),
          backgroundColor: successColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error downloading ${isInvoiceSelected ? 'invoice' : 'estimate'}: ${e.toString()}',
            style: GoogleFonts.poppins(fontSize: 14),
          ),
          backgroundColor: dangerColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: isDark ? Color(0xFF121212) : Color(0xFFF7F9FC),
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: primaryColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Text(
                        'Billing',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.search, color: Colors.white),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Track all your invoices and estimates',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),

            // Main Content
            Expanded(
              child:
                  _isLoading
                      ? Center(
                        child: CircularProgressIndicator(color: primaryColor),
                      )
                      : RefreshIndicator(
                        onRefresh: _fetchData,
                        color: primaryColor,
                        child: ListView(
                          padding: EdgeInsets.all(16),
                          children: [
                            // Tabs and View Toggle
                            Row(
                              children: [
                                Expanded(
                                  child: SegmentedButton(
                                    segments: [
                                      ButtonSegment(
                                        value: true,
                                        label: Text(
                                          'Invoices',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      ButtonSegment(
                                        value: false,
                                        label: Text(
                                          'Estimates',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                    selected: {isInvoiceSelected},
                                    onSelectionChanged: (
                                      Set<bool> newSelection,
                                    ) {
                                      setState(() {
                                        isInvoiceSelected = newSelection.first;
                                        _applyFilter();
                                      });
                                    },
                                    style: ButtonStyle(
                                      backgroundColor:
                                          MaterialStateProperty.resolveWith<
                                            Color
                                          >((states) {
                                            if (states.contains(
                                              MaterialState.selected,
                                            )) {
                                              return primaryColor;
                                            }
                                            return isDark
                                                ? Color(0xFF1E1E2E)
                                                : Colors.white;
                                          }),
                                      foregroundColor:
                                          MaterialStateProperty.resolveWith<
                                            Color
                                          >((states) {
                                            if (states.contains(
                                              MaterialState.selected,
                                            )) {
                                              return Colors.white;
                                            }
                                            return isDark
                                                ? Colors.white70
                                                : Color(0xFF64748B);
                                          }),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8),
                                IconButton(
                                  icon: Icon(
                                    isGridView
                                        ? Icons.view_list
                                        : Icons.grid_view,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      isGridView = !isGridView;
                                    });
                                  },
                                ),
                              ],
                            ),

                            SizedBox(height: 16),

                            // Filter and Count
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${isInvoiceSelected ? 'Invoices' : 'Estimates'} (${filteredData.length})',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        isDark
                                            ? Colors.white
                                            : Color(0xFF1E293B),
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  icon: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color:
                                            isDark
                                                ? Colors.white24
                                                : Colors.black12,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Filter',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                          ),
                                        ),
                                        SizedBox(width: 4),
                                        Icon(Icons.filter_list, size: 16),
                                      ],
                                    ),
                                  ),
                                  onSelected: (String value) {
                                    setState(() {
                                      _currentFilter = value;
                                      _applyFilter();
                                    });
                                  },
                                  itemBuilder:
                                      (BuildContext context) =>
                                          <PopupMenuEntry<String>>[
                                            PopupMenuItem<String>(
                                              value: 'all',
                                              child: Text(
                                                'All',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            PopupMenuItem<String>(
                                              value: 'this_month',
                                              child: Text(
                                                'This Month',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            PopupMenuItem<String>(
                                              value: 'last_month',
                                              child: Text(
                                                'Last Month',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            PopupMenuItem<String>(
                                              value: 'pending',
                                              child: Text(
                                                'Pending',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            PopupMenuItem<String>(
                                              value: 'paid',
                                              child: Text(
                                                'Paid',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            PopupMenuItem<String>(
                                              value: 'overdue',
                                              child: Text(
                                                'Overdue',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ],
                                ),
                              ],
                            ),

                            SizedBox(height: 12),

                            // Empty State
                            if (filteredData.isEmpty)
                              Center(
                                child: Column(
                                  children: [
                                    SizedBox(height: 40),
                                    Icon(
                                      isInvoiceSelected
                                          ? Icons.receipt_outlined
                                          : Icons.description_outlined,
                                      size: 48,
                                      color:
                                          isDark
                                              ? Colors.white38
                                              : Colors.grey.shade400,
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      'No ${isInvoiceSelected ? 'invoices' : 'estimates'} found',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            isDark
                                                ? Colors.white70
                                                : Colors.grey.shade700,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      _currentFilter == 'all'
                                          ? 'Create your first ${isInvoiceSelected ? 'invoice' : 'estimate'}'
                                          : 'No items match this filter',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color:
                                            isDark
                                                ? Colors.white38
                                                : Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            // Content
                            if (filteredData.isNotEmpty)
                              isGridView
                                  ? GridView.builder(
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: isTablet ? 3 : 2,
                                          childAspectRatio: 1,
                                          crossAxisSpacing: 8,
                                          mainAxisSpacing: 8,
                                        ),
                                    itemCount: filteredData.length,
                                    itemBuilder:
                                        (context, index) =>
                                            _buildGridCard(filteredData[index]),
                                  )
                                  : ListView.builder(
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    itemCount: filteredData.length,
                                    itemBuilder:
                                        (context, index) =>
                                            _buildListCard(filteredData[index]),
                                  ),

                            SizedBox(height: 80 + bottomPadding),
                          ],
                        ),
                      ),
            ),
          ],
        ),
      ),

      // Floating Action Button
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryColor,
        onPressed: () {
          if (isInvoiceSelected) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => InvoicePage()),
            ).then((_) => _fetchData());
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => EstimatePage()),
            ).then((_) => _fetchData());
          }
        },
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

extension on Object {
  get status => null;
}
