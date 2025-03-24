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
  final String companyName;
  final String companyAddress;
  final String companyPhone;
  final String companyEmail;
  final String companyLogo;

  // Document reference for web environment
  late pw.Document _pdf;

  EstimatePdfGenerator({
    required this.customerName,
    required this.estimateDate,
    required this.validUntilDate,
    required this.jobType,
    required this.jobDescription,
    required this.items,
    this.notes = '',
    this.taxRate = 0.1, // default 10%
    this.companyName = 'Your Company Name',
    this.companyAddress = 'Your Company Address',
    this.companyPhone = 'Your Company Phone',
    this.companyEmail = 'your.email@example.com',
    this.companyLogo = 'assets/images/logo.jpg', // logo path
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

  // Creates the PDF document content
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

    // PDF document
    print('Building PDF document');
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (context) => [
          // logo and company info
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              // Company details on the left
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    companyName,
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(companyAddress),
                  pw.Text('Phone: $companyPhone'),
                  pw.Text('Email: $companyEmail'),
                ],
              ),
              // Logo on the right
              logoImage != null
                  ? pw.Image(logoImage, width: 80, height: 80)
                  : pw.Container(
                width: 80,
                height: 80,
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                ),
                child: pw.Center(
                  child: pw.Text('LOGO'),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 30),

          // Estimate label and dates
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'ESTIMATE',
                style: pw.TextStyle(
                  fontSize: 28,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'Date: ${DateFormat('yyyy-MM-dd').format(estimateDate)}',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(
                    'Valid Until: ${DateFormat('yyyy-MM-dd').format(validUntilDate)}',
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 30),

          // Customer section
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Prepared For:',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(customerName, style: pw.TextStyle(fontSize: 14)),
            ],
          ),
          pw.SizedBox(height: 20),

          // Job details section
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Job Details:',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text('Type: $jobType'),
              pw.SizedBox(height: 4),
              pw.Text('Description: $jobDescription'),
            ],
          ),
          pw.SizedBox(height: 30),

          // Table with items
          pw.Table.fromTextArray(
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
            cellHeight: 30,
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.center,
              2: pw.Alignment.centerRight,
              3: pw.Alignment.centerRight,
            },
            headers: ['Description', 'Quantity', 'Unit Price', 'Total'],
            data: items.map((item) {
              return [
                item.description,
                item.quantity.toString(),
                currencyFormat.format(item.unitPrice),
                currencyFormat.format(item.quantity * item.unitPrice),
              ];
            }).toList(),
          ),
          pw.SizedBox(height: 20),

          // Totals
          pw.Container(
            alignment: pw.Alignment.centerRight,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Row(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    pw.Container(
                      width: 150,
                      child: pw.Text('Subtotal:'),
                    ),
                    pw.Container(
                      width: 100,
                      child: pw.Text(
                        currencyFormat.format(subtotal),
                        textAlign: pw.TextAlign.right,
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 5),
                pw.Row(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    pw.Container(
                      width: 150,
                      child: pw.Text('Tax (${(taxRate * 100).toStringAsFixed(0)}%):'),
                    ),
                    pw.Container(
                      width: 100,
                      child: pw.Text(
                        currencyFormat.format(tax),
                        textAlign: pw.TextAlign.right,
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 5),
                pw.Divider(),
                pw.SizedBox(height: 5),
                pw.Row(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    pw.Container(
                      width: 150,
                      child: pw.Text(
                        'Total:',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Container(
                      width: 100,
                      child: pw.Text(
                        currencyFormat.format(total),
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        textAlign: pw.TextAlign.right,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 30),

          // Notes
          if (notes.isNotEmpty) ...[
            pw.Text(
              'Notes and Terms:',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Text(notes),
            pw.SizedBox(height: 20),
          ],

          // Disclaimer
          pw.Container(
            padding: pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(5),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Estimate Disclaimer:',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  'This estimate is valid for 30 days from the date issued. Prices may vary based on actual time and materials required. Final invoice may differ from this estimate.',
                  style: pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 20),

          // Footer
          pw.Divider(),
          pw.SizedBox(height: 10),
          pw.Center(
            child: pw.Text(
              'Thank you for your business!',
              style: pw.TextStyle(fontStyle: pw.FontStyle.italic),
            ),
          ),
        ],
      ),
    );

    return pdf;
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
            directory = await getExternalStorageDirectory() ?? await getTemporaryDirectory();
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

    final filePath = '${directory.path}/estimate_${DateTime.now().millisecondsSinceEpoch}.pdf';
    print('Saving PDF to: $filePath');
    final file = File(filePath);

    try {
      await file.writeAsBytes(await _pdf.save());
      print('PDF saved successfully');
    } catch (e) {
      print('Error saving PDF: $e');
      // Fallback to temporary directory if saving fails
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/estimate_${DateTime.now().millisecondsSinceEpoch}.pdf');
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
            filename: 'estimate_${DateTime.now().millisecondsSinceEpoch}.pdf'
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