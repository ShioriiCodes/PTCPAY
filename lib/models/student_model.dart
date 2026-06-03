/// Student model for PTCPAY application
class Student {
  final int? id;
  final String studentNo;
  final String firstname;
  final String? middlename;
  final String lastname;
  final String? suffix;
  final String course;
  final String yearLevel;
  final String campus;
  final String status;
  final String createdAt;
  final String updatedAt;

  const Student({
    this.id,
    required this.studentNo,
    required this.firstname,
    this.middlename,
    required this.lastname,
    this.suffix,
    required this.course,
    required this.yearLevel,
    required this.campus,
    this.status = 'ACTIVE',
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create Student from database map
  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id']?.toInt(),
      studentNo: map['student_no'] ?? '',
      firstname: map['firstname'] ?? '',
      middlename: map['middlename'],
      lastname: map['lastname'] ?? '',
      suffix: map['suffix'],
      course: map['course'] ?? '',
      yearLevel: map['year_level'] ?? '',
      campus: map['campus'] ?? '',
      status: map['status'] ?? 'ACTIVE',
      createdAt: map['created_at'] ?? '',
      updatedAt: map['updated_at'] ?? '',
    );
  }

  /// Convert Student to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_no': studentNo,
      'firstname': firstname,
      'middlename': middlename,
      'lastname': lastname,
      'suffix': suffix,
      'course': course,
      'year_level': yearLevel,
      'campus': campus,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Create a copy with updated values
  Student copyWith({
    int? id,
    String? studentNo,
    String? firstname,
    String? middlename,
    String? lastname,
    String? suffix,
    String? course,
    String? yearLevel,
    String? campus,
    String? status,
    String? createdAt,
    String? updatedAt,
  }) {
    return Student(
      id: id ?? this.id,
      studentNo: studentNo ?? this.studentNo,
      firstname: firstname ?? this.firstname,
      middlename: middlename ?? this.middlename,
      lastname: lastname ?? this.lastname,
      suffix: suffix ?? this.suffix,
      course: course ?? this.course,
      yearLevel: yearLevel ?? this.yearLevel,
      campus: campus ?? this.campus,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Get full name with proper formatting
  String get fullName {
    final parts = <String>[];
    
    if (lastname.isNotEmpty) parts.add(lastname);
    if (suffix?.isNotEmpty == true) parts.add(suffix!);
    if (firstname.isNotEmpty) parts.add(firstname);
    if (middlename?.isNotEmpty == true) {
      parts.add('${middlename![0]}.');
    }
    
    return parts.join(', ');
  }

  /// Get display name (FirstName LastName)
  String get displayName {
    final parts = <String>[];
    
    if (firstname.isNotEmpty) parts.add(firstname);
    if (middlename?.isNotEmpty == true) {
      parts.add('${middlename![0]}.');
    }
    if (lastname.isNotEmpty) parts.add(lastname);
    
    return parts.join(' ');
  }

  /// Check if student is active
  bool get isActive => status.toUpperCase() == 'ACTIVE';

  /// Get status display color
  String get statusColor {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return '#10B981'; // Green
      case 'INACTIVE':
        return '#EF4444'; // Red
      case 'GRADUATED':
        return '#3B82F6'; // Blue
      case 'TRANSFERRED':
        return '#F59E0B'; // Orange
      default:
        return '#6B7280'; // Gray
    }
  }

  @override
  String toString() {
    return 'Student(id: $id, studentNo: $studentNo, fullName: $fullName, course: $course, yearLevel: $yearLevel, campus: $campus, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Student &&
        other.id == id &&
        other.studentNo == studentNo &&
        other.firstname == firstname &&
        other.middlename == middlename &&
        other.lastname == lastname &&
        other.suffix == suffix &&
        other.course == course &&
        other.yearLevel == yearLevel &&
        other.campus == campus &&
        other.status == status;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      studentNo,
      firstname,
      middlename,
      lastname,
      suffix,
      course,
      yearLevel,
      campus,
      status,
    );
  }
}
