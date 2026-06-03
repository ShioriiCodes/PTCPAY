import 'package:flutter/foundation.dart';
import '../models/fee_model.dart';
import '../repositories/fee_repository.dart';

/// Provider for fee state management
class FeeProvider extends ChangeNotifier {
  final FeeRepository _feeRepository = FeeRepository();

  List<Fee> _fees = [];
  List<Fee> _filteredFees = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedStatus = '';

  // Getters
  List<Fee> get fees => _filteredFees;
  List<Fee> get allFees => _fees;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedStatus => _selectedStatus;

  /// Get current active fee
  Fee? get activeFee {
    try {
      return _fees.firstWhere((fee) => fee.isActive);
    } catch (e) {
      return null;
    }
  }

  /// Get total fee count
  int get totalFeeCount => _fees.length;

  /// Get active fee count
  int get activeFeeCount => _fees.where((f) => f.isActive).length;

  /// Get inactive fee count
  int get inactiveFeeCount => _fees.where((f) => f.isInactive).length;

  /// Get fee count by status
  Map<String, int> get feeCountByStatus {
    final Map<String, int> count = {};
    for (final fee in _fees) {
      count[fee.status] = (count[fee.status] ?? 0) + 1;
    }
    return count;
  }

  /// Load all fees from database
  Future<void> loadFees() async {
    _setLoading(true);
    _clearError();

    try {
      _fees = await _feeRepository.getAllFees();
      _applyFilters();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load fees: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Search fees with filters
  Future<void> searchFees({
    String? academicYear,
    double? minAmount,
    double? maxAmount,
    String? status,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _fees = await _feeRepository.searchFees(
        academicYear: academicYear,
        minAmount: minAmount,
        maxAmount: maxAmount,
        status: status,
      );
      _filteredFees = _fees;
      notifyListeners();
    } catch (e) {
      _setError('Failed to search fees: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Add new fee
  Future<bool> addFee({
    required String academicYear,
    required double amount,
    String? description,
    String status = 'ACTIVE',
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final now = DateTime.now().toIso8601String();
      final fee = Fee(
        academicYear: academicYear,
        amount: amount,
        status: status,
        description: description,
        createdAt: now,
        updatedAt: now,
      );

      final result = await _feeRepository.createFee(fee);
      
      if (result != null) {
        _fees.add(result);
        _applyFilters();
        notifyListeners();
        return true;
      } else {
        _setError('Academic year already exists');
        return false;
      }
    } catch (e) {
      _setError('Failed to add fee: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Update existing fee
  Future<bool> updateFee({
    required int feeId,
    String? academicYear,
    double? amount,
    String? status,
    String? description,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _feeRepository.updateFee(
        feeId: feeId,
        academicYear: academicYear,
        amount: amount,
        status: status,
        description: description,
      );

      if (result != null) {
        final index = _fees.indexWhere((f) => f.id == feeId);
        if (index != -1) {
          _fees[index] = result;
          _applyFilters();
          notifyListeners();
        }
        return true;
      } else {
        _setError('Failed to update fee. Academic year may already exist.');
        return false;
      }
    } catch (e) {
      _setError('Failed to update fee: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Activate fee (set as active and deactivate others)
  Future<bool> activateFee(int feeId) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await _feeRepository.activateFee(feeId);
      
      if (success) {
        // Reload fees to get updated state
        await loadFees();
        return true;
      } else {
        _setError('Failed to activate fee');
        return false;
      }
    } catch (e) {
      _setError('Failed to activate fee: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete fee
  Future<bool> deleteFee(int feeId) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await _feeRepository.deleteFee(feeId);
      
      if (success) {
        final index = _fees.indexWhere((f) => f.id == feeId);
        if (index != -1) {
          _fees.removeAt(index);
          _applyFilters();
          notifyListeners();
        }
        return true;
      } else {
        _setError('Active fee cannot be deleted');
        return false;
      }
    } catch (e) {
      _setError('Failed to delete fee: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Get fee by ID
  Fee? getFeeById(int feeId) {
    try {
      return _fees.firstWhere((f) => f.id == feeId);
    } catch (e) {
      return null;
    }
  }

  /// Get fee by academic year
  Fee? getFeeByAcademicYear(String academicYear) {
    try {
      return _fees.firstWhere((f) => f.academicYear == academicYear);
    } catch (e) {
      return null;
    }
  }

  /// Get current active fee
  Future<Fee?> getCurrentFee() async {
    try {
      return await _feeRepository.getActiveFee();
    } catch (e) {
      _setError('Failed to get current fee: $e');
      return null;
    }
  }

  /// Set search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  /// Set status filter
  void setStatusFilter(String status) {
    _selectedStatus = status;
    _applyFilters();
    notifyListeners();
  }

  /// Clear all filters
  void clearFilters() {
    _searchQuery = '';
    _selectedStatus = '';
    _filteredFees = List.from(_fees);
    notifyListeners();
  }

  /// Refresh fee list
  Future<void> refreshFees() async {
    await loadFees();
  }

  /// Apply filters to fee list
  void _applyFilters() {
    _filteredFees = _fees.where((fee) {
      // Search query filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesAcademicYear = fee.academicYear.toLowerCase().contains(query);
        final matchesAmount = fee.amount.toString().contains(query);
        
        if (!matchesAcademicYear && !matchesAmount) {
          return false;
        }
      }

      // Status filter
      if (_selectedStatus.isNotEmpty && fee.status != _selectedStatus) {
        return false;
      }

      return true;
    }).toList();
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error message
  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  /// Clear error message
  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Get available academic years
  List<String> get availableAcademicYears {
    return Fee.generateAcademicYearOptions();
  }

  /// Get available statuses
  List<String> get availableStatuses {
    const statuses = [
      'ACTIVE',
      'INACTIVE',
    ];
    return statuses;
  }

  /// Validate academic year format
  bool isValidAcademicYear(String academicYear) {
    return Fee.isValidAcademicYear(academicYear);
  }

  /// Validate amount
  bool isValidAmount(double amount) {
    return amount > 0;
  }

  /// Get active fee
  Future<Fee?> getActiveFee() async {
    try {
      return await _feeRepository.getActiveFee();
    } catch (e) {
      _setError('Failed to get active fee: $e');
      return null;
    }
  }
}
