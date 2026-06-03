/// Payment verification model for PTCPAY application
class PaymentVerification {
  final int studentId;
  final String studentNo;
  final String studentName;
  final String course;
  final String yearLevel;
  final String campus;
  
  final String paymentStatus;
  final String? receiptNo;
  final double? amount;
  final String? paymentDate;
  final String? academicYear;
  final String? recordedBy;

  const PaymentVerification({
    required this.studentId,
    required this.studentNo,
    required this.studentName,
    required this.course,
    required this.yearLevel,
    required this.campus,
    required this.paymentStatus,
    this.receiptNo,
    this.amount,
    this.paymentDate,
    this.academicYear,
    this.recordedBy,
  });

  /// Create PaymentVerification from database map
  factory PaymentVerification.fromMap(Map<String, dynamic> map) {
    return PaymentVerification(
      studentId: map['student_id']?.toInt() ?? 0,
      studentNo: map['student_no'] ?? '',
      studentName: map['student_name'] ?? '',
      course: map['course'] ?? '',
      yearLevel: map['year_level'] ?? '',
      campus: map['campus'] ?? '',
      paymentStatus: map['payment_status'] ?? 'UNPAID',
      receiptNo: map['receipt_no'],
      amount: map['amount']?.toDouble(),
      paymentDate: map['payment_date'],
      academicYear: map['academic_year'],
      recordedBy: map['recorded_by'],
    );
  }

  /// Convert PaymentVerification to database map
  Map<String, dynamic> toMap() {
    return {
      'student_id': studentId,
      'student_no': studentNo,
      'student_name': studentName,
      'course': course,
      'year_level': yearLevel,
      'campus': campus,
      'payment_status': paymentStatus,
      'receipt_no': receiptNo,
      'amount': amount,
      'payment_date': paymentDate,
      'academic_year': academicYear,
      'recorded_by': recordedBy,
    };
  }

  /// Create a copy with updated values
  PaymentVerification copyWith({
    int? studentId,
    String? studentNo,
    String? studentName,
    String? course,
    String? yearLevel,
    String? campus,
    String? paymentStatus,
    String? receiptNo,
    double? amount,
    String? paymentDate,
    String? academicYear,
    String? recordedBy,
  }) {
    return PaymentVerification(
      studentId: studentId ?? this.studentId,
      studentNo: studentNo ?? this.studentNo,
      studentName: studentName ?? this.studentName,
      course: course ?? this.course,
      yearLevel: yearLevel ?? this.yearLevel,
      campus: campus ?? this.campus,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      receiptNo: receiptNo ?? this.receiptNo,
      amount: amount ?? this.amount,
      paymentDate: paymentDate ?? this.paymentDate,
      academicYear: academicYear ?? this.academicYear,
      recordedBy: recordedBy ?? this.recordedBy,
    );
  }

  /// Check if student is paid
  bool get isPaid => paymentStatus.toUpperCase() == 'PAID';

  /// Check if student is unpaid
  bool get isUnpaid => paymentStatus.toUpperCase() == 'UNPAID';

  /// Get formatted amount with currency symbol
  String get formattedAmount {
    if (amount == null) return '₱0';
    return '₱${amount!.toStringAsFixed(2)}';
  }

  /// Get status display color
  String get statusColor {
    switch (paymentStatus.toUpperCase()) {
      case 'PAID':
        return '#10B981'; // Green
      case 'UNPAID':
        return '#EF4444'; // Red
      default:
        return '#6B7280'; // Gray
    }
  }

  /// Format payment date for display
  String get formattedPaymentDate {
    if (paymentDate == null) return 'N/A';
    try {
      final date = DateTime.parse(paymentDate!);
      return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
    } catch (e) {
      return paymentDate!;
    }
  }

  /// Create unpaid verification for student
  factory PaymentVerification.unpaid({
    required int studentId,
    required String studentNo,
    required String studentName,
    required String course,
    required String yearLevel,
    required String campus,
  }) {
    return PaymentVerification(
      studentId: studentId,
      studentNo: studentNo,
      studentName: studentName,
      course: course,
      yearLevel: yearLevel,
      campus: campus,
      paymentStatus: 'UNPAID',
    );
  }

  /// Create paid verification for student
  factory PaymentVerification.paid({
    required int studentId,
    required String studentNo,
    required String studentName,
    required String course,
    required String yearLevel,
    required String campus,
    required String receiptNo,
    required double amount,
    required String paymentDate,
    required String academicYear,
    required String recordedBy,
  }) {
    return PaymentVerification(
      studentId: studentId,
      studentNo: studentNo,
      studentName: studentName,
      course: course,
      yearLevel: yearLevel,
      campus: campus,
      paymentStatus: 'PAID',
      receiptNo: receiptNo,
      amount: amount,
      paymentDate: paymentDate,
      academicYear: academicYear,
      recordedBy: recordedBy,
    );
  }

  @override
  String toString() {
    return 'PaymentVerification(studentId: $studentId, studentNo: $studentNo, studentName: $studentName, paymentStatus: $paymentStatus)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentVerification &&
        other.studentId == studentId &&
        other.studentNo == studentNo &&
        other.studentName == studentName &&
        other.paymentStatus == paymentStatus;
  }

  @override
  int get hashCode {
    return Object.hash(
      studentId,
      studentNo,
      studentName,
      paymentStatus,
    );
  }
}
