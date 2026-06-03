/// User model for PTCPAY application
class User {
  final int? id;
  final String fullname;
  final String username;
  final String password;
  final String role;
  final int status;
  final String createdAt;

  const User({
    this.id,
    required this.fullname,
    required this.username,
    required this.password,
    required this.role,
    required this.status,
    required this.createdAt,
  });

  /// Create User from Map (for database operations)
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id']?.toInt(),
      fullname: map['fullname'] ?? '',
      username: map['username'] ?? '',
      password: map['password'] ?? '',
      role: map['role'] ?? '',
      status: map['status']?.toInt() ?? 1,
      createdAt: map['created_at'] ?? '',
    );
  }

  /// Convert User to Map (for database operations)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullname': fullname,
      'username': username,
      'password': password,
      'role': role,
      'status': status,
      'created_at': createdAt,
    };
  }

  /// Create User copy with updated values
  User copyWith({
    int? id,
    String? fullname,
    String? username,
    String? password,
    String? role,
    int? status,
    String? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      fullname: fullname ?? this.fullname,
      username: username ?? this.username,
      password: password ?? this.password,
      role: role ?? this.role,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Check if user is active
  bool get isActive => status == 1;

  /// Get role display name
  String get roleDisplayName {
    switch (role.toLowerCase()) {
      case 'admin':
        return 'Campus Administrator';
      case 'ptc_officer':
      case 'cashier':
        return 'PTC Officer / Cashier';
      default:
        return role;
    }
  }

  /// Check if user has administrator privileges
  bool get isAdministrator => role.toLowerCase() == 'admin';

  /// Check if user is PTC Officer/Cashier
  bool get isPtcOfficer => ['ptc_officer', 'cashier'].contains(role.toLowerCase());

  @override
  String toString() {
    return 'User(id: $id, fullname: $fullname, username: $username, role: $role, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User &&
        other.id == id &&
        other.fullname == fullname &&
        other.username == username &&
        other.role == role &&
        other.status == status;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        fullname.hashCode ^
        username.hashCode ^
        role.hashCode ^
        status.hashCode;
  }
}
