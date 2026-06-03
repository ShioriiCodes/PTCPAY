import '../core/database/database_helper.dart';
import '../models/payment_model.dart';
import '../models/payment_verification_model.dart';

/// Repository for payment database operations
class PaymentRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  /// Create a new payment
  Future<Payment?> createPayment(Payment payment) async {
    try {
      final db = await _databaseHelper.database;
      
      // Check if receipt number already exists
      final existingPayment = await getPaymentByReceiptNo(payment.receiptNo);
      if (existingPayment != null) {
        return null; // Receipt number already exists
      }

      final id = await db.insert(
        'payments',
        payment.toMap(),
      );

      return payment.copyWith(id: id);
    } catch (e) {
      throw Exception('Failed to create payment: $e');
    }
  }

  /// Get all payments
  Future<List<Payment>> getAllPayments() async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'payments',
        orderBy: 'created_at DESC',
      );
      
      return List.generate(maps.length, (i) {
        return Payment.fromMap(maps[i]);
      });
    } catch (e) {
      throw Exception('Failed to get all payments: $e');
    }
  }

  /// Get payment by ID
  Future<Payment?> getPaymentById(int paymentId) async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'payments',
        where: 'id = ?',
        whereArgs: [paymentId],
        limit: 1,
      );
      
      if (maps.isNotEmpty) {
        return Payment.fromMap(maps.first);
      }
      
      return null;
    } catch (e) {
      throw Exception('Failed to get payment by ID: $e');
    }
  }

  /// Get payment by receipt number
  Future<Payment?> getPaymentByReceiptNo(String receiptNo) async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'payments',
        where: 'receipt_no = ?',
        whereArgs: [receiptNo],
        limit: 1,
      );
      
      if (maps.isNotEmpty) {
        return Payment.fromMap(maps.first);
      }
      
      return null;
    } catch (e) {
      throw Exception('Failed to get payment by receipt number: $e');
    }
  }

  /// Get payments by student ID
  Future<List<Payment>> getPaymentsByStudent(int studentId) async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'payments',
        where: 'student_id = ?',
        whereArgs: [studentId],
        orderBy: 'created_at DESC',
      );
      
      return List.generate(maps.length, (i) {
        return Payment.fromMap(maps[i]);
      });
    } catch (e) {
      throw Exception('Failed to get payments by student: $e');
    }
  }

  /// Check if student has paid for active fee
  Future<Payment?> checkStudentPayment(int studentId, int feeId) async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'payments',
        where: 'student_id = ? AND fee_id = ?',
        whereArgs: [studentId, feeId],
        limit: 1,
      );
      
      if (maps.isNotEmpty) {
        return Payment.fromMap(maps.first);
      }
      
      return null;
    } catch (e) {
      throw Exception('Failed to check student payment: $e');
    }
  }

  /// Generate next receipt number
  Future<String> generateReceiptNumber() async {
    try {
      final db = await _databaseHelper.database;
      final currentYear = DateTime.now().year;
      
      // Get the highest sequence number for current year
      final result = await db.rawQuery('''
        SELECT MAX(CAST(SUBSTR(receipt_no, 12) AS INTEGER)) as max_sequence
        FROM payments
        WHERE receipt_no LIKE 'PTC-$currentYear-%'
      ''');
      
      int maxSequence = 0;
      if (result.isNotEmpty && result.first['max_sequence'] != null) {
        maxSequence = result.first['max_sequence'] as int;
      }
      
      final nextSequence = maxSequence + 1;
      return Payment.generateReceiptNumber(nextSequence);
    } catch (e) {
      throw Exception('Failed to generate receipt number: $e');
    }
  }

  /// Get today's collection
  Future<double> getTodayCollection() async {
    try {
      final db = await _databaseHelper.database;
      final today = DateTime.now();
      final todayString = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      
      final result = await db.rawQuery('''
        SELECT SUM(amount) as total
        FROM payments
        WHERE payment_date = ?
      ''', [todayString]);
      
      if (result.isNotEmpty && result.first['total'] != null) {
        return (result.first['total'] as num).toDouble();
      }
      
      return 0.0;
    } catch (e) {
      throw Exception('Failed to get today\'s collection: $e');
    }
  }

  /// Get monthly collection
  Future<double> getMonthlyCollection() async {
    try {
      final db = await _databaseHelper.database;
      final now = DateTime.now();
      final monthString = '${now.year}-${now.month.toString().padLeft(2, '0')}';
      
      final result = await db.rawQuery('''
        SELECT SUM(amount) as total
        FROM payments
        WHERE payment_date LIKE '$monthString-%'
      ''');
      
      if (result.isNotEmpty && result.first['total'] != null) {
        return (result.first['total'] as num).toDouble();
      }
      
      return 0.0;
    } catch (e) {
      throw Exception('Failed to get monthly collection: $e');
    }
  }

  /// Get total collection
  Future<double> getTotalCollection() async {
    try {
      final db = await _databaseHelper.database;
      final result = await db.rawQuery('''
        SELECT SUM(amount) as total
        FROM payments
      ''');
      
      if (result.isNotEmpty && result.first['total'] != null) {
        return (result.first['total'] as num).toDouble();
      }
      
      return 0.0;
    } catch (e) {
      throw Exception('Failed to get total collection: $e');
    }
  }

  /// Get payment count by status
  Future<Map<String, int>> getPaymentCountByStatus() async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT payment_status, COUNT(*) as count
        FROM payments
        GROUP BY payment_status
      ''');
      
      final Map<String, int> result = {};
      for (final map in maps) {
        result[map['payment_status'] as String] = map['count'] as int;
      }
      
      return result;
    } catch (e) {
      throw Exception('Failed to get payment count by status: $e');
    }
  }

  /// Get total payment count
  Future<int> getTotalPaymentCount() async {
    try {
      final db = await _databaseHelper.database;
      final result = await db.rawQuery('SELECT COUNT(*) as count FROM payments');
      
      return result.first['count'] as int;
    } catch (e) {
      throw Exception('Failed to get total payment count: $e');
    }
  }

  /// Search payments with filters
  Future<List<Payment>> searchPayments({
    String? studentNumber,
    String? studentName,
    String? receiptNo,
    String? paymentStatus,
    String? paymentDate,
  }) async {
    try {
      final db = await _databaseHelper.database;
      
      String whereClause = '';
      List<dynamic> whereArgs = [];
      
      if (studentNumber != null && studentNumber.isNotEmpty) {
        whereClause += 's.student_number LIKE ?';
        whereArgs.add('%$studentNumber%');
      }
      
      if (studentName != null && studentName.isNotEmpty) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += '(s.firstname LIKE ? OR s.lastname LIKE ?)';
        whereArgs.add('%$studentName%');
        whereArgs.add('%$studentName%');
      }
      
      if (receiptNo != null && receiptNo.isNotEmpty) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'p.receipt_no LIKE ?';
        whereArgs.add('%$receiptNo%');
      }
      
      if (paymentStatus != null && paymentStatus.isNotEmpty) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'p.payment_status = ?';
        whereArgs.add(paymentStatus);
      }
      
      if (paymentDate != null && paymentDate.isNotEmpty) {
        if (whereClause.isNotEmpty) whereClause += ' AND ';
        whereClause += 'p.payment_date = ?';
        whereArgs.add(paymentDate);
      }
      
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT p.*, s.student_number, s.firstname, s.lastname, f.academic_year
        FROM payments p
        INNER JOIN students s ON p.student_id = s.id
        INNER JOIN fees f ON p.fee_id = f.id
        ${whereClause.isNotEmpty ? 'WHERE $whereClause' : ''}
        ORDER BY p.created_at DESC
      ''', whereArgs);
      
      return List.generate(maps.length, (i) {
        return Payment.fromMap(maps[i]);
      });
    } catch (e) {
      throw Exception('Failed to search payments: $e');
    }
  }

  /// Get payment statistics
  Future<Map<String, dynamic>> getPaymentStatistics() async {
    try {
      final db = await _databaseHelper.database;
      
      final result = await db.rawQuery('''
        SELECT 
          COUNT(*) as total_payments,
          SUM(amount) as total_collection,
          COUNT(CASE WHEN payment_status = 'PAID' THEN 1 END) as paid_count,
          COUNT(CASE WHEN payment_status = 'PARTIAL' THEN 1 END) as partial_count,
          COUNT(CASE WHEN payment_status = 'REFUNDED' THEN 1 END) as refunded_count,
          COUNT(CASE WHEN payment_status = 'VOID' THEN 1 END) as void_count
        FROM payments
      ''');
      
      if (result.isNotEmpty) {
        final row = result.first;
        return {
          'totalPayments': row['total_payments'] as int,
          'totalCollection': (row['total_collection'] as num?)?.toDouble() ?? 0.0,
          'paidCount': row['paid_count'] as int,
          'partialCount': row['partial_count'] as int,
          'refundedCount': row['refunded_count'] as int,
          'voidCount': row['void_count'] as int,
        };
      }
      
      return {
        'totalPayments': 0,
        'totalCollection': 0.0,
        'paidCount': 0,
        'partialCount': 0,
        'refundedCount': 0,
        'voidCount': 0,
      };
    } catch (e) {
      throw Exception('Failed to get payment statistics: $e');
    }
  }

  /// Verify student payment for active fee
  Future<PaymentVerification?> verifyStudentPayment(int studentId) async {
    try {
      final db = await _databaseHelper.database;
      
      // Get student information
      final studentResult = await db.query(
        'students',
        where: 'id = ?',
        whereArgs: [studentId],
        limit: 1,
      );
      
      if (studentResult.isEmpty) {
        return null; // Student not found
      }
      
      final student = studentResult.first;
      
      // Get active fee
      final feeResult = await db.query(
        'fees',
        where: 'status = ?',
        whereArgs: ['ACTIVE'],
        limit: 1,
      );
      
      if (feeResult.isEmpty) {
        return null; // No active fee
      }
      
      final activeFee = feeResult.first;
      
      // Check if student has paid for active fee
      final paymentResult = await db.query(
        'payments',
        where: 'student_id = ? AND fee_id = ?',
        whereArgs: [studentId, activeFee['id']],
        limit: 1,
      );
      
      if (paymentResult.isNotEmpty) {
        // Student has paid
        final payment = paymentResult.first;
        return PaymentVerification.paid(
          studentId: student['id'] as int,
          studentNo: student['student_number'] as String,
          studentName: '${student['firstname'] as String} ${student['lastname'] as String}',
          course: student['course'] as String,
          yearLevel: student['year_level'] as String,
          campus: student['campus'] as String,
          receiptNo: payment['receipt_no'] as String,
          amount: payment['amount'] as double,
          paymentDate: payment['payment_date'] as String,
          academicYear: activeFee['academic_year'] as String,
          recordedBy: payment['created_by'].toString(),
        );
      } else {
        // Student has not paid
        return PaymentVerification.unpaid(
          studentId: student['id'] as int,
          studentNo: student['student_number'] as String,
          studentName: '${student['firstname'] as String} ${student['lastname'] as String}',
          course: student['course'] as String,
          yearLevel: student['year_level'] as String,
          campus: student['campus'] as String,
        );
      }
    } catch (e) {
      throw Exception('Failed to verify student payment: $e');
    }
  }

  /// Get student payment history
  Future<List<Payment>> getStudentPaymentHistory(int studentId) async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'payments',
        where: 'student_id = ?',
        whereArgs: [studentId],
        orderBy: 'created_at DESC',
      );
      
      return List.generate(maps.length, (i) {
        return Payment.fromMap(maps[i]);
      });
    } catch (e) {
      throw Exception('Failed to get student payment history: $e');
    }
  }

  /// Get latest student payment
  Future<Payment?> getLatestStudentPayment(int studentId) async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'payments',
        where: 'student_id = ?',
        whereArgs: [studentId],
        orderBy: 'created_at DESC',
        limit: 1,
      );
      
      if (maps.isNotEmpty) {
        return Payment.fromMap(maps.first);
      }
      
      return null;
    } catch (e) {
      throw Exception('Failed to get latest student payment: $e');
    }
  }
}
