import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../models/student_model.dart';

/// View student details dialog for PTCPAY application
class ViewStudentDialog extends StatelessWidget {
  final Student student;

  const ViewStudentDialog({
    super.key,
    required this.student,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 500,
        constraints: const BoxConstraints(maxHeight: 700),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            _buildHeader(context),
            
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.paddingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Student Information Section
                    _buildSectionHeader('Student Information'),
                    const SizedBox(height: AppSizes.paddingM),
                    
                    _buildInfoCard([
                      _buildInfoRow('Student Number', student.studentNo),
                      _buildInfoRow('Full Name', student.fullName),
                      if (student.suffix?.isNotEmpty == true)
                        _buildInfoRow('Suffix', student.suffix!),
                    ]),
                    
                    const SizedBox(height: AppSizes.paddingXL),
                    
                    // Academic Information Section
                    _buildSectionHeader('Academic Information'),
                    const SizedBox(height: AppSizes.paddingM),
                    
                    _buildInfoCard([
                      _buildInfoRow('Course', student.course),
                      _buildInfoRow('Year Level', student.yearLevel),
                      _buildInfoRow('Campus', student.campus),
                    ]),
                    
                    const SizedBox(height: AppSizes.paddingXL),
                    
                    // Status Information Section
                    _buildSectionHeader('Status Information'),
                    const SizedBox(height: AppSizes.paddingM),
                    
                    _buildInfoCard([
                      _buildInfoRow(
                        'Status', 
                        student.status,
                        statusBadge: true,
                      ),
                      _buildInfoRow('Created Date', _formatDate(student.createdAt)),
                      _buildInfoRow('Updated Date', _formatDate(student.updatedAt)),
                    ]),
                  ],
                ),
              ),
            ),
            
            // Footer
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  /// Build dialog header
  Widget _buildHeader(BuildContext context) {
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
            Icons.visibility,
            color: Colors.white,
            size: AppSizes.iconL,
          ),
          const SizedBox(width: AppSizes.paddingM),
          Text(
            'Student Details',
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

  /// Build info card
  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  /// Build info row
  Widget _buildInfoRow(String label, String value, {bool statusBadge = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontS,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          
          // Value
          Expanded(
            child: statusBadge
                ? _buildStatusBadge(value)
                : Text(
                    value,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: AppSizes.fontS,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// Build status badge
  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingM,
        vertical: AppSizes.paddingXS,
      ),
      decoration: BoxDecoration(
        color: _getStatusColor(status),
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: Colors.white,
          fontSize: AppSizes.fontXS,
          fontWeight: FontWeight.w600,
        ),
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

  /// Format date
  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }

  /// Build dialog footer
  Widget _buildFooter(BuildContext context) {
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
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
