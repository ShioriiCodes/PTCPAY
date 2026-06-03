import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

/// Report PDF service for PTCPAY application
class ReportPdfService {
  static const double _margin = 40.0;

  /// Export paid students report to PDF
  static Future<String> exportPaidStudentsPdf(List<Map<String, dynamic>> paidStudents, Map<String, dynamic>? activeFee) async {
    final pdf = pw.Document();
    
    // Load fonts
    final regularFont = await PdfGoogleFonts.nunitoRegular();
    final boldFont = await PdfGoogleFonts.nunitoBold();
    
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(_margin),
        build: (pw.Context context) {
          return [
            _buildReportHeader('Paid Students Report', activeFee, regularFont, boldFont),
            pw.SizedBox(height: 20),
            _buildPaidStudentsTable(paidStudents, regularFont, boldFont),
            pw.SizedBox(height: 20),
            _buildPaidStudentsSummary(paidStudents, regularFont, boldFont),
          ];
        },
      ),
    );
    
    return await _savePdf(pdf, 'Paid_Students_Report.pdf');
  }

  /// Export unpaid students report to PDF
  static Future<String> exportUnpaidStudentsPdf(List<Map<String, dynamic>> unpaidStudents, Map<String, dynamic>? activeFee) async {
    final pdf = pw.Document();
    
    // Load fonts
    final regularFont = await PdfGoogleFonts.nunitoRegular();
    final boldFont = await PdfGoogleFonts.nunitoBold();
    
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(_margin),
        build: (pw.Context context) {
          return [
            _buildReportHeader('Unpaid Students Report', activeFee, regularFont, boldFont),
            pw.SizedBox(height: 20),
            _buildUnpaidStudentsTable(unpaidStudents, regularFont, boldFont),
            pw.SizedBox(height: 20),
            _buildUnpaidStudentsSummary(unpaidStudents, regularFont, boldFont),
          ];
        },
      ),
    );
    
    return await _savePdf(pdf, 'Unpaid_Students_Report.pdf');
  }

  /// Export daily collection report to PDF
  static Future<String> exportDailyCollectionPdf(Map<String, dynamic> dailyCollection) async {
    final pdf = pw.Document();
    
    // Load fonts
    final regularFont = await PdfGoogleFonts.nunitoRegular();
    final boldFont = await PdfGoogleFonts.nunitoBold();
    
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(_margin),
        build: (pw.Context context) {
          return [
            _buildReportHeader('Daily Collection Report', null, regularFont, boldFont),
            pw.SizedBox(height: 20),
            _buildDailyCollectionHeader(dailyCollection, regularFont, boldFont),
            pw.SizedBox(height: 20),
            _buildDailyCollectionTable(dailyCollection['payments'] as List<Map<String, dynamic>>, regularFont, boldFont),
            pw.SizedBox(height: 20),
            _buildDailyCollectionSummary(dailyCollection, regularFont, boldFont),
          ];
        },
      ),
    );
    
    return await _savePdf(pdf, 'Daily_Collection_Report.pdf');
  }

  /// Export monthly collection report to PDF
  static Future<String> exportMonthlyCollectionPdf(Map<String, dynamic> monthlyCollection) async {
    final pdf = pw.Document();
    
    // Load fonts
    final regularFont = await PdfGoogleFonts.nunitoRegular();
    final boldFont = await PdfGoogleFonts.nunitoBold();
    
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(_margin),
        build: (pw.Context context) {
          return [
            _buildReportHeader('Monthly Collection Report', null, regularFont, boldFont),
            pw.SizedBox(height: 20),
            _buildMonthlyCollectionHeader(monthlyCollection, regularFont, boldFont),
            pw.SizedBox(height: 20),
            _buildMonthlyCollectionTable(monthlyCollection['dailyData'] as List<Map<String, dynamic>>, regularFont, boldFont),
            pw.SizedBox(height: 20),
            _buildMonthlyCollectionSummary(monthlyCollection, regularFont, boldFont),
          ];
        },
      ),
    );
    
    return await _savePdf(pdf, 'Monthly_Collection_Report.pdf');
  }

  /// Export academic year summary report to PDF
  static Future<String> exportAcademicYearPdf(List<Map<String, dynamic>> academicYearSummary) async {
    final pdf = pw.Document();
    
    // Load fonts
    final regularFont = await PdfGoogleFonts.nunitoRegular();
    final boldFont = await PdfGoogleFonts.nunitoBold();
    
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(_margin),
        build: (pw.Context context) {
          return [
            _buildReportHeader('Academic Year Summary Report', null, regularFont, boldFont),
            pw.SizedBox(height: 20),
            _buildAcademicYearTable(academicYearSummary, regularFont, boldFont),
            pw.SizedBox(height: 20),
            _buildAcademicYearSummary(academicYearSummary, regularFont, boldFont),
          ];
        },
      ),
    );
    
    return await _savePdf(pdf, 'Academic_Year_Report.pdf');
  }

  /// Build report header
  static pw.Widget _buildReportHeader(String title, Map<String, dynamic>? activeFee, pw.Font regularFont, pw.Font boldFont) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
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
        pw.Text(
          title,
          style: pw.TextStyle(
            font: boldFont,
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        if (activeFee != null) ...[
          pw.SizedBox(height: 5),
          pw.Text(
            'Academic Year: ${activeFee['academic_year']}',
            style: pw.TextStyle(
              font: regularFont,
              fontSize: 12,
            ),
          ),
        ],
        pw.SizedBox(height: 5),
        pw.Text(
          'Generated: ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}',
          style: pw.TextStyle(
            font: regularFont,
            fontSize: 10,
          ),
        ),
        pw.Divider(thickness: 2),
      ],
    );
  }

  /// Build paid students table
  static pw.Widget _buildPaidStudentsTable(List<Map<String, dynamic>> paidStudents, pw.Font regularFont, pw.Font boldFont) {
    return pw.TableHelper.fromTextArray(
      context: null,
      data: [
        // Header
        ['Student No.', 'Full Name', 'Course', 'Year', 'Campus', 'Receipt No.', 'Amount', 'Date Paid'],
        // Data rows
        ...paidStudents.map((student) => [
          student['studentNumber'],
          student['fullName'],
          student['course'],
          student['yearLevel'],
          student['campus'],
          student['receiptNumber'],
          '₱${(student['amount'] as double).toStringAsFixed(2)}',
          student['datePaid'],
        ]),
      ],
      headerStyle: pw.TextStyle(
        font: boldFont,
        fontSize: 10,
        fontWeight: pw.FontWeight.bold,
      ),
      headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
      cellStyle: pw.TextStyle(
        font: regularFont,
        fontSize: 9,
      ),
      cellAlignments: {
        6: pw.Alignment.centerRight, // Amount column
      },
      columnWidths: {
        0: const pw.FixedColumnWidth(80),  // Student No.
        1: const pw.FlexColumnWidth(2),    // Full Name
        2: const pw.FixedColumnWidth(60),  // Course
        3: const pw.FixedColumnWidth(40),  // Year
        4: const pw.FixedColumnWidth(60),  // Campus
        5: const pw.FixedColumnWidth(80),  // Receipt No.
        6: const pw.FixedColumnWidth(60),  // Amount
        7: const pw.FixedColumnWidth(70),  // Date Paid
      },
      border: pw.TableBorder.all(color: PdfColors.grey400),
      cellPadding: const pw.EdgeInsets.all(5),
    );
  }

  /// Build paid students summary
  static pw.Widget _buildPaidStudentsSummary(List<Map<String, dynamic>> paidStudents, pw.Font regularFont, pw.Font boldFont) {
    final totalAmount = paidStudents.fold<double>(0.0, (sum, student) => sum + (student['amount'] as double));
    
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Total Paid Students: ${paidStudents.length}',
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 12,
            ),
          ),
          pw.Text(
            'Total Amount: ₱${totalAmount.toStringAsFixed(2)}',
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  /// Build unpaid students table
  static pw.Widget _buildUnpaidStudentsTable(List<Map<String, dynamic>> unpaidStudents, pw.Font regularFont, pw.Font boldFont) {
    return pw.TableHelper.fromTextArray(
      context: null,
      data: [
        // Header
        ['Student No.', 'Full Name', 'Course', 'Year', 'Campus', 'Status'],
        // Data rows
        ...unpaidStudents.map((student) => [
          student['studentNumber'],
          student['fullName'],
          student['course'],
          student['yearLevel'],
          student['campus'],
          student['status'],
        ]),
      ],
      headerStyle: pw.TextStyle(
        font: boldFont,
        fontSize: 10,
        fontWeight: pw.FontWeight.bold,
      ),
      headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
      cellStyle: pw.TextStyle(
        font: regularFont,
        fontSize: 9,
      ),
      columnWidths: {
        0: const pw.FixedColumnWidth(80),  // Student No.
        1: const pw.FlexColumnWidth(2),    // Full Name
        2: const pw.FixedColumnWidth(60),  // Course
        3: const pw.FixedColumnWidth(40),  // Year
        4: const pw.FixedColumnWidth(60),  // Campus
        5: const pw.FixedColumnWidth(60),  // Status
      },
      border: pw.TableBorder.all(color: PdfColors.grey400),
      cellPadding: const pw.EdgeInsets.all(5),
    );
  }

  /// Build unpaid students summary
  static pw.Widget _buildUnpaidStudentsSummary(List<Map<String, dynamic>> unpaidStudents, pw.Font regularFont, pw.Font boldFont) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          pw.Text(
            'Total Unpaid Students: ${unpaidStudents.length}',
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  /// Build daily collection header
  static pw.Widget _buildDailyCollectionHeader(Map<String, dynamic> dailyCollection, pw.Font regularFont, pw.Font boldFont) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Date: ${dailyCollection['date']}',
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  /// Build daily collection table
  static pw.Widget _buildDailyCollectionTable(List<Map<String, dynamic>> payments, pw.Font regularFont, pw.Font boldFont) {
    return pw.TableHelper.fromTextArray(
      context: null,
      data: [
        // Header
        ['Receipt No.', 'Student Name', 'Amount', 'Date', 'Recorded By'],
        // Data rows
        ...payments.map((payment) => [
          payment['receiptNumber'],
          payment['studentName'],
          '₱${(payment['amount'] as double).toStringAsFixed(2)}',
          payment['date'],
          'User ${payment['recordedBy']}',
        ]),
      ],
      headerStyle: pw.TextStyle(
        font: boldFont,
        fontSize: 10,
        fontWeight: pw.FontWeight.bold,
      ),
      headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
      cellStyle: pw.TextStyle(
        font: regularFont,
        fontSize: 9,
      ),
      cellAlignments: {
        2: pw.Alignment.centerRight, // Amount column
      },
      columnWidths: {
        0: const pw.FixedColumnWidth(80),  // Receipt No.
        1: const pw.FlexColumnWidth(2),    // Student Name
        2: const pw.FixedColumnWidth(60),  // Amount
        3: const pw.FixedColumnWidth(70),  // Date
        4: const pw.FixedColumnWidth(60),  // Recorded By
      },
      border: pw.TableBorder.all(color: PdfColors.grey400),
      cellPadding: const pw.EdgeInsets.all(5),
    );
  }

  /// Build daily collection summary
  static pw.Widget _buildDailyCollectionSummary(Map<String, dynamic> dailyCollection, pw.Font regularFont, pw.Font boldFont) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Total Transactions: ${dailyCollection['totalTransactions']}',
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 12,
            ),
          ),
          pw.Text(
            'Total Amount: ₱${(dailyCollection['totalAmount'] as double).toStringAsFixed(2)}',
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  /// Build monthly collection header
  static pw.Widget _buildMonthlyCollectionHeader(Map<String, dynamic> monthlyCollection, pw.Font regularFont, pw.Font boldFont) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    final monthName = months[(monthlyCollection['month'] as int) - 1];
    
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Month: $monthName ${monthlyCollection['year']}',
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  /// Build monthly collection table
  static pw.Widget _buildMonthlyCollectionTable(List<Map<String, dynamic>> dailyData, pw.Font regularFont, pw.Font boldFont) {
    return pw.TableHelper.fromTextArray(
      context: null,
      data: [
        // Header
        ['Date', 'Transactions', 'Collection Amount'],
        // Data rows
        ...dailyData.map((day) => [
          day['date'],
          day['transactions'],
          '₱${(day['amount'] as double).toStringAsFixed(2)}',
        ]),
      ],
      headerStyle: pw.TextStyle(
        font: boldFont,
        fontSize: 10,
        fontWeight: pw.FontWeight.bold,
      ),
      headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
      cellStyle: pw.TextStyle(
        font: regularFont,
        fontSize: 9,
      ),
      cellAlignments: {
        1: pw.Alignment.center,      // Transactions column
        2: pw.Alignment.centerRight, // Amount column
      },
      columnWidths: {
        0: const pw.FixedColumnWidth(80),  // Date
        1: const pw.FixedColumnWidth(60),  // Transactions
        2: const pw.FixedColumnWidth(80),  // Collection Amount
      },
      border: pw.TableBorder.all(color: PdfColors.grey400),
      cellPadding: const pw.EdgeInsets.all(5),
    );
  }

  /// Build monthly collection summary
  static pw.Widget _buildMonthlyCollectionSummary(Map<String, dynamic> monthlyCollection, pw.Font regularFont, pw.Font boldFont) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Monthly Transactions: ${monthlyCollection['monthlyTransactions']}',
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 12,
            ),
          ),
          pw.Text(
            'Monthly Total: ₱${(monthlyCollection['monthlyTotal'] as double).toStringAsFixed(2)}',
            style: pw.TextStyle(
              font: boldFont,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  /// Build academic year table
  static pw.Widget _buildAcademicYearTable(List<Map<String, dynamic>> academicYearSummary, pw.Font regularFont, pw.Font boldFont) {
    return pw.TableHelper.fromTextArray(
      context: null,
      data: [
        // Header
        ['Academic Year', 'Total Students', 'Paid Students', 'Unpaid Students', 'Collection Amount', 'Payment Rate'],
        // Data rows
        ...academicYearSummary.map((year) => [
          year['academicYear'],
          year['totalStudents'],
          year['paidStudents'],
          year['unpaidStudents'],
          '₱${(year['collectionAmount'] as double).toStringAsFixed(2)}',
          '${(year['paymentRate'] as double).toStringAsFixed(1)}%',
        ]),
      ],
      headerStyle: pw.TextStyle(
        font: boldFont,
        fontSize: 10,
        fontWeight: pw.FontWeight.bold,
      ),
      headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
      cellStyle: pw.TextStyle(
        font: regularFont,
        fontSize: 9,
      ),
      cellAlignments: {
        1: pw.Alignment.center,      // Total Students
        2: pw.Alignment.center,      // Paid Students
        3: pw.Alignment.center,      // Unpaid Students
        4: pw.Alignment.centerRight, // Collection Amount
        5: pw.Alignment.center,      // Payment Rate
      },
      columnWidths: {
        0: const pw.FixedColumnWidth(80),  // Academic Year
        1: const pw.FixedColumnWidth(60),  // Total Students
        2: const pw.FixedColumnWidth(60),  // Paid Students
        3: const pw.FixedColumnWidth(60),  // Unpaid Students
        4: const pw.FixedColumnWidth(80),  // Collection Amount
        5: const pw.FixedColumnWidth(60),  // Payment Rate
      },
      border: pw.TableBorder.all(color: PdfColors.grey400),
      cellPadding: const pw.EdgeInsets.all(5),
    );
  }

  /// Build academic year summary
  static pw.Widget _buildAcademicYearSummary(List<Map<String, dynamic>> academicYearSummary, pw.Font regularFont, pw.Font boldFont) {
    final totalStudents = academicYearSummary.fold<int>(0, (sum, year) => sum + (year['totalStudents'] as int));
    final totalPaid = academicYearSummary.fold<int>(0, (sum, year) => sum + (year['paidStudents'] as int));
    final totalCollection = academicYearSummary.fold<double>(0.0, (sum, year) => sum + (year['collectionAmount'] as double));
    
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Total Academic Years: ${academicYearSummary.length}',
                style: pw.TextStyle(
                  font: boldFont,
                  fontSize: 12,
                ),
              ),
              pw.Text(
                'Total Collection: ₱${totalCollection.toStringAsFixed(2)}',
                style: pw.TextStyle(
                  font: boldFont,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 5),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Text(
                'Overall Payment Rate: ${totalStudents > 0 ? (totalPaid / totalStudents * 100).toStringAsFixed(1) : '0.0'}%',
                style: pw.TextStyle(
                  font: boldFont,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Save PDF to local storage
  static Future<String> _savePdf(pw.Document pdf, String filename) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final reportsDir = Directory('${directory.path}/PTCPAY/Reports');
      
      // Create directory if it doesn't exist
      if (!await reportsDir.exists()) {
        await reportsDir.create(recursive: true);
      }
      
      final file = File('${reportsDir.path}/$filename');
      final pdfBytes = await pdf.save();
      await file.writeAsBytes(pdfBytes);
      
      return file.path;
    } catch (e) {
      throw Exception('Failed to save PDF: $e');
    }
  }

  /// Get reports directory path
  static Future<String> getReportsDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final reportsDir = Directory('${directory.path}/PTCPAY/Reports');
    
    if (!await reportsDir.exists()) {
      await reportsDir.create(recursive: true);
    }
    
    return reportsDir.path;
  }
}
