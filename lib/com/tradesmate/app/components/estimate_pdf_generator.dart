import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart' show BuildContext, debugPrint;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:permission_handler/permission_handler.dart';
import 'package:printing/printing.dart';

import '../models/estimate.dart';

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

  late pw.Document _pdf;

  // Theme colors - Professional Blue/Gray palette
  final PdfColor primaryColor = PdfColor.fromHex('#1a56db');
  final PdfColor secondaryColor = PdfColor.fromHex('#6b7280');
  final PdfColor lightBlue = PdfColor.fromHex('#eff6ff');
  final PdfColor backgroundColor = PdfColor.fromHex('#f9fafb');
  final PdfColor borderColor = PdfColor.fromHex('#e5e7eb');
  final PdfColor darkText = PdfColor.fromHex('#111827');
  final PdfColor lightText = PdfColor.fromHex('#6b7280');

  EstimatePdfGenerator({
    required this.customerName,
    required this.estimateDate,
    required this.validUntilDate,
    required this.jobType,
    required this.jobDescription,
    required this.items,
    this.notes = '',
    this.taxRate = 0.1,
    this.companyName = 'E&A',
    this.companyInitials = 'E&A',
    this.companyAddress = '123 Business St, Business City, 12345',
    this.companyPhone = '(123) 456-7890',
    this.companyEmail = 'info@e&acontracting.com',
    this.companyLogo = 'assets/images/logo.jpg',
    this.estimateId = 'EST-1743432693466',
    this.technicianName = 'Tech Name',
    this.jobId = 'JOB-1743432693466',
    this.customerAddress = '',
    this.customerPhone = '',
    this.customerEmail = '',
    this.requestedDate = '',
    this.estimatedDuration = '',
    this.systemSize = '',
  });

  // --- Permissions (Android) ---
  Future<bool> _requestStoragePermission() async {
    if (kIsWeb) return true;
    if (Platform.isAndroid) {
      var status = await Permission.storage.status;
      if (!status.isGranted) {
        status = await Permission.storage.request();
        return status.isGranted;
      }
      return true;
    }
    return true;
  }

  /// Public: build and return the PDF as raw bytes for sharing/downloading (web-safe).
  Future<Uint8List> buildPdfBytes() async {
    final doc = await _buildPdfDocument();
    return doc.save();
  }

  // --- Build the PDF doc ---
  Future<pw.Document> _buildPdfDocument() async {
    final pdf = pw.Document();
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    // Load logo if available (graceful fallback)
    pw.MemoryImage? logoImage;
    try {
      final logoBytes = await rootBundle.load(companyLogo);
      logoImage = pw.MemoryImage(
        logoBytes.buffer.asUint8List(
          logoBytes.offsetInBytes,
          logoBytes.lengthInBytes,
        ),
      );
    } catch (_) {
      logoImage = null;
    }

    // Totals
    final subtotal = items.fold<double>(
      0,
          (sum, item) => sum + (item.quantity * item.unitPrice),
    );
    final tax = subtotal * taxRate;
    final total = subtotal + tax;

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
                        'Invoice #: $estimateId',
                        style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text(
                        'Date: ${DateFormat('MM/dd/yyyy').format(estimateDate)}',
                        style: pw.TextStyle(fontSize: 9, color: secondaryColor),
                      ),
                      pw.Text(
                        'Due Date: ${DateFormat('MM/dd/yyyy').format(validUntilDate)}',
                        style: pw.TextStyle(fontSize: 9, color: secondaryColor),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Divider(thickness: 1, color: borderColor),
              pw.SizedBox(height: 15),

              // Bill To and Ship To section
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
                        if (customerPhone.isNotEmpty) ...[
                          pw.SizedBox(height: 2),
                          pw.Text(
                            'Phone: $customerPhone',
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
                  // Job Details
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Container(
                          padding: pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          color: lightBlue,
                          child: pw.Text(
                            'JOB DETAILS',
                            style: pw.TextStyle(
                              fontSize: 10,
                              fontWeight: pw.FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        _buildInfoRow('Job ID:', jobId),
                        _buildInfoRow('Job Type:', jobType),
                        _buildInfoRow('Technician:', technicianName),
                        if (requestedDate.isNotEmpty)
                          _buildInfoRow('Requested Date:', requestedDate),
                        if (estimatedDuration.isNotEmpty)
                          _buildInfoRow('Est. Duration:', estimatedDuration),
                        if (systemSize.isNotEmpty)
                          _buildInfoRow('System Size:', systemSize),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 20),

              // Job Description
              if (jobDescription.isNotEmpty) ...[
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
                        'JOB DESCRIPTION',
                        style: pw.TextStyle(
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      pw.SizedBox(height: 6),
                      pw.Text(
                        jobDescription,
                        style: pw.TextStyle(fontSize: 9, color: darkText),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),
              ],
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

            // Disclaimer section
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
                    'This estimate is valid for 30 days from the date issued. Prices may vary based on actual time and materials required. Final invoice may differ from this estimate. Payment is due within 30 days of invoice date. Late payments may incur additional fees.',
                    style: pw.TextStyle(fontSize: 8, color: secondaryColor, lineSpacing: 1.4),
                  ),
                ],
              ),
            ),

            pw.SizedBox(height: 25),

            // Signature section
            pw.Container(
              padding: pw.EdgeInsets.symmetric(vertical: 15),
              decoration: pw.BoxDecoration(
                border: pw.Border(top: pw.BorderSide(color: borderColor, width: 1)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'By signing below, you accept this estimate and authorize $companyName to proceed with the work as specified.',
                    style: pw.TextStyle(fontSize: 8, color: secondaryColor),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Row(
                    children: [
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Container(
                              height: 40,
                              decoration: pw.BoxDecoration(
                                border: pw.Border(
                                  bottom: pw.BorderSide(color: borderColor, width: 1),
                                ),
                              ),
                            ),
                            pw.SizedBox(height: 5),
                            pw.Text(
                              'Client Signature',
                              style: pw.TextStyle(fontSize: 8, color: secondaryColor),
                            ),
                          ],
                        ),
                      ),
                      pw.SizedBox(width: 40),
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Container(
                              height: 40,
                              decoration: pw.BoxDecoration(
                                border: pw.Border(
                                  bottom: pw.BorderSide(color: borderColor, width: 1),
                                ),
                              ),
                            ),
                            pw.SizedBox(height: 5),
                            pw.Text(
                              'Date',
                              style: pw.TextStyle(fontSize: 8, color: secondaryColor),
                            ),
                          ],
                        ),
                      ),
                    ],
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

  // --- Helper widgets ---
  pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: 90,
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

  // --- Save to disk and return File ---
  Future<File> generateEstimatePdf() async {
    _pdf = await _buildPdfDocument();

    if (kIsWeb) {
      return File(''); // dummy
    }

    Directory directory;
    if (Platform.isAndroid) {
      if (await _requestStoragePermission()) {
        try {
          directory = Directory('/storage/emulated/0/Download');
          if (!await directory.exists()) {
            directory = await getExternalStorageDirectory() ?? await getTemporaryDirectory();
          }
        } catch (e) {
          directory = await getTemporaryDirectory();
        }
      } else {
        directory = await getTemporaryDirectory();
      }
    } else if (Platform.isIOS) {
      directory = await getApplicationDocumentsDirectory();
    } else {
      directory = await getTemporaryDirectory();
    }

    final filePath = '${directory.path}/invoice_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File(filePath);

    try {
      await file.writeAsBytes(await _pdf.save());
      return file;
    } catch (e) {
      final tempDir = await getTemporaryDirectory();
      final fallback = File('${tempDir.path}/invoice_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await fallback.writeAsBytes(await _pdf.save());
      return fallback;
    }
  }

  /// Convenience wrapper: saves & returns absolute path. Optionally rename.
  Future<String> saveToFile({String? fileName}) async {
    final file = await generateEstimatePdf();
    if (fileName != null && fileName.isNotEmpty) {
      try {
        final renamed = File('${file.parent.path}/$fileName');
        await file.copy(renamed.path);
        return renamed.path;
      } catch (_) {
        return file.path;
      }
    }
    return file.path;
  }

  // --- Preview inside an in-app screen (mobile/desktop) ---
  Future<void> generateAndView(BuildContext context) async {
    try {
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => (await _buildPdfDocument()).save(),
        name: 'invoice_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf',
      );
    } catch (e) {
      debugPrint('Error in generateAndView: $e');
    }
  }

  // --- Print flow ---
  Future<void> generateAndPrint() async {
    try {
      if (kIsWeb) {
        _pdf = await _buildPdfDocument();
        await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => await _pdf.save());
      } else {
        final file = await generateEstimatePdf();
        await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => file.readAsBytes());
      }
    } catch (e) {
      debugPrint('Error in generateAndPrint: $e');
    }
  }
}