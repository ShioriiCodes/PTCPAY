import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../models/payment_model.dart';

/// View payment details dialog for PTCPAY application
class ViewPaymentDialog extends StatelessWidget {
  final Payment payment;

  const ViewPaymentDialog({
    super.key,
    required this.payment,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 600,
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
                    // Payment Information Section
                    _buildSectionHeader('Payment Information'),
                    const SizedBox(height: AppSizes.paddingM),
                    
                    _buildInfoCard([
                      _buildInfoRow('Receipt Number', payment.receiptNo),
                      _buildInfoRow('Amount', payment.formattedAmount),
                      _buildInfoRow(
                        'Payment Status', 
                        payment.paymentStatus,
                        statusBadge: true,
                      ),
                      _buildInfoRow('Payment Date', payment.formattedPaymentDate),
                    ]),
                    
                    const SizedBox(height: AppSizes.paddingXL),
                    
                    // Student Information Section
                    _buildSectionHeader('Student Information'),
                    const SizedBox(height: AppSizes.paddingM),
                    
                    _buildInfoCard([
                      _buildInfoRow('Student ID', 'STU-${payment.studentId.toString().padLeft(5, '0')}'),
                      _buildInfoRow('Student Name', 'Student Name'), // Will be updated when we join with student data
                    ]),
                    
                    const SizedBox(height: AppSizes.paddingXL),
                    
                    // Academic Year Section
                    _buildSectionHeader('Academic Year Information'),
                    const SizedBox(height: AppSizes.paddingM),
                    
                    _buildInfoCard([
                      _buildInfoRow('Fee ID', 'AY-${payment.feeId}'),
                      _buildInfoRow('Academic Year', '2026-2027'), // Will be updated when we join with fee data
                    ]),
                    
                    const SizedBox(height: AppSizes.paddingXL),
                    
                    // Additional Information Section
                    _buildSectionHeader('Additional Information'),
                    const SizedBox(height: AppSizes.paddingM),
                    
                    _buildInfoCard([
                      _buildInfoRow('Remarks', payment.remarks ?? 'No remarks'),
                      _buildInfoRow('Recorded By', 'User ID: ${payment.createdBy}'),
                      _buildInfoRow('Created At', payment.formattedCreatedAt),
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
            Icons.receipt_long,
            color: Colors.white,
            size: AppSizes.iconL,
          ),
          const SizedBox(width: AppSizes.paddingM),
          Text(
            'Payment Details',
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
            width: 140,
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
      case 'PAID':
        return AppColors.success;
      case 'PARTIAL':
        return AppColors.warning;
      case 'REFUNDED':
        return AppColors.error;
      case 'VOID':
        return AppColors.textSecondary;
      default:
        return AppColors.textSecondary;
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
