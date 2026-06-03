import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import '../models/receipt_model.dart';

/// Receipt service for PTCPAY application
class ReceiptService {
  static const double _margin = 40.0;

  /// Generate receipt PDF
  static Future<Uint8List> generateReceiptPdf(Receipt receipt) async {
    final pdf = pw.Document();
    
    // Load fonts (using default fonts for now)
    final regularFont = await PdfGoogleFonts.nunitoRegular();
    final boldFont = await PdfGoogleFonts.nunitoBold();
    
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(_margin),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // Header
              _buildHeader(regularFont, boldFont),
              pw.SizedBox(height: 30),
              
              // Receipt Information
              _buildReceiptInfo(receipt, regularFont, boldFont),
              pw.SizedBox(height: 20),
              
              // Student Information
              _buildStudentInfo(receipt, regularFont, boldFont),
              pw.SizedBox(height: 20),
              
              // Payment Details
              _buildPaymentDetails(receipt, regularFont, boldFont),
              pw.SizedBox(height: 20),
              
              // QR Placeholder
              _buildQrPlaceholder(regularFont, boldFont),
              pw.SizedBox(height: 20),
              
              // Footer
              _buildFooter(receipt, regularFont, boldFont),
            ],
          );
        },
      ),
    );
    
    return pdf.save();
  }

  /// Build receipt header
  static pw.Widget _buildHeader(pw.Font regularFont, pw.Font boldFont) {
    return pw.Column(
      children: [
        pw.Text(
          'PALAWAN STATE UNIVERSITY',
          style: pw.TextStyle(
            font: boldFont,
            fontSize: 20,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.Text(
          'OCCIDENTAL CLUSTER 3',
          style: pw.TextStyle(
            font: regularFont,
            fontSize: 14,
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Text(
          'PTCPAY',
          style: pw.TextStyle(
            font: boldFont,
            fontSize: 18,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.Text(
          'Parent Teacher Council Payment Management System',
          style: pw.TextStyle(
            font: regularFont,
            fontSize: 10,
          ),
        ),
        pw.SizedBox(height: 15),
        pw.Divider(thickness: 2),
      ],
    );
  }

  /// Build receipt information
  static pw.Widget _buildReceiptInfo(Receipt receipt, pw.Font regularFont, pw.Font boldFont) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'RECEIPT INFORMATION',
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Receipt Number:',
                    style: pw.TextStyle(font: regularFont, fontSize: 10),
                  ),
                  pw.Text(
                    receipt.receiptNo,
                    style: pw.TextStyle(
                      font: boldFont,
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'Academic Year:',
                    style: pw.TextStyle(font: regularFont, fontSize: 10),
                  ),
                  pw.Text(
                    receipt.academicYear,
                    style: pw.TextStyle(
                      font: boldFont,
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 5),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Payment Date:',
                    style: pw.TextStyle(font: regularFont, fontSize: 10),
                  ),
                  pw.Text(
                    receipt.formattedPaymentDate,
                    style: pw.TextStyle(
                      font: boldFont,
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build student information
  static pw.Widget _buildStudentInfo(Receipt receipt, pw.Font regularFont, pw.Font boldFont) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'STUDENT INFORMATION',
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Student Number:',
                    style: pw.TextStyle(font: regularFont, fontSize: 10),
                  ),
                  pw.Text(
                    receipt.studentNo,
                    style: pw.TextStyle(
                      font: boldFont,
                      fontSize: 11,
                    ),
                  ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    'Student Name:',
                    style: pw.TextStyle(font: regularFont, fontSize: 10),
                  ),
                  pw.Text(
                    receipt.studentName,
                    style: pw.TextStyle(
                      font: boldFont,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'Course:',
                    style: pw.TextStyle(font: regularFont, fontSize: 10),
                  ),
                  pw.Text(
                    receipt.course,
                    style: pw.TextStyle(
                      font: boldFont,
                      fontSize: 11,
                    ),
                  ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    'Year Level:',
                    style: pw.TextStyle(font: regularFont, fontSize: 10),
                  ),
                  pw.Text(
                    receipt.yearLevel,
                    style: pw.TextStyle(
                      font: boldFont,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 5),
          pw.Row(
            children: [
              pw.Text(
                'Campus:',
                style: pw.TextStyle(font: regularFont, fontSize: 10),
              ),
              pw.SizedBox(width: 5),
              pw.Text(
                receipt.campus,
                style: pw.TextStyle(
                  font: boldFont,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build payment details
  static pw.Widget _buildPaymentDetails(Receipt receipt, pw.Font regularFont, pw.Font boldFont) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'PAYMENT DETAILS',
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'PTC Fee Amount:',
                style: pw.TextStyle(font: regularFont, fontSize: 10),
              ),
              pw.Text(
                receipt.formattedAmount,
                style: pw.TextStyle(
                  font: boldFont,
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 5),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Amount Paid:',
                style: pw.TextStyle(font: regularFont, fontSize: 10),
              ),
              pw.Text(
                receipt.formattedAmount,
                style: pw.TextStyle(
                  font: boldFont,
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 5),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Status:',
                style: pw.TextStyle(font: regularFont, fontSize: 10),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: pw.BoxDecoration(
                  color: receipt.isPaid ? PdfColors.green : PdfColors.red,
                  borderRadius: pw.BorderRadius.circular(3),
                ),
                child: pw.Text(
                  receipt.paymentStatus,
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 10,
                    color: PdfColors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build QR placeholder
  static pw.Widget _buildQrPlaceholder(pw.Font regularFont, pw.Font boldFont) {
    return pw.Container(
      width: 100,
      height: 100,
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Center(
        child: pw.Column(
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: [
            pw.Icon(
              pw.IconData(0xe8b5), // QR code icon placeholder
              size: 40,
              color: PdfColors.grey400,
            ),
            pw.SizedBox(height: 5),
            pw.Text(
              'QR Verification',
              style: pw.TextStyle(
                font: boldFont,
                fontSize: 8,
                color: PdfColors.grey600,
              ),
            ),
            pw.Text(
              '(Coming Soon)',
              style: pw.TextStyle(
                font: regularFont,
                fontSize: 6,
                color: PdfColors.grey500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build footer
  static pw.Widget _buildFooter(Receipt receipt, pw.Font regularFont, pw.Font boldFont) {
    return pw.Column(
      children: [
        pw.Divider(thickness: 1),
        pw.SizedBox(height: 10),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Recorded By:',
                  style: pw.TextStyle(font: regularFont, fontSize: 9),
                ),
                pw.Text(
                  receipt.recordedBy,
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Date Generated:',
                  style: pw.TextStyle(font: regularFont, fontSize: 9),
                ),
                pw.Text(
                  receipt.formattedGeneratedDate,
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Text(
          'This is a computer-generated receipt. No signature required.',
          style: pw.TextStyle(
            font: regularFont,
            fontSize: 8,
            fontStyle: pw.FontStyle.italic,
            color: PdfColors.grey600,
          ),
        ),
      ],
    );
  }

  /// Save receipt PDF to local storage
  static Future<String> saveReceiptPdf(Receipt receipt, Uint8List pdfBytes) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final receiptsDir = Directory('${directory.path}/PTCPAY/Receipts');
      
      // Create directory if it doesn't exist
      if (!await receiptsDir.exists()) {
        await receiptsDir.create(recursive: true);
      }
      
      final file = File('${receiptsDir.path}/${receipt.pdfFilename}');
      await file.writeAsBytes(pdfBytes);
      
      return file.path;
    } catch (e) {
      throw Exception('Failed to save PDF: $e');
    }
  }

  /// Print receipt directly
  static Future<bool> printReceipt(Receipt receipt) async {
    try {
      final pdfBytes = await generateReceiptPdf(receipt);
      
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
        name: 'PTCPAY Receipt - ${receipt.receiptNo}',
        format: PdfPageFormat.a5,
      );
      
      return true;
    } catch (e) {
      throw Exception('Failed to print receipt: $e');
    }
  }

  /// Preview receipt
  static Future<bool> previewReceipt(Receipt receipt) async {
    try {
      final pdfBytes = await generateReceiptPdf(receipt);
      
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
        name: 'PTCPAY Receipt - ${receipt.receiptNo}',
        format: PdfPageFormat.a5,
      );
      
      return true;
    } catch (e) {
      throw Exception('Failed to preview receipt: $e');
    }
  }

  /// Get receipts directory path
  static Future<String> getReceiptsDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final receiptsDir = Directory('${directory.path}/PTCPAY/Receipts');
    
    if (!await receiptsDir.exists()) {
      await receiptsDir.create(recursive: true);
    }
    
    return receiptsDir.path;
  }

  /// Check if receipt file exists
  static Future<bool> receiptFileExists(String receiptNo) async {
    try {
      final receiptsDir = await getReceiptsDirectory();
      final file = File('$receiptsDir/$receiptNo.pdf');
      return await file.exists();
    } catch (e) {
      return false;
    }
  }

  /// Delete receipt file
  static Future<bool> deleteReceiptFile(String receiptNo) async {
    try {
      final receiptsDir = await getReceiptsDirectory();
      final file = File('$receiptsDir/$receiptNo.pdf');
      
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      throw Exception('Failed to delete receipt file: $e');
    }
  }
}
