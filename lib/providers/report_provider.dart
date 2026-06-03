import 'package:flutter/foundation.dart';
import '../repositories/report_repository.dart';

/// Report provider for PTCPAY application
class ReportProvider with ChangeNotifier {
  final ReportRepository _reportRepository = ReportRepository();
  
  // Loading states
  bool _isLoading = false;
  bool _isLoadingPaidStudents = false;
  bool _isLoadingUnpaidStudents = false;
  bool _isLoadingDailyCollection = false;
  bool _isLoadingMonthlyCollection = false;
  bool _isLoadingAcademicYear = false;
  
  // Data
  Map<String, dynamic> _dashboardStatistics = {};
  List<Map<String, dynamic>> _paidStudents = [];
  List<Map<String, dynamic>> _unpaidStudents = [];
  Map<String, dynamic> _dailyCollection = {};
  Map<String, dynamic> _monthlyCollection = {};
  List<Map<String, dynamic>> _academicYearSummary = [];
  List<String> _availableAcademicYears = [];
  
  // Filters
  String _searchQuery = '';
  DateTime? _selectedDate;
  int? _selectedMonth;
  int? _selectedYear;
  String? _selectedAcademicYear;
  
  // Error handling
  String? _errorMessage;
  
  // Getters
  bool get isLoading => _isLoading;
  bool get isLoadingPaidStudents => _isLoadingPaidStudents;
  bool get isLoadingUnpaidStudents => _isLoadingUnpaidStudents;
  bool get isLoadingDailyCollection => _isLoadingDailyCollection;
  bool get isLoadingMonthlyCollection => _isLoadingMonthlyCollection;
  bool get isLoadingAcademicYear => _isLoadingAcademicYear;
  
  Map<String, dynamic> get dashboardStatistics => _dashboardStatistics;
  List<Map<String, dynamic>> get paidStudents => _paidStudents;
  List<Map<String, dynamic>> get unpaidStudents => _unpaidStudents;
  Map<String, dynamic> get dailyCollection => _dailyCollection;
  Map<String, dynamic> get monthlyCollection => _monthlyCollection;
  List<Map<String, dynamic>> get academicYearSummary => _academicYearSummary;
  List<String> get availableAcademicYears => _availableAcademicYears;
  
  String get searchQuery => _searchQuery;
  DateTime? get selectedDate => _selectedDate;
  int? get selectedMonth => _selectedMonth;
  int? get selectedYear => _selectedYear;
  String? get selectedAcademicYear => _selectedAcademicYear;
  
  String? get errorMessage => _errorMessage;
  
  // Computed properties
  int get totalStudents => _dashboardStatistics['totalStudents'] ?? 0;
  int get paidStudentsCount => _dashboardStatistics['paidStudents'] ?? 0;
  int get unpaidStudentsCount => _dashboardStatistics['unpaidStudents'] ?? 0;
  double get totalCollection => (_dashboardStatistics['totalCollection'] ?? 0.0).toDouble();
  double get todayCollection => (_dashboardStatistics['todayCollection'] ?? 0.0).toDouble();
  double get monthlyCollectionDashboard => (_dashboardStatistics['monthlyCollection'] ?? 0.0).toDouble();
  Map<String, dynamic>? get activeFee => _dashboardStatistics['activeFee'];
  
  double get paymentRate {
    if (totalStudents == 0) return 0.0;
    return (paidStudentsCount / totalStudents * 100);
  }
  
  double get unpaidRate {
    if (totalStudents == 0) return 0.0;
    return (unpaidStudentsCount / totalStudents * 100);
  }
  
  List<Map<String, dynamic>> get filteredPaidStudents {
    if (_searchQuery.isEmpty) return _paidStudents;
    return _paidStudents.where((student) {
      final query = _searchQuery.toLowerCase();
      return student['studentNumber'].toString().toLowerCase().contains(query) ||
             student['fullName'].toString().toLowerCase().contains(query) ||
             student['receiptNumber'].toString().toLowerCase().contains(query);
    }).toList();
  }
  
  List<Map<String, dynamic>> get filteredUnpaidStudents {
    if (_searchQuery.isEmpty) return _unpaidStudents;
    return _unpaidStudents.where((student) {
      final query = _searchQuery.toLowerCase();
      return student['studentNumber'].toString().toLowerCase().contains(query) ||
             student['fullName'].toString().toLowerCase().contains(query);
    }).toList();
  }
  
  /// Load all dashboard statistics
  Future<void> loadDashboardStatistics() async {
    _setLoading(true);
    _clearError();
    
    try {
      _dashboardStatistics = await _reportRepository.getDashboardStatistics();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load dashboard statistics: $e');
    } finally {
      _setLoading(false);
    }
  }
  
  /// Load paid students report
  Future<void> loadPaidStudentsReport() async {
    _setLoadingPaidStudents(true);
    _clearError();
    
    try {
      _paidStudents = await _reportRepository.getPaidStudentsReport();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load paid students report: $e');
    } finally {
      _setLoadingPaidStudents(false);
    }
  }
  
  /// Load unpaid students report
  Future<void> loadUnpaidStudentsReport() async {
    _setLoadingUnpaidStudents(true);
    _clearError();
    
    try {
      _unpaidStudents = await _reportRepository.getUnpaidStudentsReport();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load unpaid students report: $e');
    } finally {
      _setLoadingUnpaidStudents(false);
    }
  }
  
  /// Load daily collection report
  Future<void> loadDailyCollectionReport(DateTime date) async {
    _setLoadingDailyCollection(true);
    _clearError();
    _selectedDate = date;
    
    try {
      _dailyCollection = await _reportRepository.getDailyCollectionReport(date);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load daily collection report: $e');
    } finally {
      _setLoadingDailyCollection(false);
    }
  }
  
  /// Load monthly collection report
  Future<void> loadMonthlyCollectionReport(int year, int month) async {
    _setLoadingMonthlyCollection(true);
    _clearError();
    _selectedYear = year;
    _selectedMonth = month;
    
    try {
      _monthlyCollection = await _reportRepository.getMonthlyCollectionReport(year, month);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load monthly collection report: $e');
    } finally {
      _setLoadingMonthlyCollection(false);
    }
  }
  
  /// Load academic year summary report
  Future<void> loadAcademicYearSummaryReport() async {
    _setLoadingAcademicYear(true);
    _clearError();
    
    try {
      _academicYearSummary = await _reportRepository.getAcademicYearSummaryReport();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load academic year summary report: $e');
    } finally {
      _setLoadingAcademicYear(false);
    }
  }
  
  /// Load available academic years
  Future<void> loadAvailableAcademicYears() async {
    try {
      _availableAcademicYears = await _reportRepository.getAvailableAcademicYears();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load available academic years: $e');
    }
  }
  
  /// Search paid students
  Future<void> searchPaidStudents(String query) async {
    _clearError();
    _searchQuery = query;
    
    try {
      if (query.isEmpty) {
        await loadPaidStudentsReport();
      } else {
        _paidStudents = await _reportRepository.searchPaidStudents(query);
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to search paid students: $e');
    }
  }
  
  /// Search unpaid students
  Future<void> searchUnpaidStudents(String query) async {
    _clearError();
    _searchQuery = query;
    
    try {
      if (query.isEmpty) {
        await loadUnpaidStudentsReport();
      } else {
        _unpaidStudents = await _reportRepository.searchUnpaidStudents(query);
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to search unpaid students: $e');
    }
  }
  
  /// Clear search
  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }
  
  /// Set date filter for daily collection
  void setDateFilter(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }
  
  /// Set month filter for monthly collection
  void setMonthFilter(int year, int month) {
    _selectedYear = year;
    _selectedMonth = month;
    notifyListeners();
  }
  
  /// Set academic year filter
  void setAcademicYearFilter(String academicYear) {
    _selectedAcademicYear = academicYear;
    notifyListeners();
  }
  
  /// Refresh all data
  Future<void> refreshAllData() async {
    await Future.wait([
      loadDashboardStatistics(),
      loadPaidStudentsReport(),
      loadUnpaidStudentsReport(),
      loadAcademicYearSummaryReport(),
      loadAvailableAcademicYears(),
    ]);
  }
  
  /// Get formatted currency
  String formatCurrency(double amount) {
    return '₱${amount.toStringAsFixed(2)}';
  }
  
  /// Get formatted percentage
  String formatPercentage(double percentage) {
    return '${percentage.toStringAsFixed(1)}%';
  }
  
  /// Get formatted date
  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
  }
  
  /// Get formatted month year
  String formatMonthYear(int year, int month) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[month - 1]} $year';
  }
  
  /// Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  void _setLoadingPaidStudents(bool loading) {
    _isLoadingPaidStudents = loading;
    notifyListeners();
  }
  
  void _setLoadingUnpaidStudents(bool loading) {
    _isLoadingUnpaidStudents = loading;
    notifyListeners();
  }
  
  void _setLoadingDailyCollection(bool loading) {
    _isLoadingDailyCollection = loading;
    notifyListeners();
  }
  
  void _setLoadingMonthlyCollection(bool loading) {
    _isLoadingMonthlyCollection = loading;
    notifyListeners();
  }
  
  void _setLoadingAcademicYear(bool loading) {
    _isLoadingAcademicYear = loading;
    notifyListeners();
  }
  
  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }
  
  void _clearError() {
    _errorMessage = null;
  }
  
  @override
  void dispose() {
    super.dispose();
  }
}
