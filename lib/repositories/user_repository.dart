import 'package:bcrypt/bcrypt.dart';
import '../core/database/database_helper.dart';
import '../models/user_model.dart';

/// Repository for user database operations
class UserRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  /// Create a new user
  Future<User?> createUser(User user) async {
    try {
      final db = await _databaseHelper.database;
      
      // Hash the password before storing
      final hashedPassword = BCrypt.hashpw(user.password, BCrypt.gensalt());
      
      final userMap = user.toMap();
      userMap['password'] = hashedPassword;
      
      final id = await db.insert('users', userMap);
      
      if (id > 0) {
        return user.copyWith(id: id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  /// Update existing user
  Future<User?> updateUser({
    required int userId,
    String? fullname,
    String? username,
    String? password,
    String? role,
    int? status,
  }) async {
    try {
      final db = await _databaseHelper.database;
      
      // Get current user data
      final currentUsers = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );
      
      if (currentUsers.isEmpty) {
        return null;
      }
      
      // Prepare update data
      final updateData = <String, dynamic>{};
      
      if (fullname != null) updateData['fullname'] = fullname;
      if (username != null) updateData['username'] = username;
      if (password != null) {
        updateData['password'] = BCrypt.hashpw(password, BCrypt.gensalt());
      }
      if (role != null) updateData['role'] = role;
      if (status != null) updateData['status'] = status;
      
      updateData['updated_at'] = DateTime.now().toIso8601String();
      
      // Update the user
      final count = await db.update(
        'users',
        updateData,
        where: 'id = ?',
        whereArgs: [userId],
      );
      
      if (count > 0) {
        // Return updated user data
        final updatedUsers = await db.query(
          'users',
          where: 'id = ?',
          whereArgs: [userId],
        );
        
        if (updatedUsers.isNotEmpty) {
          return User.fromMap(updatedUsers.first);
        }
      }
      return null;
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  /// Delete user by ID
  Future<bool> deleteUser(int userId) async {
    try {
      final db = await _databaseHelper.database;
      
      final count = await db.delete(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );
      
      return count > 0;
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }

  /// Get user by ID
  Future<User?> getUserById(int userId) async {
    try {
      final db = await _databaseHelper.database;
      
      final users = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );
      
      if (users.isNotEmpty) {
        return User.fromMap(users.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  /// Get user by username
  Future<User?> getUserByUsername(String username) async {
    try {
      final db = await _databaseHelper.database;
      
      final users = await db.query(
        'users',
        where: 'username = ?',
        whereArgs: [username],
      );
      
      if (users.isNotEmpty) {
        return User.fromMap(users.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user by username: $e');
    }
  }

  /// Get all users
  Future<List<User>> getAllUsers() async {
    try {
      final db = await _databaseHelper.database;
      
      final users = await db.query(
        'users',
        orderBy: 'created_at DESC',
      );
      
      return users.map((userMap) => User.fromMap(userMap)).toList();
    } catch (e) {
      throw Exception('Failed to get all users: $e');
    }
  }

  /// Login user with username and password
  Future<User?> login(String username, String password) async {
    try {
      final db = await _databaseHelper.database;
      
      final users = await db.query(
        'users',
        where: 'username = ? AND status = ?',
        whereArgs: [username, 1],
      );
      
      if (users.isEmpty) {
        return null;
      }
      
      final user = User.fromMap(users.first);
      
      // Verify password
      if (BCrypt.checkpw(password, user.password)) {
        return user;
      }
      
      return null;
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  /// Check if username exists
  Future<bool> usernameExists(String username) async {
    try {
      final user = await getUserByUsername(username);
      return user != null;
    } catch (e) {
      throw Exception('Failed to check username existence: $e');
    }
  }

  /// Get users by role
  Future<List<User>> getUsersByRole(String role) async {
    try {
      final db = await _databaseHelper.database;
      
      final users = await db.query(
        'users',
        where: 'role = ?',
        whereArgs: [role],
        orderBy: 'created_at DESC',
      );
      
      return users.map((userMap) => User.fromMap(userMap)).toList();
    } catch (e) {
      throw Exception('Failed to get users by role: $e');
    }
  }

  /// Update user status (activate/deactivate)
  Future<bool> updateUserStatus(int userId, int status) async {
    try {
      final db = await _databaseHelper.database;
      
      final count = await db.update(
        'users',
        {
          'status': status,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [userId],
      );
      
      return count > 0;
    } catch (e) {
      throw Exception('Failed to update user status: $e');
    }
  }

  /// Get user count by role
  Future<Map<String, int>> getUserCountByRole() async {
    try {
      final db = await _databaseHelper.database;
      
      final result = await db.rawQuery('''
        SELECT role, COUNT(*) as count
        FROM users
        WHERE status = 1
        GROUP BY role
      ''');
      
      Map<String, int> roleCounts = {};
      
      for (final row in result) {
        roleCounts[row['role'] as String] = row['count'] as int;
      }
      
      return roleCounts;
    } catch (e) {
      throw Exception('Failed to get user count by role: $e');
    }
  }
}
