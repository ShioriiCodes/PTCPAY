import 'package:flutter/foundation.dart';
import '../models/student_model.dart';
import '../repositories/student_repository.dart';

/// Provider for student state management
class StudentProvider extends ChangeNotifier {
  final StudentRepository _studentRepository = StudentRepository();

  List<Student> _students = [];
  List<Student> _filteredStudents = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedCampus = '';
  String _selectedCourse = '';
  String _selectedYearLevel = '';
  String _selectedStatus = '';

  // Getters
  List<Student> get students => _filteredStudents;
  List<Student> get allStudents => _students;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCampus => _selectedCampus;
  String get selectedCourse => _selectedCourse;
  String get selectedYearLevel => _selectedYearLevel;
  String get selectedStatus => _selectedStatus;

  /// Get total student count
  int get totalStudentCount => _students.length;

  /// Get active student count
  int get activeStudentCount => _students.where((s) => s.isActive).length;

  /// Get student count by status
  Map<String, int> get studentCountByStatus {
    final Map<String, int> count = {};
    for (final student in _students) {
      count[student.status] = (count[student.status] ?? 0) + 1;
    }
    return count;
  }

  /// Load all students from database
  Future<void> loadStudents() async {
    _setLoading(true);
    _clearError();

    try {
      _students = await _studentRepository.getAllStudents();
      _applyFilters();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load students: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Search students with filters
  Future<void> searchStudents({
    String? studentNumber,
    String? firstname,
    String? lastname,
    String? course,
    String? campus,
    String? status,
    String? yearLevel,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _students = await _studentRepository.searchStudents(
        studentNumber: studentNumber,
        firstname: firstname,
        lastname: lastname,
        course: course,
        campus: campus,
        status: status,
        yearLevel: yearLevel,
      );
      _filteredStudents = _students;
      notifyListeners();
    } catch (e) {
      _setError('Failed to search students: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Add new student
  Future<bool> addStudent({
    required String studentNo,
    required String firstname,
    String? middlename,
    required String lastname,
    String? suffix,
    required String course,
    required String yearLevel,
    required String campus,
    String status = 'ACTIVE',
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final now = DateTime.now().toIso8601String();
      final student = Student(
        studentNo: studentNo,
        firstname: firstname,
        middlename: middlename,
        lastname: lastname,
        suffix: suffix,
        course: course,
        yearLevel: yearLevel,
        campus: campus,
        status: status,
        createdAt: now,
        updatedAt: now,
      );

      final result = await _studentRepository.createStudent(student);
      
      if (result != null) {
        _students.add(result);
        _applyFilters();
        notifyListeners();
        return true;
      } else {
        _setError('Student number already exists');
        return false;
      }
    } catch (e) {
      _setError('Failed to add student: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Update existing student
  Future<bool> updateStudent({
    required int studentId,
    String? studentNo,
    String? firstname,
    String? middlename,
    String? lastname,
    String? suffix,
    String? course,
    String? yearLevel,
    String? campus,
    String? status,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _studentRepository.updateStudent(
        studentId: studentId,
        studentNo: studentNo,
        firstname: firstname,
        middlename: middlename,
        lastname: lastname,
        suffix: suffix,
        course: course,
        yearLevel: yearLevel,
        campus: campus,
        status: status,
      );

      if (result != null) {
        final index = _students.indexWhere((s) => s.id == studentId);
        if (index != -1) {
          _students[index] = result;
          _applyFilters();
          notifyListeners();
        }
        return true;
      } else {
        _setError('Failed to update student. Student number may already exist.');
        return false;
      }
    } catch (e) {
      _setError('Failed to update student: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete student (soft delete)
  Future<bool> deleteStudent(int studentId) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await _studentRepository.deleteStudent(studentId);
      
      if (success) {
        final index = _students.indexWhere((s) => s.id == studentId);
        if (index != -1) {
          _students[index] = _students[index].copyWith(status: 'INACTIVE');
          _applyFilters();
          notifyListeners();
        }
        return true;
      } else {
        _setError('Failed to delete student');
        return false;
      }
    } catch (e) {
      _setError('Failed to delete student: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Get student by ID
  Student? getStudentById(int studentId) {
    try {
      return _students.firstWhere((s) => s.id == studentId);
    } catch (e) {
      return null;
    }
  }

  /// Get student by student number
  Student? getStudentByNumber(String studentNumber) {
    try {
      return _students.firstWhere((s) => s.studentNo == studentNumber);
    } catch (e) {
      return null;
    }
  }

  /// Set search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  /// Set campus filter
  void setCampusFilter(String campus) {
    _selectedCampus = campus;
    _applyFilters();
    notifyListeners();
  }

  /// Set course filter
  void setCourseFilter(String course) {
    _selectedCourse = course;
    _applyFilters();
    notifyListeners();
  }

  /// Set year level filter
  void setYearLevelFilter(String yearLevel) {
    _selectedYearLevel = yearLevel;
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
    _selectedCampus = '';
    _selectedCourse = '';
    _selectedYearLevel = '';
    _selectedStatus = '';
    _filteredStudents = List.from(_students);
    notifyListeners();
  }

  /// Refresh student list
  Future<void> refreshStudents() async {
    await loadStudents();
  }

  /// Apply filters to student list
  void _applyFilters() {
    _filteredStudents = _students.where((student) {
      // Search query filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesStudentNo = student.studentNo.toLowerCase().contains(query);
        final matchesFirstname = student.firstname.toLowerCase().contains(query);
        final matchesLastname = student.lastname.toLowerCase().contains(query);
        final matchesCourse = student.course.toLowerCase().contains(query);
        
        if (!matchesStudentNo && !matchesFirstname && !matchesLastname && !matchesCourse) {
          return false;
        }
      }

      // Campus filter
      if (_selectedCampus.isNotEmpty && student.campus != _selectedCampus) {
        return false;
      }

      // Course filter
      if (_selectedCourse.isNotEmpty && student.course != _selectedCourse) {
        return false;
      }

      // Year level filter
      if (_selectedYearLevel.isNotEmpty && student.yearLevel != _selectedYearLevel) {
        return false;
      }

      // Status filter
      if (_selectedStatus.isNotEmpty && student.status != _selectedStatus) {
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

  /// Get available courses
  List<String> get availableCourses {
    const courses = [
      'BSIT',
      'BSBA',
      'BSA',
      'BSHM',
      'BSED',
      'BEED',
      'BSCRIM',
    ];
    return courses;
  }

  /// Get available year levels
  List<String> get availableYearLevels {
    const yearLevels = [
      '1st Year',
      '2nd Year',
      '3rd Year',
      '4th Year',
    ];
    return yearLevels;
  }

  /// Get available campuses
  List<String> get availableCampuses {
    const campuses = [
      'Quezon',
      'Narra',
      'Rizal',
    ];
    return campuses;
  }

  /// Get available statuses
  List<String> get availableStatuses {
    const statuses = [
      'ACTIVE',
      'INACTIVE',
      'GRADUATED',
      'TRANSFERRED',
    ];
    return statuses;
  }
}
