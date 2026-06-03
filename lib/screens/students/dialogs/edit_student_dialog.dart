import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../providers/student_provider.dart';
import '../../../models/student_model.dart';

/// Edit student dialog for PTCPAY application
class EditStudentDialog extends StatefulWidget {
  final Student student;

  const EditStudentDialog({
    super.key,
    required this.student,
  });

  @override
  State<EditStudentDialog> createState() => _EditStudentDialogState();
}

class _EditStudentDialogState extends State<EditStudentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _studentNoController = TextEditingController();
  final _firstnameController = TextEditingController();
  final _middlenameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _suffixController = TextEditingController();

  String _selectedCourse = 'BSIT';
  String _selectedYearLevel = '1st Year';
  String _selectedCampus = 'Quezon';
  String _selectedStatus = 'ACTIVE';

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeFields();
  }

  @override
  void dispose() {
    _studentNoController.dispose();
    _firstnameController.dispose();
    _middlenameController.dispose();
    _lastnameController.dispose();
    _suffixController.dispose();
    super.dispose();
  }

  /// Initialize form fields with student data
  void _initializeFields() {
    _studentNoController.text = widget.student.studentNo;
    _firstnameController.text = widget.student.firstname;
    _middlenameController.text = widget.student.middlename ?? '';
    _lastnameController.text = widget.student.lastname;
    _suffixController.text = widget.student.suffix ?? '';
    _selectedCourse = widget.student.course;
    _selectedYearLevel = widget.student.yearLevel;
    _selectedCampus = widget.student.campus;
    _selectedStatus = widget.student.status;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 800),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            _buildHeader(),
            
            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.paddingL),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Student Information Section
                      _buildSectionHeader('Student Information'),
                      const SizedBox(height: AppSizes.paddingM),
                      
                      Row(
                        children: [
                          // Student Number
                          Expanded(
                            child: TextFormField(
                              controller: _studentNoController,
                              decoration: const InputDecoration(
                                labelText: 'Student Number *',
                                prefixIcon: Icon(Icons.badge),
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter student number';
                                }
                                if (value.length < 3) {
                                  return 'Student number must be at least 3 characters';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppSizes.paddingM),
                          
                          // Suffix
                          Expanded(
                            child: TextFormField(
                              controller: _suffixController,
                              decoration: const InputDecoration(
                                labelText: 'Suffix',
                                prefixIcon: Icon(Icons.title),
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppSizes.paddingM),
                      
                      // Name fields
                      Row(
                        children: [
                          // First Name
                          Expanded(
                            child: TextFormField(
                              controller: _firstnameController,
                              decoration: const InputDecoration(
                                labelText: 'First Name *',
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter first name';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppSizes.paddingM),
                          
                          // Middle Name
                          Expanded(
                            child: TextFormField(
                              controller: _middlenameController,
                              decoration: const InputDecoration(
                                labelText: 'Middle Name',
                                prefixIcon: Icon(Icons.person_outline),
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppSizes.paddingM),
                      
                      // Last Name
                      TextFormField(
                        controller: _lastnameController,
                        decoration: const InputDecoration(
                          labelText: 'Last Name *',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter last name';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: AppSizes.paddingXL),
                      
                      // Academic Information Section
                      _buildSectionHeader('Academic Information'),
                      const SizedBox(height: AppSizes.paddingM),
                      
                      Row(
                        children: [
                          // Course
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedCourse,
                              decoration: const InputDecoration(
                                labelText: 'Course *',
                                prefixIcon: Icon(Icons.school),
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem(value: 'BSIT', child: Text('BSIT')),
                                DropdownMenuItem(value: 'BSBA', child: Text('BSBA')),
                                DropdownMenuItem(value: 'BSA', child: Text('BSA')),
                                DropdownMenuItem(value: 'BSHM', child: Text('BSHM')),
                                DropdownMenuItem(value: 'BSED', child: Text('BSED')),
                                DropdownMenuItem(value: 'BEED', child: Text('BEED')),
                                DropdownMenuItem(value: 'BSCRIM', child: Text('BSCRIM')),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedCourse = value!;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select a course';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppSizes.paddingM),
                          
                          // Year Level
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedYearLevel,
                              decoration: const InputDecoration(
                                labelText: 'Year Level *',
                                prefixIcon: Icon(Icons.trending_up),
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem(value: '1st Year', child: Text('1st Year')),
                                DropdownMenuItem(value: '2nd Year', child: Text('2nd Year')),
                                DropdownMenuItem(value: '3rd Year', child: Text('3rd Year')),
                                DropdownMenuItem(value: '4th Year', child: Text('4th Year')),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedYearLevel = value!;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select year level';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppSizes.paddingM),
                      
                      Row(
                        children: [
                          // Campus
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedCampus,
                              decoration: const InputDecoration(
                                labelText: 'Campus *',
                                prefixIcon: Icon(Icons.location_city),
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem(value: 'Quezon', child: Text('Quezon')),
                                DropdownMenuItem(value: 'Narra', child: Text('Narra')),
                                DropdownMenuItem(value: 'Rizal', child: Text('Rizal')),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedCampus = value!;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select a campus';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppSizes.paddingM),
                          
                          // Status
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedStatus,
                              decoration: const InputDecoration(
                                labelText: 'Status',
                                prefixIcon: Icon(Icons.toggle_on),
                                border: OutlineInputBorder(),
                              ),
                              items: const [
                                DropdownMenuItem(value: 'ACTIVE', child: Text('ACTIVE')),
                                DropdownMenuItem(value: 'INACTIVE', child: Text('INACTIVE')),
                                DropdownMenuItem(value: 'GRADUATED', child: Text('GRADUATED')),
                                DropdownMenuItem(value: 'TRANSFERRED', child: Text('TRANSFERRED')),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedStatus = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Footer
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  /// Build dialog header
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppSizes.radiusL),
          topRight: Radius.circular(AppSizes.radiusL),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.edit,
            color: Colors.white,
            size: AppSizes.iconL,
          ),
          const SizedBox(width: AppSizes.paddingM),
          Text(
            'Edit Student',
            style: TextStyle(
              color: Colors.white,
              fontSize: AppSizes.fontL,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: Colors.white),
          ),
        ],
      ),
    );
  }

  /// Build section header
  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: AppSizes.fontM,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  /// Build dialog footer
  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.borderLight),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          const SizedBox(width: AppSizes.paddingM),
          ElevatedButton(
            onPressed: _isLoading ? null : _updateStudent,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text('Update Student'),
          ),
        ],
      ),
    );
  }

  /// Update student
  void _updateStudent() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final studentProvider = Provider.of<StudentProvider>(context, listen: false);
    
    final success = await studentProvider.updateStudent(
      studentId: widget.student.id!,
      studentNo: _studentNoController.text.trim(),
      firstname: _firstnameController.text.trim(),
      middlename: _middlenameController.text.trim().isEmpty 
          ? null 
          : _middlenameController.text.trim(),
      lastname: _lastnameController.text.trim(),
      suffix: _suffixController.text.trim().isEmpty 
          ? null 
          : _suffixController.text.trim(),
      course: _selectedCourse,
      yearLevel: _selectedYearLevel,
      campus: _selectedCampus,
      status: _selectedStatus,
    );

    setState(() {
      _isLoading = false;
    });

    if (success) {
      Navigator.of(context).pop();
      _showSuccessMessage('Student updated successfully');
    } else {
      _showErrorMessage(studentProvider.errorMessage ?? 'Failed to update student');
    }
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
}
