import 'dart:io';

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

  // Theme colors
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
    final doc = await _buildPdfDocument(); // call your existing private method
    return doc.save();
  }

  // --- Build the PDF doc ---
  Future<pw.Document> _buildPdfDocument() async {
    final pdf = pw.Document();
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    // Load logo if available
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
      // Proceed without logo
    }

    // Totals
    final subtotal = items.fold<double>(
      0,
          (sum, item) => sum + (item.quantity * item.unitPrice),
    );
    final tax = subtotal * taxRate;
    final total = subtotal + tax;

    final baseTextStyle = pw.TextStyle(fontSize: 10, color: PdfColors.black);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(0),
        build: (context) => pw.Container(
          height: PdfPageFormat.a4.height,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Container(
                height: 100,
                padding: pw.EdgeInsets.symmetric(horizontal: 30, vertical: 20),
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
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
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
                              companyName,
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
                            'Estimate #: $estimateId',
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

              // Meta bar
              pw.Container(
                padding: pw.EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                color: lightPurple,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMetaItem('Date:', DateFormat('MM/dd/yyyy').format(estimateDate)),
                    _buildMetaItem('Technician:', technicianName),
                    _buildMetaItem('Job ID:', jobId),
                  ],
                ),
              ),

              // Main content
              pw.Expanded(
                child: pw.Container(
                  color: PdfColors.white,
                  padding: pw.EdgeInsets.all(30),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          // Left col
                          pw.Expanded(
                            flex: 4,
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                _buildSectionTitle('Our Information'),
                                pw.SizedBox(height: 10),
                                _buildInfoBox(
                                  '$companyName\n$companyAddress\n$companyPhone\n$companyEmail',
                                ),
                                pw.SizedBox(height: 20),

                                _buildSectionTitle('Client Information'),
                                pw.SizedBox(height: 10),
                                _buildInfoBox(
                                  '$customerName\n'
                                      '${customerAddress.isNotEmpty ? '$customerAddress\n' : ''}'
                                      '${customerPhone.isNotEmpty ? '$customerPhone\n' : ''}'
                                      '${customerEmail.isNotEmpty ? '$customerEmail' : ''}',
                                ),
                                pw.SizedBox(height: 20),

                                _buildSectionTitle('Job Details'),
                                pw.SizedBox(height: 10),
                                pw.Container(
                                  padding: pw.EdgeInsets.all(15),
                                  decoration: pw.BoxDecoration(
                                    color: lightGrey,
                                    borderRadius: pw.BorderRadius.circular(8),
                                    border: pw.Border.all(color: borderGrey),
                                  ),
                                  child: pw.Column(
                                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                                    children: [
                                      pw.Row(
                                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                                        children: [
                                          pw.Expanded(
                                            child: pw.Row(
                                              children: [
                                                _buildDetailItem('Type', jobType),
                                                pw.SizedBox(width: 15),
                                                if (estimatedDuration.isNotEmpty)
                                                  _buildDetailItem('Est. Duration', estimatedDuration),
                                              ],
                                            ),
                                          ),
                                          pw.Expanded(
                                            child: pw.Row(
                                              children: [
                                                if (requestedDate.isNotEmpty)
                                                  _buildDetailItem('Req. Date', requestedDate),
                                                pw.SizedBox(width: 15),
                                                if (systemSize.isNotEmpty)
                                                  _buildDetailItem('System Size', systemSize),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      pw.SizedBox(height: 15),
                                      pw.RichText(
                                        text: pw.TextSpan(
                                          style: baseTextStyle,
                                          children: [
                                            pw.TextSpan(
                                              text: 'Description: ',
                                              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                                            ),
                                            pw.TextSpan(text: jobDescription),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          pw.SizedBox(width: 20),
                          // Right col
                          pw.Expanded(
                            flex: 6,
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                _buildSectionTitle('Itemized Details'),
                                pw.SizedBox(height: 10),
                                pw.Container(
                                  decoration: pw.BoxDecoration(
                                    borderRadius: pw.BorderRadius.circular(8),
                                    color: PdfColors.white,
                                    border: pw.Border.all(color: borderGrey),
                                  ),
                                  child: pw.Table(
                                    border: pw.TableBorder(
                                      horizontalInside: pw.BorderSide(color: borderGrey, width: 1),
                                    ),
                                    columnWidths: {
                                      0: pw.FlexColumnWidth(2),
                                      1: pw.FlexColumnWidth(1),
                                      2: pw.FlexColumnWidth(1),
                                      3: pw.FlexColumnWidth(1),
                                    },
                                    children: [
                                      pw.TableRow(
                                        decoration: pw.BoxDecoration(color: lightPurple),
                                        children: [
                                          _buildTableHeader('Description'),
                                          _buildTableHeader('Quantity'),
                                          _buildTableHeader('Unit Price'),
                                          _buildTableHeader('Total'),
                                        ],
                                      ),
                                      ...items.map((item) => _buildTableRow(
                                        item.description,
                                        item.quantity.toString(),
                                        currencyFormat.format(item.unitPrice),
                                        currencyFormat.format(item.quantity * item.unitPrice),
                                      )),
                                      if (items.length < 3)
                                        ...List.generate(
                                          3 - items.length,
                                              (_) => _buildTableRow('', '', '', ''),
                                        ),
                                    ],
                                  ),
                                ),
                                pw.SizedBox(height: 20),
                                pw.Align(
                                  alignment: pw.Alignment.centerRight,
                                  child: pw.Container(
                                    width: 220,
                                    child: pw.Column(
                                      children: [
                                        _buildTotalRow('Subtotal:', currencyFormat.format(subtotal)),
                                        _buildTotalRow(
                                          'Tax (${(taxRate * 100).toStringAsFixed(1)}%):',
                                          currencyFormat.format(tax),
                                        ),
                                        pw.Divider(thickness: 1.5),
                                        _buildTotalRow('Total:', currencyFormat.format(total), isFinal: true),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      pw.Spacer(),

                      // Disclaimer / Notes
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Expanded(
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                _buildSectionTitle('Disclaimer'),
                                pw.SizedBox(height: 10),
                                pw.Container(
                                  padding: pw.EdgeInsets.all(15),
                                  decoration: pw.BoxDecoration(
                                    color: lightGrey,
                                    borderRadius: pw.BorderRadius.circular(8),
                                    border: pw.Border.all(color: borderGrey),
                                  ),
                                  child: pw.Column(
                                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                                    children: [
                                      pw.Text(
                                        'Estimate Disclaimer:',
                                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                                      ),
                                      pw.SizedBox(height: 5),
                                      pw.Text(
                                        'This estimate is valid for 30 days from the date issued. Prices may vary based on actual time and materials required. Final invoice may differ from this estimate.',
                                        style: pw.TextStyle(fontSize: 10, lineSpacing: 1.5),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          pw.SizedBox(width: 20),
                          if (notes.isNotEmpty)
                            pw.Expanded(
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  _buildSectionTitle('Notes & Terms'),
                                  pw.SizedBox(height: 10),
                                  pw.Container(
                                    padding: pw.EdgeInsets.all(15),
                                    decoration: pw.BoxDecoration(
                                      color: lightGrey,
                                      borderRadius: pw.BorderRadius.circular(8),
                                      border: pw.Border.all(color: borderGrey),
                                    ),
                                    child: pw.Text(
                                      notes,
                                      style: pw.TextStyle(fontSize: 10, lineSpacing: 1.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      pw.SizedBox(height: 20),

                      // Signature
                      pw.Container(
                        padding: pw.EdgeInsets.only(top: 15),
                        decoration: pw.BoxDecoration(
                          border: pw.Border(top: pw.BorderSide(color: borderGrey, width: 1)),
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
                                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                                    children: [
                                      pw.Divider(color: borderGrey),
                                      pw.SizedBox(height: 4),
                                      pw.Text('Client Signature', style: pw.TextStyle(color: darkGrey, fontSize: 9)),
                                    ],
                                  ),
                                ),
                                pw.SizedBox(width: 30),
                                pw.Expanded(
                                  child: pw.Column(
                                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                                    children: [
                                      pw.Divider(color: borderGrey),
                                      pw.SizedBox(height: 4),
                                      pw.Text('Date', style: pw.TextStyle(color: darkGrey, fontSize: 9)),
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
                  style: pw.TextStyle(fontStyle: pw.FontStyle.italic, color: darkGrey, fontSize: 10),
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

  // --- Helpers for building sections ---
  pw.Widget _buildMetaItem(String label, String value) {
    return pw.Row(
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: primaryColor, fontSize: 11),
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
          decoration: pw.BoxDecoration(color: primaryColor, borderRadius: pw.BorderRadius.circular(2)),
        ),
        pw.SizedBox(width: 8),
        pw.Text(
          title,
          style: pw.TextStyle(color: primaryColor, fontSize: 14, fontWeight: pw.FontWeight.bold),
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
      child: pw.Text(content, style: pw.TextStyle(fontSize: 10, lineSpacing: 1.5)),
    );
  }

  pw.Widget _buildDetailItem(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label.toUpperCase(), style: pw.TextStyle(fontSize: 8, color: darkGrey, letterSpacing: 0.5)),
        pw.SizedBox(height: 3),
        pw.Text(value, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
      ],
    );
  }

  pw.Widget _buildTableHeader(String text) {
    return pw.Padding(
      padding: pw.EdgeInsets.all(12),
      child: pw.Text(text, style: pw.TextStyle(color: primaryColor, fontWeight: pw.FontWeight.bold, fontSize: 11)),
    );
  }

  pw.TableRow _buildTableRow(String description, String qty, String unitPrice, String total) {
    return pw.TableRow(
      children: [
        pw.Padding(padding: pw.EdgeInsets.all(12), child: pw.Text(description, style: pw.TextStyle(fontSize: 10))),
        pw.Padding(padding: pw.EdgeInsets.all(12), child: pw.Text(qty, style: pw.TextStyle(fontSize: 10))),
        pw.Padding(padding: pw.EdgeInsets.all(12), child: pw.Text(unitPrice, style: pw.TextStyle(fontSize: 10))),
        pw.Padding(padding: pw.EdgeInsets.all(12), child: pw.Text(total, style: pw.TextStyle(fontSize: 10))),
      ],
    );
  }

  pw.Widget _buildTotalRow(String label, String amount, {bool isFinal = false}) {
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

  // --- Save to disk and return File ---
  Future<File> generateEstimatePdf() async {
    _pdf = await _buildPdfDocument();

    if (kIsWeb) {
      // On web, we don't persist; consumer should use Printing.sharePdf / layoutPdf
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

    final filePath = '${directory.path}/estimate_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File(filePath);

    try {
      await file.writeAsBytes(await _pdf.save());
      return file;
    } catch (e) {
      final tempDir = await getTemporaryDirectory();
      final fallback = File('${tempDir.path}/estimate_${DateTime.now().millisecondsSinceEpoch}.pdf');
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
        name: 'estimate_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf',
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

// --- IMPORTANT: real withOpacity() for PdfColor ---
extension PdfColorX on PdfColor {
  PdfColor withOpacity(double opacity) {
    final a = opacity.clamp(0.0, 1.0).toDouble();
    final r = opacity.clamp(0.0, 1.0).toDouble();
    final g = opacity.clamp(0.0, 1.0).toDouble();
    final b = opacity.clamp(0.0, 1.0).toDouble();
    return PdfColor(r, g, b, a);
  }
}
