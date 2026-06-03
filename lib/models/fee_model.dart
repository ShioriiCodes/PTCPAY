/// Fee model for PTCPAY application
class Fee {
  final int? id;
  final String academicYear;
  final double amount;
  final String status;
  final String? description;
  final String createdAt;
  final String updatedAt;

  const Fee({
    this.id,
    required this.academicYear,
    required this.amount,
    this.status = 'ACTIVE',
    this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create Fee from database map
  factory Fee.fromMap(Map<String, dynamic> map) {
    return Fee(
      id: map['id']?.toInt(),
      academicYear: map['academic_year'] ?? '',
      amount: (map['amount'] as num).toDouble(),
      status: map['status'] ?? 'ACTIVE',
      description: map['description'],
      createdAt: map['created_at'] ?? '',
      updatedAt: map['updated_at'] ?? '',
    );
  }

  /// Convert Fee to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'academic_year': academicYear,
      'amount': amount,
      'status': status,
      'description': description,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Create a copy with updated values
  Fee copyWith({
    int? id,
    String? academicYear,
    double? amount,
    String? status,
    String? description,
    String? createdAt,
    String? updatedAt,
  }) {
    return Fee(
      id: id ?? this.id,
      academicYear: academicYear ?? this.academicYear,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Check if fee is active
  bool get isActive => status.toUpperCase() == 'ACTIVE';

  /// Check if fee is inactive
  bool get isInactive => status.toUpperCase() == 'INACTIVE';

  /// Get formatted amount with currency symbol
  String get formattedAmount {
    return '₱${amount.toStringAsFixed(2)}';
  }

  /// Get status display color
  String get statusColor {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return '#10B981'; // Green
      case 'INACTIVE':
        return '#EF4444'; // Red
      default:
        return '#6B7280'; // Gray
    }
  }

  /// Validate academic year format (YYYY-YYYY)
  static bool isValidAcademicYear(String academicYear) {
    final regex = RegExp(r'^\d{4}-\d{4}$');
    if (!regex.hasMatch(academicYear)) return false;
    
    final parts = academicYear.split('-');
    if (parts.length != 2) return false;
    
    try {
      final startYear = int.parse(parts[0]);
      final endYear = int.parse(parts[1]);
      
      // End year should be start year + 1
      return endYear == startYear + 1;
    } catch (e) {
      return false;
    }
  }

  /// Generate academic year options for next 10 years
  static List<String> generateAcademicYearOptions() {
    final currentYear = DateTime.now().year;
    final options = <String>[];
    
    for (int i = -2; i <= 8; i++) {
      final startYear = currentYear + i;
      final endYear = startYear + 1;
      options.add('$startYear-$endYear');
    }
    
    return options;
  }

  @override
  String toString() {
    return 'Fee(id: $id, academicYear: $academicYear, amount: $amount, status: $status, description: $description)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Fee &&
        other.id == id &&
        other.academicYear == academicYear &&
        other.amount == amount &&
        other.status == status &&
        other.description == description;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      academicYear,
      amount,
      status,
      description,
    );
  }
}
