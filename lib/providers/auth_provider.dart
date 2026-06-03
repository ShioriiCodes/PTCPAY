import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../repositories/user_repository.dart';

/// Authentication Provider for managing user session
class AuthProvider extends ChangeNotifier {
  final UserRepository _userRepository;
  
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider({UserRepository? userRepository})
      : _userRepository = userRepository ?? UserRepository();

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Get current user's full name
  String get currentUserFullName => _currentUser?.fullname ?? 'Guest';

  /// Get current user's role display name
  String get currentUserRole => _currentUser?.roleDisplayName ?? 'Unknown';

  /// Check if current user is administrator
  bool get isCurrentUserAdministrator => _currentUser?.isAdministrator ?? false;

  /// Check if current user is PTC Officer
  bool get isCurrentUserPtcOfficer => _currentUser?.isPtcOfficer ?? false;

  /// Login user with username and password
  Future<bool> login(String username, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final user = await _userRepository.login(username, password);
      
      if (user != null) {
        _currentUser = user;
        notifyListeners();
        return true;
      } else {
        _setError('Invalid username or password');
        return false;
      }
    } catch (e) {
      _setError('Login failed: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Logout current user
  Future<void> logout() async {
    _currentUser = null;
    _clearError();
    notifyListeners();
  }

  /// Create new user (admin only)
  Future<bool> createUser({
    required String fullname,
    required String username,
    required String password,
    required String role,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // Check if current user has permission
      if (!isCurrentUserAdministrator) {
        _setError('You do not have permission to create users');
        return false;
      }

      final user = User(
        fullname: fullname,
        username: username,
        password: password, // Will be hashed in repository
        role: role,
        status: 1,
        createdAt: DateTime.now().toIso8601String(),
      );

      final createdUser = await _userRepository.createUser(user);
      
      if (createdUser != null) {
        notifyListeners();
        return true;
      } else {
        _setError('Failed to create user');
        return false;
      }
    } catch (e) {
      _setError('Failed to create user: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Update existing user (admin only)
  Future<bool> updateUser({
    required int userId,
    String? fullname,
    String? username,
    String? password,
    String? role,
    int? status,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // Check if current user has permission
      if (!isCurrentUserAdministrator) {
        _setError('You do not have permission to update users');
        return false;
      }

      // Prevent admin from updating themselves to non-admin
      if (_currentUser?.id == userId && role != null && role.toLowerCase() != 'admin') {
        _setError('You cannot change your own role');
        return false;
      }

      final updatedUser = await _userRepository.updateUser(
        userId: userId,
        fullname: fullname,
        username: username,
        password: password,
        role: role,
        status: status,
      );

      if (updatedUser != null) {
        // Update current user if they updated themselves
        if (_currentUser?.id == userId) {
          _currentUser = updatedUser;
        }
        notifyListeners();
        return true;
      } else {
        _setError('Failed to update user');
        return false;
      }
    } catch (e) {
      _setError('Failed to update user: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete user (admin only)
  Future<bool> deleteUser(int userId) async {
    _setLoading(true);
    _clearError();

    try {
      // Check if current user has permission
      if (!isCurrentUserAdministrator) {
        _setError('You do not have permission to delete users');
        return false;
      }

      // Prevent admin from deleting themselves
      if (_currentUser?.id == userId) {
        _setError('You cannot delete your own account');
        return false;
      }

      final success = await _userRepository.deleteUser(userId);
      
      if (success) {
        notifyListeners();
        return true;
      } else {
        _setError('Failed to delete user');
        return false;
      }
    } catch (e) {
      _setError('Failed to delete user: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Change current user's password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      if (_currentUser == null) {
        _setError('No user logged in');
        return false;
      }

      // Verify current password
      final loginCheck = await _userRepository.login(
        _currentUser!.username,
        currentPassword,
      );

      if (loginCheck == null) {
        _setError('Current password is incorrect');
        return false;
      }

      // Update password
      final updatedUser = await _userRepository.updateUser(
        userId: _currentUser!.id!,
        password: newPassword,
      );

      if (updatedUser != null) {
        notifyListeners();
        return true;
      } else {
        _setError('Failed to update password');
        return false;
      }
    } catch (e) {
      _setError('Failed to change password: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Get all users (admin only)
  Future<List<User>> getAllUsers() async {
    try {
      if (!isCurrentUserAdministrator) {
        return [];
      }

      return await _userRepository.getAllUsers();
    } catch (e) {
      _setError('Failed to fetch users: ${e.toString()}');
      return [];
    }
  }

  /// Get user by ID (admin only)
  Future<User?> getUserById(int userId) async {
    try {
      if (!isCurrentUserAdministrator) {
        return null;
      }

      return await _userRepository.getUserById(userId);
    } catch (e) {
      _setError('Failed to fetch user: ${e.toString()}');
      return null;
    }
  }

  /// Clear error message
  void clearError() {
    _clearError();
    notifyListeners();
  }

  /// Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
