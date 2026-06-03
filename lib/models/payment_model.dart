/// Payment model for PTCPAY application
class Payment {
  final int? id;
  final int studentId;
  final int feeId;
  final double amount;
  final String receiptNo;
  final String paymentDate;
  final String paymentStatus;
  final String? remarks;
  final int createdBy;
  final String createdAt;

  const Payment({
    this.id,
    required this.studentId,
    required this.feeId,
    required this.amount,
    required this.receiptNo,
    required this.paymentDate,
    this.paymentStatus = 'PAID',
    this.remarks,
    required this.createdBy,
    required this.createdAt,
  });

  /// Create Payment from database map
  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id']?.toInt(),
      studentId: map['student_id']?.toInt() ?? 0,
      feeId: map['fee_id']?.toInt() ?? 0,
      amount: (map['amount'] as num).toDouble(),
      receiptNo: map['receipt_no'] ?? '',
      paymentDate: map['payment_date'] ?? '',
      paymentStatus: map['payment_status'] ?? 'PAID',
      remarks: map['remarks'],
      createdBy: map['created_by']?.toInt() ?? 0,
      createdAt: map['created_at'] ?? '',
    );
  }

  /// Convert Payment to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'fee_id': feeId,
      'amount': amount,
      'receipt_no': receiptNo,
      'payment_date': paymentDate,
      'payment_status': paymentStatus,
      'remarks': remarks,
      'created_by': createdBy,
      'created_at': createdAt,
    };
  }

  /// Create a copy with updated values
  Payment copyWith({
    int? id,
    int? studentId,
    int? feeId,
    double? amount,
    String? receiptNo,
    String? paymentDate,
    String? paymentStatus,
    String? remarks,
    int? createdBy,
    String? createdAt,
  }) {
    return Payment(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      feeId: feeId ?? this.feeId,
      amount: amount ?? this.amount,
      receiptNo: receiptNo ?? this.receiptNo,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      remarks: remarks ?? this.remarks,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Check if payment is paid
  bool get isPaid => paymentStatus.toUpperCase() == 'PAID';

  /// Check if payment is partial
  bool get isPartial => paymentStatus.toUpperCase() == 'PARTIAL';

  /// Check if payment is refunded
  bool get isRefunded => paymentStatus.toUpperCase() == 'REFUNDED';

  /// Check if payment is void
  bool get isVoid => paymentStatus.toUpperCase() == 'VOID';

  /// Get formatted amount with currency symbol
  String get formattedAmount {
    return '₱${amount.toStringAsFixed(2)}';
  }

  /// Get status display color
  String get statusColor {
    switch (paymentStatus.toUpperCase()) {
      case 'PAID':
        return '#10B981'; // Green
      case 'PARTIAL':
        return '#F59E0B'; // Amber
      case 'REFUNDED':
        return '#EF4444'; // Red
      case 'VOID':
        return '#6B7280'; // Gray
      default:
        return '#6B7280'; // Gray
    }
  }

  /// Format payment date for display
  String get formattedPaymentDate {
    try {
      final date = DateTime.parse(paymentDate);
      return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
    } catch (e) {
      return paymentDate;
    }
  }

  /// Format created date for display
  String get formattedCreatedAt {
    try {
      final date = DateTime.parse(createdAt);
      return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return createdAt;
    }
  }

  /// Generate receipt number
  static String generateReceiptNumber(int sequenceNumber) {
    final currentYear = DateTime.now().year;
    final paddedNumber = sequenceNumber.toString().padLeft(6, '0');
    return 'PTC-$currentYear-$paddedNumber';
  }

  /// Validate receipt number format
  static bool isValidReceiptNumber(String receiptNo) {
    final regex = RegExp(r'^PTC-\d{4}-\d{6}$');
    return regex.hasMatch(receiptNo);
  }

  /// Extract year from receipt number
  static int? extractYearFromReceipt(String receiptNo) {
    if (!isValidReceiptNumber(receiptNo)) return null;
    
    final parts = receiptNo.split('-');
    if (parts.length >= 2) {
      try {
        return int.parse(parts[1]);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  /// Extract sequence number from receipt number
  static int? extractSequenceFromReceipt(String receiptNo) {
    if (!isValidReceiptNumber(receiptNo)) return null;
    
    final parts = receiptNo.split('-');
    if (parts.length >= 3) {
      try {
        return int.parse(parts[2]);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  @override
  String toString() {
    return 'Payment(id: $id, studentId: $studentId, feeId: $feeId, amount: $amount, receiptNo: $receiptNo, paymentStatus: $paymentStatus)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Payment &&
        other.id == id &&
        other.studentId == studentId &&
        other.feeId == feeId &&
        other.amount == amount &&
        other.receiptNo == receiptNo &&
        other.paymentStatus == paymentStatus;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      studentId,
      feeId,
      amount,
      receiptNo,
      paymentStatus,
    );
  }
}
