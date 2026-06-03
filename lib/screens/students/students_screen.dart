import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/custom_appbar.dart';
import '../../routes/app_routes.dart';
import '../../providers/student_provider.dart';
import '../../models/student_model.dart';
import 'dialogs/add_student_dialog.dart';
import 'dialogs/edit_student_dialog.dart';
import 'dialogs/view_student_dialog.dart';
import '../payment_verification/dialogs/quick_verify_dialog.dart';

/// Students management screen for PTCPAY application
class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  String _currentRoute = AppRoutes.students;
  final TextEditingController _searchController = TextEditingController();
  String _selectedSearchType = 'Student Number';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadStudents();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          // Sidebar
          AppSidebar(
            currentRoute: _currentRoute,
            onNavigate: _handleNavigation,
          ),
          
          // Main content area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: AppSizes.paddingM),
              child: Column(
                children: [
                  // App bar
                  CustomAppBar(
                    title: 'Students Management',
                    actions: [
                      IconButton(
                        onPressed: _loadStudents,
                        icon: const Icon(Icons.refresh),
                        tooltip: 'Refresh',
                      ),
                      const SizedBox(width: AppSizes.paddingS),
                      ElevatedButton.icon(
                        onPressed: _showAddStudentDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Student'),
                      ),
                    ],
                  ),
                  
                  // Content
                  Expanded(
                    child: _buildContent(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build the content area
  Widget _buildContent() {
    return Consumer<StudentProvider>(
      builder: (context, studentProvider, child) {
        if (studentProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return Container(
          margin: EdgeInsets.zero,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            children: [
              // Header with search and filters
              _buildHeader(studentProvider),
              
              // Data table
              Expanded(
                child: _buildStudentsTable(studentProvider),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build header section with search and filters
  Widget _buildHeader(StudentProvider studentProvider) {
    return Container(
      padding: const EdgeInsets.only(left: AppSizes.paddingM, right: AppSizes.paddingM, top: AppSizes.paddingL, bottom: AppSizes.paddingL),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search section
          Row(
            children: [
              Icon(
                Icons.search,
                color: AppColors.primary,
                size: AppSizes.iconL,
              ),
              const SizedBox(width: AppSizes.paddingM),
              Text(
                'Search Students',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppSizes.fontL,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppSizes.paddingM),
          
          // Search bar and filters
          Row(
            children: [
              // Search type dropdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: DropdownButton<String>(
                  value: _selectedSearchType,
                  underline: Container(),
                  items: const [
                    DropdownMenuItem(value: 'Student Number', child: Text('Student Number')),
                    DropdownMenuItem(value: 'Name', child: Text('Name')),
                    DropdownMenuItem(value: 'Course', child: Text('Course')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedSearchType = value!;
                    });
                  },
                ),
              ),
              
              const SizedBox(width: AppSizes.paddingM),
              
              // Search input
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search ${_selectedSearchType.toLowerCase()}...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusS),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingM,
                      vertical: AppSizes.paddingM,
                    ),
                  ),
                  onChanged: (value) {
                    studentProvider.setSearchQuery(value);
                  },
                ),
              ),
              
              const SizedBox(width: AppSizes.paddingM),
              
              // Campus filter
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: DropdownButton<String>(
                  value: studentProvider.selectedCampus.isEmpty ? 'All Campuses' : studentProvider.selectedCampus,
                  underline: Container(),
                  hint: const Text('All Campuses'),
                  items: ['All Campuses', ...studentProvider.availableCampuses].map((campus) {
                    return DropdownMenuItem(value: campus, child: Text(campus));
                  }).toList(),
                  onChanged: (value) {
                    if (value == 'All Campuses') {
                      studentProvider.setCampusFilter('');
                    } else {
                      studentProvider.setCampusFilter(value!);
                    }
                  },
                ),
              ),
              
              const SizedBox(width: AppSizes.paddingM),
              
              // Course filter
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: DropdownButton<String>(
                  value: studentProvider.selectedCourse.isEmpty ? 'All Courses' : studentProvider.selectedCourse,
                  underline: Container(),
                  hint: const Text('All Courses'),
                  items: ['All Courses', ...studentProvider.availableCourses].map((course) {
                    return DropdownMenuItem(value: course, child: Text(course));
                  }).toList(),
                  onChanged: (value) {
                    if (value == 'All Courses') {
                      studentProvider.setCourseFilter('');
                    } else {
                      studentProvider.setCourseFilter(value!);
                    }
                  },
                ),
              ),
              
              const SizedBox(width: AppSizes.paddingM),
              
              // Status filter
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: DropdownButton<String>(
                  value: studentProvider.selectedStatus.isEmpty ? 'All Status' : studentProvider.selectedStatus,
                  underline: Container(),
                  hint: const Text('All Status'),
                  items: ['All Status', ...studentProvider.availableStatuses].map((status) {
                    return DropdownMenuItem(value: status, child: Text(status));
                  }).toList(),
                  onChanged: (value) {
                    if (value == 'All Status') {
                      studentProvider.setStatusFilter('');
                    } else {
                      studentProvider.setStatusFilter(value!);
                    }
                  },
                ),
              ),
              
              const SizedBox(width: AppSizes.paddingM),
              
              // Clear filters button
              IconButton(
                onPressed: () {
                  _searchController.clear();
                  studentProvider.clearFilters();
                },
                icon: const Icon(Icons.clear),
                tooltip: 'Clear Filters',
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build students data table
  Widget _buildStudentsTable(StudentProvider studentProvider) {
    return Container(
      width: double.infinity,
      child: Column(
        children: [
          // Header row
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingM, horizontal: AppSizes.paddingS),
            decoration: BoxDecoration(
              color: AppColors.background,
              border: Border(
                bottom: BorderSide(color: AppColors.border),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Student No',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: AppSizes.fontS,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Full Name',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: AppSizes.fontS,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Course',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: AppSizes.fontS,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Year Level',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: AppSizes.fontS,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Campus',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: AppSizes.fontS,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Status',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: AppSizes.fontS,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Actions',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: AppSizes.fontS,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Data rows
          if (studentProvider.students.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.school,
                      size: AppSizes.iconXL,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: AppSizes.paddingM),
                    Text(
                      'No students found',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppSizes.fontM,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingS),
                    Text(
                      'Add your first student to get started',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppSizes.fontS,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: studentProvider.students.length,
                itemBuilder: (context, index) {
                  final student = studentProvider.students[index];
                  return _buildStudentRow(student, studentProvider);
                },
              ),
            ),
        ],
      ),
    );
  }

  /// Build student data row
  Widget _buildStudentRow(Student student, StudentProvider studentProvider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingM, horizontal: AppSizes.paddingS),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.borderLight),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              student.studentNo,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              student.fullName,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              student.course,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              student.yearLevel,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              student.campus,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingS,
                vertical: AppSizes.paddingXS,
              ),
              decoration: BoxDecoration(
                color: _getStatusColor(student.status),
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
              ),
              child: Text(
                student.status,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: AppSizes.fontXS,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                IconButton(
                  onPressed: () => _showViewStudentDialog(student),
                  icon: Icon(
                    Icons.visibility,
                    color: AppColors.info,
                    size: AppSizes.iconS,
                  ),
                  tooltip: 'View',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: AppSizes.paddingXS),
                IconButton(
                  onPressed: () => _showEditStudentDialog(student),
                  icon: Icon(
                    Icons.edit,
                    color: AppColors.primary,
                    size: AppSizes.iconS,
                  ),
                  tooltip: 'Edit',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: AppSizes.paddingXS),
                IconButton(
                  onPressed: () => _showVerifyPaymentDialog(student),
                  icon: Icon(
                    Icons.verified_user,
                    color: AppColors.accent,
                    size: AppSizes.iconS,
                  ),
                  tooltip: 'Verify Payment',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: AppSizes.paddingXS),
                IconButton(
                  onPressed: () => _showDeleteStudentDialog(student),
                  icon: Icon(
                    Icons.delete,
                    color: AppColors.error,
                    size: AppSizes.iconS,
                  ),
                  tooltip: 'Delete',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Get status color
  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return AppColors.success;
      case 'INACTIVE':
        return AppColors.error;
      case 'GRADUATED':
        return AppColors.info;
      case 'TRANSFERRED':
        return AppColors.accent;
      default:
        return AppColors.textSecondary;
    }
  }

  /// Load students
  void _loadStudents() async {
    final studentProvider = Provider.of<StudentProvider>(context, listen: false);
    await studentProvider.loadStudents();
  }

  /// Show add student dialog
  void _showAddStudentDialog() {
    showDialog(
      context: context,
      builder: (context) => const AddStudentDialog(),
    );
  }

  /// Show edit student dialog
  void _showEditStudentDialog(Student student) {
    showDialog(
      context: context,
      builder: (context) => EditStudentDialog(student: student),
    );
  }

  /// Show view student dialog
  void _showViewStudentDialog(Student student) {
    showDialog(
      context: context,
      builder: (context) => ViewStudentDialog(student: student),
    );
  }

  /// Show delete student dialog
  void _showDeleteStudentDialog(Student student) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Student'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Are you sure you want to delete this student?'),
            const SizedBox(height: AppSizes.paddingM),
            Text('Student Number: ${student.studentNo}'),
            Text('Name: ${student.fullName}'),
            const SizedBox(height: AppSizes.paddingM),
            const Text(
              'This action cannot be undone.',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.error,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final studentProvider = Provider.of<StudentProvider>(context, listen: false);
              final success = await studentProvider.deleteStudent(student.id!);
              
              if (success) {
                _showSuccessMessage('Student deleted successfully');
              } else {
                _showErrorMessage(studentProvider.errorMessage ?? 'Failed to delete student');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  /// Show verify payment dialog
  void _showVerifyPaymentDialog(Student student) {
    showDialog(
      context: context,
      builder: (context) => QuickVerifyDialog(),
    );
  }

  /// Show success message
  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Show error message
  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Handle navigation
  void _handleNavigation(String route) {
    if (route != AppRoutes.students) {
      Navigator.pushReplacementNamed(context, route);
    }
  }
}
