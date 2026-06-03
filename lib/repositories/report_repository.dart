import '../core/database/database_helper.dart';

/// Report repository for PTCPAY application
class ReportRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  /// Get dashboard statistics
  Future<Map<String, dynamic>> getDashboardStatistics() async {
    try {
      final db = await _databaseHelper.database;
      
      // Get total students
      final studentsResult = await db.rawQuery('SELECT COUNT(*) as total FROM students');
      final totalStudents = studentsResult.first['total'] as int;
      
      // Get active fee
      final feeResult = await db.query('fees', where: 'status = ?', whereArgs: ['ACTIVE'], limit: 1);
      final activeFee = feeResult.isNotEmpty ? feeResult.first : null;
      
      if (activeFee == null) {
        return {
          'totalStudents': totalStudents,
          'paidStudents': 0,
          'unpaidStudents': totalStudents,
          'totalCollection': 0.0,
          'todayCollection': 0.0,
          'monthlyCollection': 0.0,
          'activeFee': null,
        };
      }
      
      // Get paid students count
      final paidResult = await db.rawQuery(
        'SELECT COUNT(DISTINCT student_id) as paid FROM payments WHERE fee_id = ?',
        [activeFee['id']]
      );
      final paidStudents = paidResult.first['paid'] as int;
      
      // Get total collection
      final totalCollectionResult = await db.rawQuery(
        'SELECT SUM(amount) as total FROM payments WHERE fee_id = ?',
        [activeFee['id']]
      );
      final totalCollection = (totalCollectionResult.first['total'] as num?)?.toDouble() ?? 0.0;
      
      // Get today's collection
      final today = DateTime.now();
      final todayString = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      final todayCollectionResult = await db.rawQuery(
        'SELECT SUM(amount) as total FROM payments WHERE fee_id = ? AND DATE(payment_date) = ?',
        [activeFee['id'], todayString]
      );
      final todayCollection = (todayCollectionResult.first['total'] as num?)?.toDouble() ?? 0.0;
      
      // Get monthly collection
      final monthlyCollectionResult = await db.rawQuery(
        'SELECT SUM(amount) as total FROM payments WHERE fee_id = ? AND strftime("%Y-%m", payment_date) = ?',
        [activeFee['id'], '${today.year}-${today.month.toString().padLeft(2, '0')}']
      );
      final monthlyCollection = (monthlyCollectionResult.first['total'] as num?)?.toDouble() ?? 0.0;
      
      return {
        'totalStudents': totalStudents,
        'paidStudents': paidStudents,
        'unpaidStudents': totalStudents - paidStudents,
        'totalCollection': totalCollection,
        'todayCollection': todayCollection,
        'monthlyCollection': monthlyCollection,
        'activeFee': activeFee,
      };
    } catch (e) {
      throw Exception('Failed to get dashboard statistics: $e');
    }
  }

  /// Get paid students report
  Future<List<Map<String, dynamic>>> getPaidStudentsReport() async {
    try {
      final db = await _databaseHelper.database;
      
      // Get active fee
      final feeResult = await db.query('fees', where: 'status = ?', whereArgs: ['ACTIVE'], limit: 1);
      final activeFee = feeResult.isNotEmpty ? feeResult.first : null;
      
      if (activeFee == null) {
        return [];
      }
      
      // Get paid students with their payment details
      final result = await db.rawQuery('''
        SELECT 
          s.student_number,
          s.firstname,
          s.lastname,
          s.course,
          s.year_level,
          s.campus,
          p.receipt_no,
          p.amount,
          p.payment_date,
          p.created_by
        FROM students s
        INNER JOIN payments p ON s.id = p.student_id
        WHERE p.fee_id = ?
        ORDER BY p.payment_date DESC
      ''', [activeFee['id']]);
      
      return result.map((row) => {
        'studentNumber': row['student_number'] as String,
        'fullName': '${row['firstname']} ${row['lastname']}',
        'course': row['course'] as String,
        'yearLevel': row['year_level'] as String,
        'campus': row['campus'] as String,
        'receiptNumber': row['receipt_no'] as String,
        'amount': (row['amount'] as double),
        'datePaid': row['payment_date'] as String,
        'recordedBy': row['created_by'] as int,
      }).toList();
    } catch (e) {
      throw Exception('Failed to get paid students report: $e');
    }
  }

  /// Get unpaid students report
  Future<List<Map<String, dynamic>>> getUnpaidStudentsReport() async {
    try {
      final db = await _databaseHelper.database;
      
      // Get active fee
      final feeResult = await db.query('fees', where: 'status = ?', whereArgs: ['ACTIVE'], limit: 1);
      final activeFee = feeResult.isNotEmpty ? feeResult.first : null;
      
      if (activeFee == null) {
        return [];
      }
      
      // Get students who haven't paid for the active fee
      final result = await db.rawQuery('''
        SELECT 
          s.student_number,
          s.firstname,
          s.lastname,
          s.course,
          s.year_level,
          s.campus
        FROM students s
        WHERE s.id NOT IN (
          SELECT DISTINCT student_id FROM payments WHERE fee_id = ?
        )
        ORDER BY s.lastname, s.firstname
      ''', [activeFee['id']]);
      
      return result.map((row) => {
        'studentNumber': row['student_number'] as String,
        'fullName': '${row['firstname']} ${row['lastname']}',
        'course': row['course'] as String,
        'yearLevel': row['year_level'] as String,
        'campus': row['campus'] as String,
        'status': 'UNPAID',
      }).toList();
    } catch (e) {
      throw Exception('Failed to get unpaid students report: $e');
    }
  }

  /// Get daily collection report
  Future<Map<String, dynamic>> getDailyCollectionReport(DateTime date) async {
    try {
      final db = await _databaseHelper.database;
      final dateString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      
      // Get payments for the specific date
      final result = await db.rawQuery('''
        SELECT 
          p.receipt_no,
          s.firstname,
          s.lastname,
          p.amount,
          p.payment_date,
          p.created_by
        FROM payments p
        INNER JOIN students s ON p.student_id = s.id
        WHERE DATE(p.payment_date) = ?
        ORDER BY p.payment_date DESC
      ''', [dateString]);
      
      final payments = result.map((row) => {
        'receiptNumber': row['receipt_no'] as String,
        'studentName': '${row['firstname']} ${row['lastname']}',
        'amount': (row['amount'] as num?)?.toDouble() ?? 0.0,
        'date': row['payment_date'] as String,
        'recordedBy': row['created_by'] as int,
      }).toList();
      
      // Calculate totals
      final totalTransactions = payments.length;
      final totalAmount = payments.fold<double>(
        0.0,
        (sum, payment) => sum + ((payment['amount'] as num?)?.toDouble() ?? 0.0),
      );
      
      return {
        'date': dateString,
        'payments': payments,
        'totalTransactions': totalTransactions,
        'totalAmount': totalAmount,
      };
    } catch (e) {
      throw Exception('Failed to get daily collection report: $e');
    }
  }

  /// Get monthly collection report
  Future<Map<String, dynamic>> getMonthlyCollectionReport(int year, int month) async {
    try {
      final db = await _databaseHelper.database;
      final monthString = '$year-${month.toString().padLeft(2, '0')}';
      
      // Get payments for the specific month
      final result = await db.rawQuery('''
        SELECT 
          DATE(payment_date) as date,
          COUNT(*) as transactions,
          SUM(amount) as amount
        FROM payments
        WHERE strftime("%Y-%m", payment_date) = ?
        GROUP BY DATE(payment_date)
        ORDER BY date
      ''', [monthString]);
      
      final dailyData = result.map((row) => {
        'date': row['date'] as String,
        'transactions': (row['transactions'] as num?)?.toInt() ?? 0,
        'amount': (row['amount'] as num?)?.toDouble() ?? 0.0,
      }).toList();
      
      // Calculate monthly total
      final monthlyTotal = dailyData.fold<double>(
        0.0,
        (sum, day) => sum + ((day['amount'] as num?)?.toDouble() ?? 0.0),
      );
      final monthlyTransactions = dailyData.fold<int>(
        0,
        (sum, day) => sum + ((day['transactions'] as num?)?.toInt() ?? 0),
      );
      
      return {
        'year': year,
        'month': month,
        'dailyData': dailyData,
        'monthlyTotal': monthlyTotal,
        'monthlyTransactions': monthlyTransactions,
      };
    } catch (e) {
      throw Exception('Failed to get monthly collection report: $e');
    }
  }

  /// Get academic year summary report
  Future<List<Map<String, dynamic>>> getAcademicYearSummaryReport() async {
    try {
      final db = await _databaseHelper.database;
      
      // Get all fees with their payment summaries
      final result = await db.rawQuery('''
        SELECT 
          f.id,
          f.academic_year,
          f.amount as fee_amount,
          f.status,
          COUNT(DISTINCT p.student_id) as paid_students,
          COALESCE(SUM(p.amount), 0) as collection_amount,
          (SELECT COUNT(*) FROM students) as total_students
        FROM fees f
        LEFT JOIN payments p ON f.id = p.fee_id
        GROUP BY f.id, f.academic_year, f.amount, f.status
        ORDER BY f.academic_year DESC
      ''');
      
      return result.map((row) {
        final totalStudents = row['total_students'] as int;
        final paidStudents = (row['paid_students'] as int?) ?? 0;
        final unpaidStudents = totalStudents - paidStudents;
        
        return {
          'academicYear': row['academic_year'] as String,
          'totalStudents': totalStudents,
          'paidStudents': paidStudents,
          'unpaidStudents': unpaidStudents,
          'collectionAmount': (row['collection_amount'] as double?) ?? 0.0,
          'feeAmount': (row['fee_amount'] as double?) ?? 0.0,
          'status': row['status'] as String,
          'paymentRate': totalStudents > 0 ? (paidStudents / totalStudents * 100) : 0.0,
        };
      }).toList();
    } catch (e) {
      throw Exception('Failed to get academic year summary report: $e');
    }
  }

  /// Get available academic years for filters
  Future<List<String>> getAvailableAcademicYears() async {
    try {
      final db = await _databaseHelper.database;
      final result = await db.query('fees', columns: ['academic_year'], distinct: true, orderBy: 'academic_year DESC');
      return result.map((row) => row['academic_year'] as String).toList();
    } catch (e) {
      throw Exception('Failed to get available academic years: $e');
    }
  }

  /// Search paid students
  Future<List<Map<String, dynamic>>> searchPaidStudents(String query) async {
    try {
      final db = await _databaseHelper.database;
      
      // Get active fee
      final feeResult = await db.query('fees', where: 'status = ?', whereArgs: ['ACTIVE'], limit: 1);
      final activeFee = feeResult.isNotEmpty ? feeResult.first : null;
      
      if (activeFee == null) {
        return [];
      }
      
      final searchPattern = '%$query%';
      final result = await db.rawQuery('''
        SELECT 
          s.student_number,
          s.firstname,
          s.lastname,
          s.course,
          s.year_level,
          s.campus,
          p.receipt_no,
          p.amount,
          p.payment_date,
          p.created_by
        FROM students s
        INNER JOIN payments p ON s.id = p.student_id
        WHERE p.fee_id = ? AND (
          s.student_number LIKE ? OR
          s.firstname LIKE ? OR
          s.lastname LIKE ? OR
          p.receipt_no LIKE ?
        )
        ORDER BY p.payment_date DESC
      ''', [activeFee['id'], searchPattern, searchPattern, searchPattern, searchPattern]);
      
      return result.map((row) => {
        'studentNumber': row['student_number'] as String,
        'fullName': '${row['firstname']} ${row['lastname']}',
        'course': row['course'] as String,
        'yearLevel': row['year_level'] as String,
        'campus': row['campus'] as String,
        'receiptNumber': row['receipt_no'] as String,
        'amount': (row['amount'] as double),
        'datePaid': row['payment_date'] as String,
        'recordedBy': row['created_by'] as int,
      }).toList();
    } catch (e) {
      throw Exception('Failed to search paid students: $e');
    }
  }

  /// Search unpaid students
  Future<List<Map<String, dynamic>>> searchUnpaidStudents(String query) async {
    try {
      final db = await _databaseHelper.database;
      
      // Get active fee
      final feeResult = await db.query('fees', where: 'status = ?', whereArgs: ['ACTIVE'], limit: 1);
      final activeFee = feeResult.isNotEmpty ? feeResult.first : null;
      
      if (activeFee == null) {
        return [];
      }
      
      final searchPattern = '%$query%';
      final result = await db.rawQuery('''
        SELECT 
          s.student_number,
          s.firstname,
          s.lastname,
          s.course,
          s.year_level,
          s.campus
        FROM students s
        WHERE s.id NOT IN (
          SELECT DISTINCT student_id FROM payments WHERE fee_id = ?
        ) AND (
          s.student_number LIKE ? OR
          s.firstname LIKE ? OR
          s.lastname LIKE ?
        )
        ORDER BY s.lastname, s.firstname
      ''', [activeFee['id'], searchPattern, searchPattern, searchPattern]);
      
      return result.map((row) => {
        'studentNumber': row['student_number'] as String,
        'fullName': '${row['firstname']} ${row['lastname']}',
        'course': row['course'] as String,
        'yearLevel': row['year_level'] as String,
        'campus': row['campus'] as String,
        'status': 'UNPAID',
      }).toList();
    } catch (e) {
      throw Exception('Failed to search unpaid students: $e');
    }
  }
}
