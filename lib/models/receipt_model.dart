/// Receipt model for PTCPAY application
class Receipt {
  final String receiptNo;
  final String studentNo;
  final String studentName;
  final String course;
  final String yearLevel;
  final String campus;
  final String academicYear;
  final double amount;
  final String paymentDate;
  final String paymentStatus;
  final String recordedBy;
  final String generatedDate;

  const Receipt({
    required this.receiptNo,
    required this.studentNo,
    required this.studentName,
    required this.course,
    required this.yearLevel,
    required this.campus,
    required this.academicYear,
    required this.amount,
    required this.paymentDate,
    required this.paymentStatus,
    required this.recordedBy,
    required this.generatedDate,
  });

  /// Create Receipt from Payment model
  factory Receipt.fromPayment({
    required String receiptNo,
    required String studentNo,
    required String studentName,
    required String course,
    required String yearLevel,
    required String campus,
    required String academicYear,
    required double amount,
    required String paymentDate,
    required String paymentStatus,
    required String recordedBy,
  }) {
    return Receipt(
      receiptNo: receiptNo,
      studentNo: studentNo,
      studentName: studentName,
      course: course,
      yearLevel: yearLevel,
      campus: campus,
      academicYear: academicYear,
      amount: amount,
      paymentDate: paymentDate,
      paymentStatus: paymentStatus,
      recordedBy: recordedBy,
      generatedDate: DateTime.now().toIso8601String(),
    );
  }

  /// Create Receipt from database map
  factory Receipt.fromMap(Map<String, dynamic> map) {
    return Receipt(
      receiptNo: map['receipt_no'] ?? '',
      studentNo: map['student_no'] ?? '',
      studentName: map['student_name'] ?? '',
      course: map['course'] ?? '',
      yearLevel: map['year_level'] ?? '',
      campus: map['campus'] ?? '',
      academicYear: map['academic_year'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      paymentDate: map['payment_date'] ?? '',
      paymentStatus: map['payment_status'] ?? '',
      recordedBy: map['recorded_by'] ?? '',
      generatedDate: map['generated_date'] ?? DateTime.now().toIso8601String(),
    );
  }

  /// Convert Receipt to database map
  Map<String, dynamic> toMap() {
    return {
      'receipt_no': receiptNo,
      'student_no': studentNo,
      'student_name': studentName,
      'course': course,
      'year_level': yearLevel,
      'campus': campus,
      'academic_year': academicYear,
      'amount': amount,
      'payment_date': paymentDate,
      'payment_status': paymentStatus,
      'recorded_by': recordedBy,
      'generated_date': generatedDate,
    };
  }

  /// Create a copy with updated values
  Receipt copyWith({
    String? receiptNo,
    String? studentNo,
    String? studentName,
    String? course,
    String? yearLevel,
    String? campus,
    String? academicYear,
    double? amount,
    String? paymentDate,
    String? paymentStatus,
    String? recordedBy,
    String? generatedDate,
  }) {
    return Receipt(
      receiptNo: receiptNo ?? this.receiptNo,
      studentNo: studentNo ?? this.studentNo,
      studentName: studentName ?? this.studentName,
      course: course ?? this.course,
      yearLevel: yearLevel ?? this.yearLevel,
      campus: campus ?? this.campus,
      academicYear: academicYear ?? this.academicYear,
      amount: amount ?? this.amount,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      recordedBy: recordedBy ?? this.recordedBy,
      generatedDate: generatedDate ?? this.generatedDate,
    );
  }

  /// Get formatted amount with currency symbol
  String get formattedAmount {
    return '₱${amount.toStringAsFixed(2)}';
  }

  /// Get formatted payment date
  String get formattedPaymentDate {
    try {
      final date = DateTime.parse(paymentDate);
      return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
    } catch (e) {
      return paymentDate;
    }
  }

  /// Get formatted generated date
  String get formattedGeneratedDate {
    try {
      final date = DateTime.parse(generatedDate);
      return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return generatedDate;
    }
  }

  /// Get PDF filename
  String get pdfFilename {
    return '$receiptNo.pdf';
  }

  /// Check if receipt is paid
  bool get isPaid => paymentStatus.toUpperCase() == 'PAID';

  /// Check if receipt is unpaid
  bool get isUnpaid => paymentStatus.toUpperCase() == 'UNPAID';

  @override
  String toString() {
    return 'Receipt(receiptNo: $receiptNo, studentNo: $studentNo, studentName: $studentName, amount: $formattedAmount)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Receipt &&
        other.receiptNo == receiptNo &&
        other.studentNo == studentNo &&
        other.studentName == studentName &&
        other.amount == amount;
  }

  @override
  int get hashCode {
    return Object.hash(
      receiptNo,
      studentNo,
      studentName,
      amount,
    );
  }
}
