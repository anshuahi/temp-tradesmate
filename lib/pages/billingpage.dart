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
  final _scrollController = ScrollController();

  // Added loading state
  bool _isLoading = true;

  // Real data from API
  List<Invoice> invoiceData = [];
  List<Estimate> estimateData = [];

  // Gradient colors matching the Dashboard theme
  final primaryGradient = LinearGradient(
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)], // Purple-indigo gradient
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Accent color for highlights
  final accentColor = Color(0xFFFFA726);

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  // Method to fetch data from API
  Future<void> _fetchData() async {
    try {
      setState(() {
        _isLoading = true;
      });

      // Get current user agent ID from UserService
      final agentId = UserService().user?.agent_id ?? "";

      if (agentId.isEmpty) {
        throw Exception('Agent ID not found');
      }

      // Fetch data in parallel
      final invoicesFuture = getAllInvoices(agentId);
      final estimatesFuture = getAllEstimates(agentId);

      // Wait for both API calls to complete
      final invoices = await invoicesFuture;
      final estimates = await estimatesFuture;

      setState(() {
        invoiceData = invoices;
        estimateData = estimates;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading data: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _viewInvoicePDF(Invoice invoice) async {
    try {
      // Create PDF generator with invoice details
      final pdfGenerator = InvoicePdfGenerator(
        customerName: invoice.customerName,
        customerEmail: invoice.customerEmail,
        customerAddress: invoice.customerAddress,
        invoiceNumber: invoice.invoiceNumber,
        invoiceDate: invoice.invoiceDate,
        dueDate: invoice.dueDate,
        items: invoice.items,
        notes: invoice.notes ?? '',
        companyName: invoice.companyName ?? 'Nice heating and air',
        companyAddress: invoice.companyAddress ?? '123 Business St, Business City, 12345',
        companyPhone: invoice.companyPhone ?? '(123) 456-7890',
        companyEmail: invoice.companyEmail ?? 'info@tradesmate.com',
        companyInitials: invoice.companyInitials ?? 'TM',
      );

      // Open PDF for viewing
      await pdfGenerator.generateAndView();

      // Show success snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invoice opened for viewing'),
          backgroundColor: Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error viewing invoice: ${e.toString()}'),
          backgroundColor: Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _downloadInvoicePDF(Invoice invoice) async {
    try {
      // Show loading indicator with the same style as _saveEstimate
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
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(primaryGradient.colors.first),
                  ),
                  const SizedBox(width: 20),
                  Text(
                    'Generating invoice PDF...',
                    style: GoogleFonts.poppins(),
                  ),
                ],
              ),
            ),
          );
        },
      );

      // Create PDF generator with invoice details
      final pdfGenerator = InvoicePdfGenerator(
        customerName: invoice.customerName,
        customerEmail: invoice.customerEmail ?? '',
        customerAddress: invoice.customerAddress ?? '',
        invoiceNumber: invoice.invoiceNumber,
        invoiceDate: invoice.invoiceDate,
        dueDate: invoice.dueDate,
        items: invoice.items,
        notes: invoice.notes ?? '',
        companyName: invoice.companyName ?? 'Nice heating and air',
        companyAddress: invoice.companyAddress ?? '123 Business St, Business City, 12345',
        companyPhone: invoice.companyPhone ?? '(123) 456-7890',
        companyEmail: invoice.companyEmail ?? 'info@tradesmate.com',
        companyInitials: invoice.companyInitials ?? 'TM',
        companyLogo: 'assets/images/logo.jpg',
      );

      // Generate PDF file
      final file = await pdfGenerator.generateInvoicePdf();

      // Close the loading dialog
      Navigator.of(context).pop();

      // Show success snackbar with the same style as _saveEstimate
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Invoice downloaded successfully',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      // Close the loading dialog
      Navigator.of(context).pop();

      // Show error message with the same style as _saveEstimate
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error downloading invoice: ${e.toString()}',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }
  void _viewEstimatePDF(Estimate estimate) async {
    try {
      // Create a list of EstimateItem objects from the estimate items
      List<EstimateItem> estimateItems = estimate.items.map((item) =>
          EstimateItem(
            description: item.description,
            quantity: item.quantity,
            unitPrice: item.unitPrice,
            id: '',
            unit: '',
          )
      ).toList();

      // Create PDF generator with estimate details
      final pdfGenerator = EstimatePdfGenerator(
        customerName: estimate.customerName,
        estimateDate: estimate.estimateDate,
        validUntilDate: estimate.validUntilDate,
        jobType: estimate.jobType ?? 'General Service',
        jobDescription: estimate.jobDescription ?? '',
        items: estimateItems,
        notes: estimate.notes ?? '',
        taxRate: 0.1, // Default 10% tax
        companyName: estimate.companyName ?? 'Nice heating and air',
        companyAddress: estimate.companyAddress ?? '123 Business St, Business City, 12345',
        companyPhone: estimate.companyPhone ?? '(123) 456-7890',
        companyEmail: estimate.companyEmail ?? 'info@tradesmate.com',
        // companyInitials: estimate.companyInitials ?? 'TM',
        estimateId: 'EST-${estimate.estimateId}',
      );

      // Open PDF for viewing
      await pdfGenerator.generateAndView();

      // Show success snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Estimate opened for viewing'),
          backgroundColor: Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error viewing estimate: ${e.toString()}'),
          backgroundColor: Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _downloadEstimatePDF(Estimate estimate) async {
    try {
      // Show loading indicator with the same style as _saveEstimate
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
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(primaryGradient.colors.first),
                  ),
                  const SizedBox(width: 20),
                  Text(
                    'Generating estimate PDF...',
                    style: GoogleFonts.poppins(),
                  ),
                ],
              ),
            ),
          );
        },
      );

      // Create a list of EstimateItem objects from the estimate items
      List<EstimateItem> estimateItems = estimate.items.map((item) =>
          EstimateItem(
            description: item.description,
            quantity: item.quantity,
            unitPrice: item.unitPrice,
            id: '',
            unit: '',
          )
      ).toList();

      // Create PDF generator with estimate details
      final pdfGenerator = EstimatePdfGenerator(
        customerName: estimate.customerName,
        estimateDate: estimate.estimateDate,
        validUntilDate: estimate.validUntilDate,
        jobType: estimate.jobType ?? 'General Service',
        jobDescription: estimate.jobDescription ?? '',
        items: estimateItems,
        notes: estimate.notes ?? '',
        taxRate: 0.1, // Default 10% tax
        companyName: estimate.companyName ?? 'Nice heating and air',
        companyAddress: estimate.companyAddress ?? '123 Business St, Business City, 12345',
        companyPhone: estimate.companyPhone ?? '(123) 456-7890',
        companyEmail: estimate.companyEmail ?? 'info@tradesmate.com',
        // companyInitials: estimate.companyInitials ?? 'TM',
        estimateId: 'EST-${estimate.estimateId}',
        companyLogo: 'assets/images/logo.jpg',
      );

      // Generate PDF file
      final file = await pdfGenerator.generateEstimatePdf();

      // Close the loading dialog
      Navigator.of(context).pop();

      // Show success snackbar with the same style as _saveEstimate
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Estimate downloaded successfully',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      // Close the loading dialog
      Navigator.of(context).pop();

      // Show error message with the same style as _saveEstimate
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error downloading estimate: ${e.toString()}',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Color(0xFFF59E0B); // Amber (matches dashboard)
      case 'approved':
      case 'accepted':
        return Color(0xFF10B981); // Green (matches dashboard)
      case 'draft':
        return Color(0xFF64748B); // Slate (matches dashboard)
      case 'paid':
        return Color(0xFF10B981); // Green (matches dashboard)
      case 'due':
        return Color(0xFFF59E0B); // Amber (matches dashboard)
      case 'overdue':
        return Color(0xFFEF4444); // Red (matches dashboard)
      case 'rejected':
      case 'cancelled':
        return Color(0xFFEF4444); // Red (matches dashboard)
      default:
        return Colors.black;
    }
  }

  Color _getStatusBackgroundColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'due':
        return Color(0xFFF59E0B).withOpacity(0.1); // Light amber
      case 'approved':
      case 'accepted':
      case 'paid':
        return Color(0xFF10B981).withOpacity(0.1); // Light green
      case 'draft':
        return Color(0xFF64748B).withOpacity(0.1); // Light slate
      case 'overdue':
      case 'rejected':
      case 'cancelled':
        return Color(0xFFEF4444).withOpacity(0.1); // Light red
      default:
        return Colors.black12;
    }
  }



  Widget _buildStatusIndicator(String status) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getStatusBackgroundColor(status),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status,
        style: GoogleFonts.poppins(
          color: _getStatusColor(status),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildInvoiceCard(dynamic item, String type) {
    final isInvoice = type == 'Invoices';
    final itemId = isInvoice ? '#INV-${item.invoiceNumber}' : '#EST-${item.estimateId ?? "N/A"}';
    final formattedDate = DateFormat('dd MMM, yyyy').format(isInvoice ? item.dueDate : item.validUntilDate);
    final daysAgo = DateTime.now().difference(isInvoice ? item.dueDate : item.validUntilDate).inDays;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Get the amount
    final amount = isInvoice ? item.total : item.total;

    // Get the first letter of customer name for logo
    final logoLetter = item.customerName.isNotEmpty ? item.customerName[0].toUpperCase() : '?';

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF2A2D3E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: Offset(0, 5),
            spreadRadius: 1,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(20),
          splashColor: primaryGradient.colors.first.withOpacity(0.1),
          highlightColor: primaryGradient.colors.first.withOpacity(0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Card Header with customer logo and status
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: isDark ? Color(0xFF2A2D3E) : Colors.white,
                ),
                child: Row(
                  children: [
                    // Company Logo Circle
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: primaryGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(
                          logoLetter,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    // Company name and invoice number
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.customerName,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: isDark ? Colors.white : Color(0xFF1E293B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4),
                          Text(
                            itemId,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: isDark ? Colors.white70 : Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildStatusIndicator(item.status),
                  ],
                ),
              ),

              // Divider
              Divider(height: 1, thickness: 1, color: isDark ? Colors.white10 : Color(0xFFF1F5F9)),

              // Card Body with amount and date
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Amount section
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AMOUNT',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: isDark ? Colors.white60 : Color(0xFF64748B),
                              letterSpacing: 1,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            '\$${NumberFormat('#,##0.00').format(amount)}',
                            style: GoogleFonts.poppins(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: primaryGradient.colors.last,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Date section
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          isInvoice ? 'DUE DATE' : 'VALID UNTIL',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: isDark ? Colors.white60 : Color(0xFF64748B),
                            letterSpacing: 1,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          formattedDate,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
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
                            fontSize: 12,
                            color: daysAgo > 30 && (isInvoice ? item.status.toLowerCase() != 'paid' : item.status.toLowerCase() != 'approved')
                                ? Color(0xFFEF4444)
                                : isDark ? Colors.white60 : Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Card Footer with actions
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? Color(0xFF1E1E2E) : Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryGradient.colors.first,
                        side: BorderSide(color: primaryGradient.colors.first.withOpacity(0.3)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      icon: Icon(Icons.remove_red_eye_outlined, size: 16),
                      label: Text(
                        'View',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      onPressed: () {
                        if (isInvoice) {
                          _viewInvoicePDF(item);
                        } else {
                          _viewEstimatePDF(item);
                        }
                      },
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: primaryGradient.colors.first,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      icon: Icon(Icons.file_download_outlined, size: 16),
                      label: Text(
                        'Download',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      onPressed: () {
                        if (isInvoice) {
                          _downloadInvoicePDF(item);
                        } else {
                          _downloadEstimatePDF(item);
                        }
                      },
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
  Widget _buildSummaryCard(String title, String amount, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF2A2D3E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : Color(0xFF1E293B),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            amount,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Calculate summary values for invoices
    final totalInvoicesAmount = invoiceData.fold(0.0, (sum, item) => sum + item.total);
    final overdueAmount = invoiceData.where((e) => e.status.toLowerCase() == 'overdue').fold(0.0, (sum, item) => sum + item.total);
    final paidThisMonth = invoiceData
        .where((e) => e.status.toLowerCase() == 'paid' && e.invoiceDate.month == DateTime.now().month)
        .fold(0.0, (sum, item) => sum + item.total);

    return Scaffold(
      backgroundColor: isDark ? Color(0xFF121212) : Color(0xFFF7F9FC),
      body: SafeArea(
        bottom: false, // Allow content to extend under bottom nav bar
        child: Column(
          children: [
            // App Bar section
            Container(
              height: 100,
              decoration: BoxDecoration(
                gradient: primaryGradient,
              ),
              child: Stack(
                children: [
                  // Background pattern
                  Positioned(
                    right: -50,
                    top: -20,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -30,
                    bottom: -50,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 30),
                        // Inside the BillingPage's build method, update the app bar section:
// Replace the existing Row in the app bar content with this code:

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                // Back Button
                                Container(
                                  height: 44,
                                  width: 44,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: IconButton(
                                    icon: Icon(Icons.arrow_back, color: Colors.white),
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Billing',
                                  style: GoogleFonts.poppins(
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Container(
                                  height: 44,
                                  width: 44,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: IconButton(
                                    icon: Icon(Icons.search, color: Colors.white),
                                    onPressed: () {},
                                  ),
                                ),
                                SizedBox(width: 12),
                                Stack(
                                  children: [
                                    Container(
                                      height: 44,
                                      width: 44,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: IconButton(
                                        icon: Icon(Icons.notifications_outlined, color: Colors.white),
                                        onPressed: () {},
                                      ),
                                    ),
                                    Positioned(
                                      right: 10,
                                      top: 10,
                                      child: Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: Color(0xFFFFA726),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: primaryGradient.colors.first,
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Track all your invoices and estimates in one place',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.8),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Main scrollable content
            Expanded(
              child: _isLoading
                  ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(primaryGradient.colors.first),
                ),
              )
                  : RefreshIndicator(
                onRefresh: _fetchData,
                color: primaryGradient.colors.first,
                child: ListView(
                  controller: _scrollController,
                  physics: BouncingScrollPhysics(),
                  padding: EdgeInsets.zero,
                  children: [
                    // Main content with rounded corners
                    Transform.translate(
                      offset: Offset(0, -20),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isDark ? Color(0xFF121212) : Color(0xFFF7F9FC),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(30),
                            topRight: Radius.circular(30),
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Summary Cards
                            if (isTablet)
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildSummaryCard(
                                      'Total Invoices',
                                      '\$${NumberFormat('#,##0.00').format(totalInvoicesAmount)}',
                                      Icons.receipt_outlined,
                                      Color(0xFF3B82F6),
                                    ),
                                  ),
                                  SizedBox(width: 16),
                                  Expanded(
                                    child: _buildSummaryCard(
                                      'Overdue',
                                      '\$${NumberFormat('#,##0.00').format(overdueAmount)}',
                                      Icons.warning_amber_outlined,
                                      Color(0xFFEF4444),
                                    ),
                                  ),
                                  SizedBox(width: 16),
                                  Expanded(
                                    child: _buildSummaryCard(
                                      'Paid This Month',
                                      '\$${NumberFormat('#,##0.00').format(paidThisMonth)}',
                                      Icons.check_circle_outline,
                                      Color(0xFF10B981),
                                    ),
                                  ),
                                ],
                              )
                            else
                              Container(
                                height: 120,
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  physics: BouncingScrollPhysics(),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: screenWidth * 0.7,
                                        child: _buildSummaryCard(
                                          'Total Invoices',
                                          '\$${NumberFormat('#,##0.00').format(totalInvoicesAmount)}',
                                          Icons.receipt_outlined,
                                          Color(0xFF3B82F6),
                                        ),
                                      ),
                                      SizedBox(width: 16),
                                      Container(
                                        width: screenWidth * 0.7,
                                        child: _buildSummaryCard(
                                          'Overdue',
                                          '\$${NumberFormat('#,##0.00').format(overdueAmount)}',
                                          Icons.warning_amber_outlined,
                                          Color(0xFFEF4444),
                                        ),
                                      ),
                                      SizedBox(width: 16),
                                      Container(
                                        width: screenWidth * 0.7,
                                        child: _buildSummaryCard(
                                          'Paid This Month',
                                          '\$${NumberFormat('#,##0.00').format(paidThisMonth)}',
                                          Icons.check_circle_outline,
                                          Color(0xFF10B981),
                                        ),
                                      ),
                                      SizedBox(width: 20),
                                    ],
                                  ),
                                ),
                              ),

                            SizedBox(height: 24),

                            // Custom Tab Bar
                            Container(
                              height: 46,
                              decoration: BoxDecoration(
                                color: isDark ? Color(0xFF1E1E2E) : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 10,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          isInvoiceSelected = true;
                                        });
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: isInvoiceSelected ? primaryGradient : null,
                                          borderRadius: BorderRadius.circular(16),
                                          boxShadow: isInvoiceSelected
                                              ? [
                                            BoxShadow(
                                              color: primaryGradient.colors.first.withOpacity(0.3),
                                              blurRadius: 8,
                                              offset: Offset(0, 2),
                                            ),
                                          ]
                                              : null,
                                        ),
                                        child: Center(
                                          child: Text(
                                            'Invoices',
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                              color: isInvoiceSelected ? Colors.white : isDark ? Colors.white60 : Color(0xFF64748B),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          isInvoiceSelected = false;
                                        });
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: !isInvoiceSelected ? primaryGradient : null,
                                          borderRadius: BorderRadius.circular(16),
                                          boxShadow: !isInvoiceSelected
                                              ? [
                                            BoxShadow(
                                              color: primaryGradient.colors.first.withOpacity(0.3),
                                              blurRadius: 8,
                                              offset: Offset(0, 2),
                                            ),
                                          ]
                                              : null,
                                        ),
                                        child: Center(
                                          child: Text(
                                            'Estimates',
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                              color: !isInvoiceSelected ? Colors.white : isDark ? Colors.white60 : Color(0xFF64748B),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 20),

                            // Filter and Count
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      isInvoiceSelected ? 'Invoices' : 'Estimates',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? Colors.white : Color(0xFF1E293B),
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: primaryGradient.colors.first.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        '${isInvoiceSelected ? invoiceData.length : estimateData.length}',
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: primaryGradient.colors.first,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    color: isDark ? Color(0xFF1E1E2E) : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.04),
                                        blurRadius: 8,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: PopupMenuButton(
                                    icon: Icon(
                                      Icons.filter_list_rounded,
                                      color: primaryGradient.colors.first,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    itemBuilder: (context) => [
                                      PopupMenuItem(
                                        child: Text('All'),
                                        value: 'all',
                                      ),
                                      PopupMenuItem(
                                        child: Text('This Month'),
                                        value: 'this_month',
                                      ),
                                      PopupMenuItem(
                                        child: Text('Last Month'),
                                        value: 'last_month',
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 20),

                            // Empty state
                            if ((isInvoiceSelected && invoiceData.isEmpty) || (!isInvoiceSelected && estimateData.isEmpty))
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(height: 20),
                                    Icon(
                                      isInvoiceSelected ? Icons.receipt_outlined : Icons.description_outlined,
                                      color: isDark ? Colors.white38 : Colors.grey.shade400,
                                      size: 70,
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      'No ${isInvoiceSelected ? 'invoices' : 'estimates'} found',
                                      style: GoogleFonts.poppins(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? Colors.white70 : Colors.grey.shade700,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Tap the button below to create a new ${isInvoiceSelected ? 'invoice' : 'estimate'}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: isDark ? Colors.white38 : Colors.grey.shade600,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    SizedBox(height: 30),
                                  ],
                                ),
                              ),

                            // Invoice/Estimate List
                            if ((isInvoiceSelected && invoiceData.isNotEmpty) || (!isInvoiceSelected && estimateData.isNotEmpty))
                              for (int index = 0; index < (isInvoiceSelected ? invoiceData.length : estimateData.length); index++)
                                Padding(
                                  padding: EdgeInsets.only(bottom: 16),
                                  child: _buildInvoiceCard(
                                      isInvoiceSelected ? invoiceData[index] : estimateData[index],
                                      isInvoiceSelected ? 'Invoices' : 'Estimates'
                                  ),
                                ),

                            // Extra space for FAB
                            SizedBox(height: 100 + bottomPadding),
                          ],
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
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: Container(
          decoration: BoxDecoration(
            gradient: primaryGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: primaryGradient.colors.first.withOpacity(0.3),
                blurRadius: 12,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: FloatingActionButton.extended(
            onPressed: () {
              if (isInvoiceSelected) {
                // Navigate to Create Invoice page
                // Assuming you have an InvoicePage similar to EstimatePage
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => InvoicePage(),
                  ),
                ).then((_) {
                  setState(() {
                    // Refresh invoice data after returning
                    _fetchData();
                  });
                });
              } else {
                // Navigate to Create Estimate page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EstimatePage(),
                  ),
                ).then((_) {
                  setState(() {
                    // Refresh estimate data after returning
                    _fetchData();
                  });
                });
              }
            },
            backgroundColor: Colors.transparent,
            elevation: 0,
            highlightElevation: 0,
            isExtended: true,
            icon: Icon(Icons.add, color: Colors.white),
            label: Text(
              isInvoiceSelected ? 'Create Invoice' : 'Create Estimate',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),

    );
  }
}