import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:tradesmate_flutter/pages/estimate.dart'; // Import the EstimatePage for EstimateItem
import 'package:permission_handler/permission_handler.dart';

class EstimatePdfGenerator {
  final String customerName;
  final DateTime estimateDate;
  final DateTime validUntilDate;
  final String jobType;
  final String jobDescription;
  final List<EstimateItem> items;
  final String notes;
  final double taxRate;
  String companyName;
  final String companyAddress;
  final String companyPhone;
  final String companyEmail;
  final String companyLogo;
  final String companyInitials;
  final String estimateId;
  final String technicianName;
  final String jobId;
  final String customerAddress;
  final String customerPhone;
  final String customerEmail;
  final String requestedDate;
  final String estimatedDuration;
  final String systemSize;

  // Document reference for web environment
  late pw.Document _pdf;

  // Define colors
  final PdfColor primaryColor = PdfColor.fromHex('8264E6');
  final PdfColor lightPurple = PdfColor.fromHex('F5F2FF');
  final PdfColor backgroundColor = PdfColor.fromHex('F8F9FC');
  final PdfColor lightGrey = PdfColor.fromHex('F9FAFD');
  final PdfColor borderGrey = PdfColor.fromHex('EEEEEE');
  final PdfColor darkGrey = PdfColor.fromHex('666666');

  EstimatePdfGenerator({
    required this.customerName,
    required this.estimateDate,
    required this.validUntilDate,
    required this.jobType,
    required this.jobDescription,
    required this.items,
    this.notes = '',
    this.taxRate = 0.1, // default 10%
    this.companyName = 'E&A contracting',
    this.companyInitials = 'TM',
    this.companyAddress = '123 Business St, Business City, 12345',
    this.companyPhone = '(123) 456-7890',
    this.companyEmail = 'info@tradesmate.com',
    this.companyLogo = 'assets/images/logo.jpg', // logo path
    this.estimateId = 'Estimate #: EST-1743432693466',
    this.technicianName = 'Tech Name',
    this.jobId = 'JOB-1743432693466',
    this.customerAddress = '',
    this.customerPhone = '',
    this.customerEmail = '',
    this.requestedDate = '',
    this.estimatedDuration = '',
    this.systemSize = '',
  });

  // Request storage permissions for Android
  Future<bool> _requestStoragePermission() async {
    if (kIsWeb) {
      return true; // No permissions needed for web
    }

    if (Platform.isAndroid) {
      print('Requesting storage permission on Android');
      var status = await Permission.storage.status;
      if (!status.isGranted) {
        status = await Permission.storage.request();
        print('Permission status after request: ${status.isGranted}');
        return status.isGranted;
      }
      return true;
    }
    return true; // iOS doesn't need this specific permission
  }

  // Creates the PDF document content - IMPROVED LAYOUT
  Future<pw.Document> _buildPdfDocument() async {
    print('Starting PDF document building');
    final pdf = pw.Document();
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    // load the logo image
    print('Attempting to load logo');
    pw.MemoryImage? logoImage;
    try {
      final logoBytes = await rootBundle.load(companyLogo);
      logoImage = pw.MemoryImage(
        logoBytes.buffer.asUint8List(
          logoBytes.offsetInBytes,
          logoBytes.lengthInBytes,
        ),
      );
      print('Logo loaded successfully');
    } catch (e) {
      print('Failed to load logo: $e');
      // Continue without logo
    }

    // Calculate totals
    print('Calculating estimate totals');
    final subtotal = items.fold<double>(
      0,
      (sum, item) => sum + (item.quantity * item.unitPrice),
    );
    final tax = subtotal * taxRate;
    final total = subtotal + tax;

    // Build font styles
    final baseTextStyle = pw.TextStyle(fontSize: 10, color: PdfColors.black);

    final headingStyle = pw.TextStyle(
      fontSize: 18,
      color: PdfColors.white,
      fontWeight: pw.FontWeight.bold,
    );

    final sectionTitleStyle = pw.TextStyle(
      fontSize: 14,
      color: primaryColor,
      fontWeight: pw.FontWeight.bold,
    );

    // PDF document
    print('Building PDF document');
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(0),
        build:
            (context) => pw.Container(
              height: PdfPageFormat.a4.height,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Header with gradient background - IMPROVED HEIGHT
                  pw.Container(
                    height: 100, // Fixed height for better proportions
                    padding: pw.EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 20,
                    ),
                    decoration: pw.BoxDecoration(
                      gradient: pw.LinearGradient(
                        colors: [primaryColor, PdfColor.fromHex('A08FF0')],
                        begin: pw.Alignment.topLeft,
                        end: pw.Alignment.bottomRight,
                      ),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Row(
                          children: [
                            pw.Container(
                              width: 40,
                              height: 40,
                              decoration: pw.BoxDecoration(
                                color: PdfColors.white,
                                shape: pw.BoxShape.circle,
                              ),
                              child: pw.Center(
                                child: pw.Text(
                                  companyInitials,
                                  style: pw.TextStyle(
                                    color: primaryColor,
                                    fontWeight: pw.FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                            pw.SizedBox(width: 15),
                            pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              mainAxisAlignment: pw.MainAxisAlignment.center,
                              children: [
                                pw.Text(
                                  "E&A contracting",
                                  style: pw.TextStyle(
                                    color: PdfColors.white,
                                    fontSize: 24,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                                pw.Text(
                                  jobType,
                                  style: pw.TextStyle(
                                    color: PdfColors.white,
                                    fontSize: 16,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          mainAxisAlignment: pw.MainAxisAlignment.center,
                          children: [
                            pw.Container(
                              padding: pw.EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 8,
                              ),
                              decoration: pw.BoxDecoration(
                                color: PdfColors.white.withOpacity(0.2),
                                borderRadius: pw.BorderRadius.circular(20),
                              ),
                              child: pw.Text(
                                estimateId,
                                style: pw.TextStyle(
                                  color: PdfColors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            pw.SizedBox(height: 8),
                            pw.Text(
                              'Valid until: ${DateFormat('MMM d, yyyy').format(validUntilDate)}',
                              style: pw.TextStyle(
                                color: PdfColors.white.withOpacity(0.9),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Meta bar - BETTER SPACING
                  pw.Container(
                    padding: pw.EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 12,
                    ),
                    color: lightPurple,
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        _buildMetaItem(
                          'Date:',
                          DateFormat('MM/dd/yyyy').format(estimateDate),
                        ),
                        _buildMetaItem('Technician:', technicianName),
                        _buildMetaItem('Job ID:', jobId),
                      ],
                    ),
                  ),

                  // MAIN CONTENT AREA - EXPANDED TO FILL PAGE
                  pw.Expanded(
                    child: pw.Container(
                      color: PdfColors.white,
                      padding: pw.EdgeInsets.all(30),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          // Contact info and Job details in 2 columns
                          pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              // Left column - Our Info and Client Info
                              pw.Expanded(
                                flex: 4,
                                child: pw.Column(
                                  crossAxisAlignment:
                                      pw.CrossAxisAlignment.start,
                                  children: [
                                    // Company Info
                                    _buildSectionTitle('Our Information'),
                                    pw.SizedBox(height: 10),
                                    _buildInfoBox(
                                      '"E&A contracting"\n$companyAddress\n$companyPhone\n$companyEmail',
                                    ),

                                    pw.SizedBox(height: 20),

                                    // Client Info
                                    _buildSectionTitle('Client Information'),
                                    pw.SizedBox(height: 10),
                                    _buildInfoBox(
                                      '$customerName\n${customerAddress.isNotEmpty ? '$customerAddress\n' : ''}${customerPhone.isNotEmpty ? '$customerPhone\n' : ''}${customerEmail.isNotEmpty ? '$customerEmail' : ''}',
                                    ),

                                    pw.SizedBox(height: 20),

                                    // Job Details
                                    _buildSectionTitle('Job Details'),
                                    pw.SizedBox(height: 10),
                                    pw.Container(
                                      padding: pw.EdgeInsets.all(15),
                                      decoration: pw.BoxDecoration(
                                        color: lightGrey,
                                        borderRadius: pw.BorderRadius.circular(
                                          8,
                                        ),
                                        border: pw.Border.all(
                                          color: borderGrey,
                                        ),
                                      ),
                                      child: pw.Column(
                                        crossAxisAlignment:
                                            pw.CrossAxisAlignment.start,
                                        children: [
                                          pw.Row(
                                            crossAxisAlignment:
                                                pw.CrossAxisAlignment.start,
                                            children: [
                                              // Left column of details
                                              pw.Expanded(
                                                child: pw.Row(
                                                  children: [
                                                    _buildDetailItem(
                                                      'Type',
                                                      jobType,
                                                    ),
                                                    pw.SizedBox(width: 15),
                                                    if (estimatedDuration
                                                        .isNotEmpty)
                                                      _buildDetailItem(
                                                        'Est. Duration',
                                                        estimatedDuration,
                                                      ),
                                                  ],
                                                ),
                                              ),
                                              // Right column of details
                                              pw.Expanded(
                                                child: pw.Row(
                                                  children: [
                                                    if (requestedDate
                                                        .isNotEmpty)
                                                      _buildDetailItem(
                                                        'Req. Date',
                                                        requestedDate,
                                                      ),
                                                    pw.SizedBox(width: 15),
                                                    if (systemSize.isNotEmpty)
                                                      _buildDetailItem(
                                                        'System Size',
                                                        systemSize,
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          pw.SizedBox(height: 15),
                                          // Description text
                                          pw.RichText(
                                            text: pw.TextSpan(
                                              style: baseTextStyle,
                                              children: [
                                                pw.TextSpan(
                                                  text: 'Description: ',
                                                  style: pw.TextStyle(
                                                    fontWeight:
                                                        pw.FontWeight.bold,
                                                  ),
                                                ),
                                                pw.TextSpan(
                                                  text: jobDescription,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              pw.SizedBox(
                                width: 20,
                              ), // Improved spacing between columns
                              // Right column - Itemized Details and Totals
                              pw.Expanded(
                                flex: 6,
                                child: pw.Column(
                                  crossAxisAlignment:
                                      pw.CrossAxisAlignment.start,
                                  children: [
                                    _buildSectionTitle('Itemized Details'),
                                    pw.SizedBox(height: 10),
                                    pw.Container(
                                      decoration: pw.BoxDecoration(
                                        borderRadius: pw.BorderRadius.circular(
                                          8,
                                        ),
                                        color: PdfColors.white,
                                        border: pw.Border.all(
                                          color: borderGrey,
                                        ),
                                      ),
                                      child: pw.Table(
                                        border: pw.TableBorder(
                                          horizontalInside: pw.BorderSide(
                                            color: borderGrey,
                                            width: 1,
                                          ),
                                        ),
                                        columnWidths: {
                                          0: pw.FlexColumnWidth(2),
                                          1: pw.FlexColumnWidth(1),
                                          2: pw.FlexColumnWidth(1),
                                          3: pw.FlexColumnWidth(1),
                                        },
                                        children: [
                                          pw.TableRow(
                                            decoration: pw.BoxDecoration(
                                              color: lightPurple,
                                            ),
                                            children: [
                                              _buildTableHeader('Description'),
                                              _buildTableHeader('Quantity'),
                                              _buildTableHeader('Unit Price'),
                                              _buildTableHeader('Total'),
                                            ],
                                          ),
                                          ...items
                                              .map(
                                                (item) => _buildTableRow(
                                                  item.description,
                                                  item.quantity.toString(),
                                                  currencyFormat.format(
                                                    item.unitPrice,
                                                  ),
                                                  currencyFormat.format(
                                                    item.quantity *
                                                        item.unitPrice,
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                          // Add empty rows if there are few items to fill space
                                          if (items.length < 3)
                                            ...List.generate(
                                              3 - items.length,
                                              (_) => _buildTableRow(
                                                '',
                                                '',
                                                '',
                                                '',
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    pw.SizedBox(height: 20),
                                    // Totals aligned right
                                    pw.Align(
                                      alignment: pw.Alignment.centerRight,
                                      child: pw.Container(
                                        width: 220,
                                        child: pw.Column(
                                          children: [
                                            _buildTotalRow(
                                              'Subtotal:',
                                              currencyFormat.format(subtotal),
                                            ),
                                            _buildTotalRow(
                                              'Tax (${(taxRate * 100).toStringAsFixed(1)}%):',
                                              currencyFormat.format(tax),
                                            ),
                                            pw.Divider(thickness: 1.5),
                                            _buildTotalRow(
                                              'Total:',
                                              currencyFormat.format(total),
                                              isFinal: true,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          // Spacer to push content down
                          pw.Spacer(),

                          // Notes & Disclaimer section - POSITIONS REVERSED
                          pw.Row(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              // Disclaimer box (now first - was second)
                              pw.Expanded(
                                flex: 1,
                                child: pw.Column(
                                  crossAxisAlignment:
                                      pw.CrossAxisAlignment.start,
                                  children: [
                                    _buildSectionTitle('Disclaimer'),
                                    pw.SizedBox(height: 10),
                                    pw.Container(
                                      padding: pw.EdgeInsets.all(15),
                                      decoration: pw.BoxDecoration(
                                        color: lightGrey,
                                        borderRadius: pw.BorderRadius.circular(
                                          8,
                                        ),
                                        border: pw.Border.all(
                                          color: borderGrey,
                                        ),
                                      ),
                                      child: pw.Column(
                                        crossAxisAlignment:
                                            pw.CrossAxisAlignment.start,
                                        children: [
                                          pw.Text(
                                            'Estimate Disclaimer:',
                                            style: pw.TextStyle(
                                              fontWeight: pw.FontWeight.bold,
                                              fontSize: 10,
                                            ),
                                          ),
                                          pw.SizedBox(height: 5),
                                          pw.Text(
                                            'This estimate is valid for 30 days from the date issued. Prices may vary based on actual time and materials required. Final invoice may differ from this estimate.',
                                            style: pw.TextStyle(
                                              fontSize: 10,
                                              lineSpacing: 1.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              pw.SizedBox(width: 20), // Improved spacing
                              // Notes section (now second - was first)
                              if (notes.isNotEmpty)
                                pw.Expanded(
                                  flex: 1,
                                  child: pw.Column(
                                    crossAxisAlignment:
                                        pw.CrossAxisAlignment.start,
                                    children: [
                                      _buildSectionTitle('Notes & Terms'),
                                      pw.SizedBox(height: 10),
                                      pw.Container(
                                        padding: pw.EdgeInsets.all(15),
                                        decoration: pw.BoxDecoration(
                                          color: lightGrey,
                                          borderRadius: pw
                                              .BorderRadius.circular(8),
                                          border: pw.Border.all(
                                            color: borderGrey,
                                          ),
                                        ),
                                        child: pw.Text(
                                          notes,
                                          style: pw.TextStyle(
                                            fontSize: 10,
                                            lineSpacing: 1.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),

                          pw.SizedBox(height: 20), // Better spacing
                          // Signature section
                          pw.Container(
                            padding: pw.EdgeInsets.only(top: 15),
                            decoration: pw.BoxDecoration(
                              border: pw.Border(
                                top: pw.BorderSide(color: borderGrey, width: 1),
                              ),
                            ),
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(
                                  'By signing below, you accept this estimate and authorize $companyName to proceed with the work as specified.',
                                  style: pw.TextStyle(fontSize: 10),
                                ),
                                pw.SizedBox(height: 15),
                                pw.Row(
                                  children: [
                                    pw.Expanded(
                                      child: pw.Column(
                                        crossAxisAlignment:
                                            pw.CrossAxisAlignment.start,
                                        children: [
                                          pw.Divider(color: borderGrey),
                                          pw.SizedBox(height: 4),
                                          pw.Text(
                                            'Client Signature',
                                            style: pw.TextStyle(
                                              color: darkGrey,
                                              fontSize: 9,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    pw.SizedBox(width: 30),
                                    pw.Expanded(
                                      child: pw.Column(
                                        crossAxisAlignment:
                                            pw.CrossAxisAlignment.start,
                                        children: [
                                          pw.Divider(color: borderGrey),
                                          pw.SizedBox(height: 4),
                                          pw.Text(
                                            'Date',
                                            style: pw.TextStyle(
                                              color: darkGrey,
                                              fontSize: 9,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Footer
                  pw.Container(
                    padding: pw.EdgeInsets.all(15),
                    color: lightGrey,
                    child: pw.Text(
                      'Thank you for your business!',
                      style: pw.TextStyle(
                        fontStyle: pw.FontStyle.italic,
                        color: darkGrey,
                        fontSize: 10,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
      ),
    );

    return pdf;
  }

  // IMPROVED helper methods with better spacing
  pw.Widget _buildMetaItem(String label, String value) {
    return pw.Row(
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            color: primaryColor,
            fontSize: 11,
          ),
        ),
        pw.SizedBox(width: 5),
        pw.Text(value, style: pw.TextStyle(fontSize: 11)),
      ],
    );
  }

  pw.Widget _buildSectionTitle(String title) {
    return pw.Row(
      children: [
        pw.Container(
          width: 4,
          height: 18,
          decoration: pw.BoxDecoration(
            color: primaryColor,
            borderRadius: pw.BorderRadius.circular(2),
          ),
        ),
        pw.SizedBox(width: 8),
        pw.Text(
          title,
          style: pw.TextStyle(
            color: primaryColor,
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }

  pw.Widget _buildInfoBox(String content) {
    return pw.Container(
      width: double.infinity,
      padding: pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        color: lightGrey,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: borderGrey),
      ),
      child: pw.Text(
        content,
        style: pw.TextStyle(fontSize: 10, lineSpacing: 1.5),
      ),
    );
  }

  pw.Widget _buildDetailItem(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label.toUpperCase(),
          style: pw.TextStyle(fontSize: 8, color: darkGrey, letterSpacing: 0.5),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          value,
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
        ),
      ],
    );
  }

  pw.Widget _buildTableHeader(String text) {
    return pw.Padding(
      padding: pw.EdgeInsets.all(12),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          color: primaryColor,
          fontWeight: pw.FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  pw.TableRow _buildTableRow(
    String description,
    String qty,
    String unitPrice,
    String total,
  ) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: pw.EdgeInsets.all(12),
          child: pw.Text(description, style: pw.TextStyle(fontSize: 10)),
        ),
        pw.Padding(
          padding: pw.EdgeInsets.all(12),
          child: pw.Text(qty, style: pw.TextStyle(fontSize: 10)),
        ),
        pw.Padding(
          padding: pw.EdgeInsets.all(12),
          child: pw.Text(unitPrice, style: pw.TextStyle(fontSize: 10)),
        ),
        pw.Padding(
          padding: pw.EdgeInsets.all(12),
          child: pw.Text(total, style: pw.TextStyle(fontSize: 10)),
        ),
      ],
    );
  }

  pw.Widget _buildTotalRow(
    String label,
    String amount, {
    bool isFinal = false,
  }) {
    return pw.Padding(
      padding: pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: isFinal ? 12 : 10,
              fontWeight: isFinal ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: isFinal ? primaryColor : PdfColors.black,
            ),
          ),
          pw.Text(
            amount,
            style: pw.TextStyle(
              fontSize: isFinal ? 12 : 10,
              fontWeight: isFinal ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: isFinal ? primaryColor : PdfColors.black,
            ),
          ),
        ],
      ),
    );
  }

  Future<File> generateEstimatePdf() async {
    print('Starting PDF generation');

    // Build the PDF document
    _pdf = await _buildPdfDocument();

    // Handle web platform differently
    if (kIsWeb) {
      print('Running on web platform, returning empty file reference');
      // For web, we don't actually save to a file, but we need to return something
      // We'll use the PDF document in the other methods directly
      return File(''); // Return dummy file for web
    }

    print('PDF content created, now saving file');

    // Determine the appropriate directory based on platform
    Directory directory;
    if (Platform.isAndroid) {
      if (await _requestStoragePermission()) {
        try {
          // Try to use Downloads folder first (for visibility to user)
          directory = Directory('/storage/emulated/0/Download');
          if (!await directory.exists()) {
            // Fallback to app's external storage
            directory =
                await getExternalStorageDirectory() ??
                await getTemporaryDirectory();
          }
        } catch (e) {
          print('Error accessing download directory: $e');
          directory = await getTemporaryDirectory();
        }
      } else {
        // If permission denied, use temporary directory
        print('Permission denied, using temporary directory');
        directory = await getTemporaryDirectory();
      }
    } else if (Platform.isIOS) {
      // On iOS, use the documents directory
      directory = await getApplicationDocumentsDirectory();
    } else {
      // Fallback for other platforms
      directory = await getTemporaryDirectory();
    }

    final filePath =
        '${directory.path}/estimate_${DateTime.now().millisecondsSinceEpoch}.pdf';
    print('Saving PDF to: $filePath');
    final file = File(filePath);

    try {
      await file.writeAsBytes(await _pdf.save());
      print('PDF saved successfully');
    } catch (e) {
      print('Error saving PDF: $e');
      // Fallback to temporary directory if saving fails
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
        '${tempDir.path}/estimate_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      await tempFile.writeAsBytes(await _pdf.save());
      print('PDF saved to temporary directory instead');
      return tempFile;
    }

    return file;
  }

  // Method to generate and then view the created PDF
  Future<void> generateAndView() async {
    try {
      if (kIsWeb) {
        print('Generating PDF for web viewing');
        // For web, build the PDF and use the printing package to share/download it
        _pdf = await _buildPdfDocument();
        final bytes = await _pdf.save();
        await Printing.sharePdf(
          bytes: bytes,
          filename: 'estimate_${DateTime.now().millisecondsSinceEpoch}.pdf',
        );
      } else {
        // Request permission first for Android
        if (Platform.isAndroid) {
          if (!await _requestStoragePermission()) {
            print('Storage permission denied');
            return;
          }
        }

        final file = await generateEstimatePdf();
        print('Opening PDF file: ${file.path}');

        // Open the PDF file
        final result = await OpenFile.open(file.path);
        if (result.type != ResultType.done) {
          print('Could not open the file: ${result.message}');
        }
      }
    } catch (e) {
      print('Error in generateAndView: $e');
    }
  }

  // Method to generate and print the PDF
  Future<void> generateAndPrint() async {
    try {
      if (kIsWeb) {
        print('Printing PDF in web environment');
        // For web, we can directly use Printing.layoutPdf without saving to a file
        _pdf = await _buildPdfDocument();
        await Printing.layoutPdf(
          onLayout: (PdfPageFormat format) async => await _pdf.save(),
        );
      } else {
        final file = await generateEstimatePdf();
        print('Printing PDF file: ${file.path}');

        await Printing.layoutPdf(
          onLayout: (PdfPageFormat format) async => file.readAsBytes(),
        );
      }
    } catch (e) {
      print('Error in generateAndPrint: $e');
    }
  }
}

extension on PdfColor {
  withOpacity(double d) {}
}
