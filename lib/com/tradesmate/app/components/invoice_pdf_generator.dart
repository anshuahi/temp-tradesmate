import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:permission_handler/permission_handler.dart';
import 'package:printing/printing.dart';

import '../models/invoice.dart';

class InvoicePdfGenerator {
  final String customerName;
  final String customerEmail;
  final String customerAddress;
  final String invoiceNumber;
  final DateTime invoiceDate;
  final DateTime dueDate;
  final List<InvoiceItem> items;
  final String notes;
  final double taxRate;
  String companyName;
  final String companyAddress;
  final String companyPhone;
  final String companyEmail;
  final String companyLogo;
  final String companyInitials;

  // Document reference for web environment
  late pw.Document _pdf;

  // Theme colors - Professional Blue/Gray palette (matching estimate)
  final PdfColor primaryColor = PdfColor.fromHex('#1a56db');
  final PdfColor secondaryColor = PdfColor.fromHex('#6b7280');
  final PdfColor lightBlue = PdfColor.fromHex('#eff6ff');
  final PdfColor backgroundColor = PdfColor.fromHex('#f9fafb');
  final PdfColor borderColor = PdfColor.fromHex('#e5e7eb');
  final PdfColor darkText = PdfColor.fromHex('#111827');
  final PdfColor lightText = PdfColor.fromHex('#6b7280');

  InvoicePdfGenerator({
    required this.customerName,
    required this.customerEmail,
    required this.customerAddress,
    required this.invoiceNumber,
    required this.invoiceDate,
    required this.dueDate,
    required this.items,
    this.notes = '',
    this.taxRate = 0.1, // default
    this.companyName = 'E&A',
    this.companyInitials = 'E&A',
    this.companyAddress = '123 Business St, Business City, 12345',
    this.companyPhone = '(123) 456-7890',
    this.companyEmail = 'info@e&acontracting.com',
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

  // Creates the PDF document content - UPDATED TO MATCH ESTIMATE UI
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
    print('Calculating invoice totals');
    final subtotal = items.fold<double>(
      0,
          (sum, item) => sum + (item.quantity * item.unitPrice),
    );
    final tax = subtotal * taxRate;
    final total = subtotal + tax;

    // PDF document with new professional layout
    print('Building PDF document');
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(40),
        header: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header with company info and invoice title
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Left side - Company info
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        companyName,
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        companyAddress,
                        style: pw.TextStyle(fontSize: 9, color: secondaryColor),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        companyPhone,
                        style: pw.TextStyle(fontSize: 9, color: secondaryColor),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        companyEmail,
                        style: pw.TextStyle(fontSize: 9, color: secondaryColor),
                      ),
                    ],
                  ),
                  // Right side - Invoice title
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Container(
                        padding: pw.EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: pw.BoxDecoration(
                          color: primaryColor,
                        ),
                        child: pw.Text(
                          'COMMERCIAL INVOICE',
                          style: pw.TextStyle(
                            fontSize: 18,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        'Invoice #: $invoiceNumber',
                        style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text(
                        'Date: ${DateFormat('MM/dd/yyyy').format(invoiceDate)}',
                        style: pw.TextStyle(fontSize: 9, color: secondaryColor),
                      ),
                      pw.Text(
                        'Due Date: ${DateFormat('MM/dd/yyyy').format(dueDate)}',
                        style: pw.TextStyle(fontSize: 9, color: secondaryColor),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Divider(thickness: 1, color: borderColor),
              pw.SizedBox(height: 15),

              // Bill To section
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Bill To
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Container(
                          padding: pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          color: lightBlue,
                          child: pw.Text(
                            'BILL TO',
                            style: pw.TextStyle(
                              fontSize: 10,
                              fontWeight: pw.FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          customerName,
                          style: pw.TextStyle(
                            fontSize: 11,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        if (customerAddress.isNotEmpty) ...[
                          pw.SizedBox(height: 4),
                          pw.Text(
                            customerAddress,
                            style: pw.TextStyle(fontSize: 9, color: secondaryColor),
                          ),
                        ],
                        if (customerEmail.isNotEmpty) ...[
                          pw.SizedBox(height: 2),
                          pw.Text(
                            'Email: $customerEmail',
                            style: pw.TextStyle(fontSize: 9, color: secondaryColor),
                          ),
                        ],
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 40),
                  // Invoice Details
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Container(
                          padding: pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          color: lightBlue,
                          child: pw.Text(
                            'INVOICE DETAILS',
                            style: pw.TextStyle(
                              fontSize: 10,
                              fontWeight: pw.FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        _buildInfoRow('Invoice Number:', invoiceNumber),
                        _buildInfoRow('Invoice Date:', DateFormat('MM/dd/yyyy').format(invoiceDate)),
                        _buildInfoRow('Due Date:', DateFormat('MM/dd/yyyy').format(dueDate)),
                        _buildInfoRow('Status:', 'Due'),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
            ],
          );
        },
        build: (pw.Context context) {
          return [
            // Items table
            pw.Table.fromTextArray(
              context: context,
              headerStyle: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: pw.BoxDecoration(
                color: primaryColor,
              ),
              cellStyle: pw.TextStyle(fontSize: 9),
              cellHeight: 30,
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.center,
                2: pw.Alignment.centerRight,
                3: pw.Alignment.centerRight,
              },
              headerAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.center,
                2: pw.Alignment.centerRight,
                3: pw.Alignment.centerRight,
              },
              headers: ['DESCRIPTION', 'QTY', 'UNIT PRICE', 'AMOUNT'],
              data: items.map((item) {
                return [
                  item.description,
                  item.quantity.toString(),
                  currencyFormat.format(item.unitPrice),
                  currencyFormat.format(item.quantity * item.unitPrice),
                ];
              }).toList(),
              border: pw.TableBorder.all(color: borderColor, width: 0.5),
              columnWidths: {
                0: pw.FlexColumnWidth(3),
                1: pw.FlexColumnWidth(1),
                2: pw.FlexColumnWidth(1.5),
                3: pw.FlexColumnWidth(1.5),
              },
              cellPadding: pw.EdgeInsets.all(8),
              headerCount: 1,
              oddRowDecoration: pw.BoxDecoration(color: backgroundColor),
            ),

            pw.SizedBox(height: 20),

            // Totals section
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Notes section (left side)
                pw.Expanded(
                  flex: 3,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (notes.isNotEmpty) ...[
                        pw.Container(
                          padding: pw.EdgeInsets.all(12),
                          decoration: pw.BoxDecoration(
                            color: backgroundColor,
                            border: pw.Border.all(color: borderColor),
                            borderRadius: pw.BorderRadius.circular(4),
                          ),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'NOTES & TERMS',
                                style: pw.TextStyle(
                                  fontSize: 9,
                                  fontWeight: pw.FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                              pw.SizedBox(height: 6),
                              pw.Text(
                                notes,
                                style: pw.TextStyle(fontSize: 8, color: secondaryColor),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        pw.Container(
                          padding: pw.EdgeInsets.all(12),
                          decoration: pw.BoxDecoration(
                            color: backgroundColor,
                            border: pw.Border.all(color: borderColor),
                            borderRadius: pw.BorderRadius.circular(4),
                          ),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'NOTES & TERMS',
                                style: pw.TextStyle(
                                  fontSize: 9,
                                  fontWeight: pw.FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                              pw.SizedBox(height: 6),
                              pw.Text(
                                'Thank you for your business!',
                                style: pw.TextStyle(fontSize: 8, color: secondaryColor),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                pw.SizedBox(width: 20),
                // Totals (right side)
                pw.Expanded(
                  flex: 2,
                  child: pw.Container(
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: borderColor),
                      borderRadius: pw.BorderRadius.circular(4),
                    ),
                    child: pw.Column(
                      children: [
                        _buildTotalRow('Subtotal:', currencyFormat.format(subtotal), false),
                        pw.Divider(height: 1, color: borderColor),
                        _buildTotalRow(
                          'Tax (${(taxRate * 100).toStringAsFixed(1)}%):',
                          currencyFormat.format(tax),
                          false,
                        ),
                        pw.Divider(height: 1, color: borderColor),
                        pw.Container(
                          color: lightBlue,
                          padding: pw.EdgeInsets.all(12),
                          child: pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text(
                                'TOTAL DUE',
                                style: pw.TextStyle(
                                  fontSize: 12,
                                  fontWeight: pw.FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                              pw.Text(
                                currencyFormat.format(total),
                                style: pw.TextStyle(
                                  fontSize: 14,
                                  fontWeight: pw.FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            pw.SizedBox(height: 30),

            // Payment terms section
            pw.Container(
              padding: pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: backgroundColor,
                border: pw.Border.all(color: borderColor),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'PAYMENT TERMS & CONDITIONS',
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    'Payment is due within 30 days of invoice date. Late payments may incur additional fees. Please include invoice number on your payment.',
                    style: pw.TextStyle(fontSize: 8, color: secondaryColor, lineSpacing: 1.4),
                  ),
                ],
              ),
            ),
          ];
        },
        footer: (pw.Context context) {
          return pw.Container(
            padding: pw.EdgeInsets.only(top: 10),
            decoration: pw.BoxDecoration(
              border: pw.Border(top: pw.BorderSide(color: borderColor, width: 1)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Thank you for your business!',
                  style: pw.TextStyle(fontSize: 8, color: secondaryColor, fontStyle: pw.FontStyle.italic),
                ),
                pw.Text(
                  'Page ${context.pageNumber} of ${context.pagesCount}',
                  style: pw.TextStyle(fontSize: 8, color: secondaryColor),
                ),
              ],
            ),
          );
        },
      ),
    );

    return pdf;
  }

  // Helper widgets
  pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: 100,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: secondaryColor,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(fontSize: 9, color: darkText),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildTotalRow(String label, String amount, bool isBold) {
    return pw.Padding(
      padding: pw.EdgeInsets.all(12),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: secondaryColor,
            ),
          ),
          pw.Text(
            amount,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: darkText,
            ),
          ),
        ],
      ),
    );
  }

  Future<File> generateInvoicePdf() async {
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
        '${directory.path}/invoice_${invoiceNumber.replaceAll('-', '_')}.pdf';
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
        '${tempDir.path}/invoice_${invoiceNumber.replaceAll('-', '_')}.pdf',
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
          filename: 'invoice_${invoiceNumber.replaceAll('-', '_')}.pdf',
        );
      } else {
        // Request permission first for Android
        if (Platform.isAndroid) {
          if (!await _requestStoragePermission()) {
            print('Storage permission denied');
            return;
          }
        }

        final file = await generateInvoicePdf();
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
        final file = await generateInvoicePdf();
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