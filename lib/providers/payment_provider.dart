import 'package:flutter/foundation.dart';
import '../models/payment_model.dart';
import '../models/student_model.dart';
import '../models/fee_model.dart';
import '../models/payment_verification_model.dart';
import '../repositories/payment_repository.dart';
import '../repositories/student_repository.dart';
import '../repositories/fee_repository.dart';

/// Provider for payment state management
class PaymentProvider extends ChangeNotifier {
  final PaymentRepository _paymentRepository = PaymentRepository();
  final StudentRepository _studentRepository = StudentRepository();
  final FeeRepository _feeRepository = FeeRepository();

  List<Payment> _payments = [];
  List<Payment> _filteredPayments = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedStatus = '';

  // Verification state
  PaymentVerification? _currentVerification;
  List<Payment> _studentPaymentHistory = [];
  bool _isVerifying = false;

  // Getters
  List<Payment> get payments => _filteredPayments;
  List<Payment> get allPayments => _payments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedStatus => _selectedStatus;

  // Verification getters
  PaymentVerification? get currentVerification => _currentVerification;
  List<Payment> get studentPaymentHistory => _studentPaymentHistory;
  bool get isVerifying => _isVerifying;

  /// Get total payment count
  int get totalPaymentCount => _payments.length;

  /// Get paid payment count
  int get paidPaymentCount => _payments.where((p) => p.isPaid).length;

  /// Get partial payment count
  int get partialPaymentCount => _payments.where((p) => p.isPartial).length;

  /// Get refunded payment count
  int get refundedPaymentCount => _payments.where((p) => p.isRefunded).length;

  /// Get void payment count
  int get voidPaymentCount => _payments.where((p) => p.isVoid).length;

  /// Get payment count by status
  Map<String, int> get paymentCountByStatus {
    final Map<String, int> count = {};
    for (final payment in _payments) {
      count[payment.paymentStatus] = (count[payment.paymentStatus] ?? 0) + 1;
    }
    return count;
  }

  /// Get today's collection amount
  double get todayCollection {
    final today = DateTime.now();
    final todayString = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    
    return _payments
        .where((payment) => payment.paymentDate == todayString)
        .fold(0.0, (sum, payment) => sum + payment.amount);
  }

  /// Load all payments from database
  Future<void> loadPayments() async {
    _setLoading(true);
    _clearError();

    try {
      _payments = await _paymentRepository.getAllPayments();
      _applyFilters();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load payments: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Search payments with filters
  Future<void> searchPayments({
    String? studentNumber,
    String? studentName,
    String? receiptNo,
    String? paymentStatus,
    String? paymentDate,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _payments = await _paymentRepository.searchPayments(
        studentNumber: studentNumber,
        studentName: studentName,
        receiptNo: receiptNo,
        paymentStatus: paymentStatus,
        paymentDate: paymentDate,
      );
      _filteredPayments = _payments;
      notifyListeners();
    } catch (e) {
      _setError('Failed to search payments: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Record new payment
  Future<bool> recordPayment({
    required int studentId,
    required int feeId,
    required double amount,
    required String receiptNo,
    required String paymentDate,
    String? remarks,
    required int createdBy,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // Check if student already paid for this fee
      final existingPayment = await _paymentRepository.checkStudentPayment(studentId, feeId);
      if (existingPayment != null) {
        _setError('Student has already paid for this Academic Year');
        return false;
      }

      final now = DateTime.now().toIso8601String();
      final payment = Payment(
        studentId: studentId,
        feeId: feeId,
        amount: amount,
        receiptNo: receiptNo,
        paymentDate: paymentDate,
        remarks: remarks,
        createdBy: createdBy,
        createdAt: now,
      );

      final result = await _paymentRepository.createPayment(payment);
      
      if (result != null) {
        _payments.add(result);
        _applyFilters();
        notifyListeners();
        return true;
      } else {
        _setError('Receipt number already exists');
        return false;
      }
    } catch (e) {
      _setError('Failed to record payment: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Check if student has paid for active fee
  Future<Payment?> checkStudentPaymentStatus(int studentId) async {
    try {
      // Get active fee
      final activeFee = await _feeRepository.getActiveFee();
      if (activeFee == null) {
        _setError('No active fee configured');
        return null;
      }

      // Check payment status
      return await _paymentRepository.checkStudentPayment(studentId, activeFee.id!);
    } catch (e) {
      _setError('Failed to check payment status: $e');
      return null;
    }
  }

  /// Generate receipt number
  Future<String> generateReceiptNumber() async {
    try {
      return await _paymentRepository.generateReceiptNumber();
    } catch (e) {
      _setError('Failed to generate receipt number: $e');
      rethrow;
    }
  }

  /// Get payment by ID
  Payment? getPaymentById(int paymentId) {
    try {
      return _payments.firstWhere((p) => p.id == paymentId);
    } catch (e) {
      return null;
    }
  }

  /// Get payment by receipt number
  Payment? getPaymentByReceiptNo(String receiptNo) {
    try {
      return _payments.firstWhere((p) => p.receiptNo == receiptNo);
    } catch (e) {
      return null;
    }
  }

  /// Get payments by student ID
  List<Payment> getPaymentsByStudent(int studentId) {
    return _payments.where((p) => p.studentId == studentId).toList();
  }

  /// Get today's collection
  Future<double> getTodayCollection() async {
    try {
      return await _paymentRepository.getTodayCollection();
    } catch (e) {
      _setError('Failed to get today\'s collection: $e');
      return 0.0;
    }
  }

  /// Get monthly collection
  Future<double> getMonthlyCollection() async {
    try {
      return await _paymentRepository.getMonthlyCollection();
    } catch (e) {
      _setError('Failed to get monthly collection: $e');
      return 0.0;
    }
  }

  /// Get total collection
  Future<double> getTotalCollection() async {
    try {
      return await _paymentRepository.getTotalCollection();
    } catch (e) {
      _setError('Failed to get total collection: $e');
      return 0.0;
    }
  }

  /// Get payment statistics
  Future<Map<String, dynamic>> getPaymentStatistics() async {
    try {
      return await _paymentRepository.getPaymentStatistics();
    } catch (e) {
      _setError('Failed to get payment statistics: $e');
      return {};
    }
  }

  /// Get student by student number
  Future<Student?> getStudentByNumber(String studentNumber) async {
    try {
      return await _studentRepository.getStudentByNumber(studentNumber);
    } catch (e) {
      _setError('Failed to get student: $e');
      return null;
    }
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
    _filteredPayments = List.from(_payments);
    notifyListeners();
  }

  /// Refresh payment list
  Future<void> refreshPayments() async {
    await loadPayments();
  }

  /// Apply filters to payment list
  void _applyFilters() {
    _filteredPayments = _payments.where((payment) {
      // Search query filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesReceiptNo = payment.receiptNo.toLowerCase().contains(query);
        final matchesAmount = payment.amount.toString().contains(query);
        
        if (!matchesReceiptNo && !matchesAmount) {
          return false;
        }
      }

      // Status filter
      if (_selectedStatus.isNotEmpty && payment.paymentStatus != _selectedStatus) {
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

  /// Get available statuses
  List<String> get availableStatuses {
    const statuses = [
      'PAID',
      'PARTIAL',
      'REFUNDED',
      'VOID',
    ];
    return statuses;
  }

  /// Validate receipt number format
  bool isValidReceiptNumber(String receiptNo) {
    return Payment.isValidReceiptNumber(receiptNo);
  }

  /// Validate amount
  bool isValidAmount(double amount) {
    return amount > 0;
  }

  /// Format amount for display
  String formatAmount(double amount) {
    return '₱${amount.toStringAsFixed(2)}';
  }

  /// Get current user ID (placeholder - should come from auth provider)
  int getCurrentUserId() {
    // This should be implemented to get the current logged-in user ID
    // For now, return a placeholder value
    return 1;
  }

  /// Verify student payment for active fee
  Future<bool> verifyStudent(int studentId) async {
    _setVerifying(true);
    _clearError();

    try {
      final verification = await _paymentRepository.verifyStudentPayment(studentId);
      
      if (verification != null) {
        _currentVerification = verification;
        
        // Load student payment history
        await loadPaymentHistory(studentId);
        
        notifyListeners();
        return true;
      } else {
        _setError('Student not found or no active fee configured');
        return false;
      }
    } catch (e) {
      _setError('Failed to verify student: $e');
      return false;
    } finally {
      _setVerifying(false);
    }
  }

  /// Verify student by student number
  Future<bool> verifyStudentByNumber(String studentNumber) async {
    try {
      final student = await getStudentByNumber(studentNumber);
      
      if (student != null) {
        return await verifyStudent(student.id!);
      } else {
        _setError('Student not found');
        return false;
      }
    } catch (e) {
      _setError('Failed to verify student: $e');
      return false;
    }
  }

  /// Load student payment history
  Future<void> loadPaymentHistory(int studentId) async {
    try {
      _studentPaymentHistory = await _paymentRepository.getStudentPaymentHistory(studentId);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load payment history: $e');
    }
  }

  /// Get latest student payment
  Future<Payment?> getLatestStudentPayment(int studentId) async {
    try {
      return await _paymentRepository.getLatestStudentPayment(studentId);
    } catch (e) {
      _setError('Failed to get latest payment: $e');
      return null;
    }
  }

  /// Clear verification results
  void clearVerification() {
    _currentVerification = null;
    _studentPaymentHistory = [];
    notifyListeners();
  }

  /// Set verification loading state
  void _setVerifying(bool verifying) {
    _isVerifying = verifying;
    notifyListeners();
  }
}
