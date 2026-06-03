import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../providers/payment_provider.dart';
import '../../../models/payment_verification_model.dart';

/// Quick verify dialog for PTCPAY application
class QuickVerifyDialog extends StatefulWidget {
  const QuickVerifyDialog({super.key});

  @override
  State<QuickVerifyDialog> createState() => _QuickVerifyDialogState();
}

class _QuickVerifyDialogState extends State<QuickVerifyDialog> {
  final TextEditingController _studentNumberController = TextEditingController();
  bool _isVerifying = false;

  @override
  void dispose() {
    _studentNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 500,
        constraints: const BoxConstraints(maxHeight: 600),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            _buildHeader(),
            
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.paddingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search section
                    _buildSearchSection(),
                    
                    const SizedBox(height: AppSizes.paddingXL),
                    
                    // Results section
                    _buildResultsSection(),
                  ],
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
            Icons.speed,
            color: Colors.white,
            size: AppSizes.iconL,
          ),
          const SizedBox(width: AppSizes.paddingM),
          Text(
            'Quick Verify Student',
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

  /// Build search section
  Widget _buildSearchSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Enter Student Number',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppSizes.fontM,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSizes.paddingM),
        
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _studentNumberController,
                decoration: const InputDecoration(
                  labelText: 'Student Number',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => _verifyStudent(),
              ),
            ),
            
            const SizedBox(width: AppSizes.paddingM),
            
            ElevatedButton.icon(
              onPressed: _isVerifying ? null : _verifyStudent,
              icon: _isVerifying
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.search),
              label: Text(_isVerifying ? 'Verifying...' : 'Verify'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build results section
  Widget _buildResultsSection() {
    return Consumer<PaymentProvider>(
      builder: (context, paymentProvider, child) {
        if (paymentProvider.isVerifying) {
          return const Center(
            child: Column(
              children: [
                CircularProgressIndicator(),
                SizedBox(height: AppSizes.paddingM),
                Text('Verifying...'),
              ],
            ),
          );
        }

        if (paymentProvider.currentVerification == null) {
          return Container(
            padding: const EdgeInsets.all(AppSizes.paddingL),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: const Center(
              child: Text(
                'Enter a student number to verify payment status',
                style: TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          );
        }

        return _buildVerificationResult(paymentProvider.currentVerification!);
      },
    );
  }

  /// Build verification result
  Widget _buildVerificationResult(PaymentVerification verification) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status badge
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingL,
                vertical: AppSizes.paddingM,
              ),
              decoration: BoxDecoration(
                color: _getStatusColor(verification.paymentStatus),
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
              ),
              child: Text(
                verification.paymentStatus,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: AppSizes.fontL,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: AppSizes.paddingL),
          
          // Student information
          _buildInfoSection('Student Information', [
            'Student Number: ${verification.studentNo}',
            'Full Name: ${verification.studentName}',
            'Course: ${verification.course}',
            'Year Level: ${verification.yearLevel}',
            'Campus: ${verification.campus}',
          ]),
          
          if (verification.isPaid) ...[
            const SizedBox(height: AppSizes.paddingM),
            
            // Payment information
            _buildInfoSection('Payment Details', [
              'Receipt Number: ${verification.receiptNo}',
              'Amount: ${verification.formattedAmount}',
              'Payment Date: ${verification.formattedPaymentDate}',
              'Academic Year: ${verification.academicYear}',
              'Recorded By: ${verification.recordedBy}',
            ]),
          ] else ...[
            const SizedBox(height: AppSizes.paddingM),
            
            // Unpaid message
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
                border: Border.all(color: AppColors.error.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info,
                    color: AppColors.error,
                    size: AppSizes.iconS,
                  ),
                  const SizedBox(width: AppSizes.paddingS),
                  Expanded(
                    child: Text(
                      'No payment found for the active academic year.',
                      style: TextStyle(
                        color: AppColors.error,
                        fontSize: AppSizes.fontS,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Build info section
  Widget _buildInfoSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppSizes.fontM,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSizes.paddingS),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingXS),
          child: Text(
            item,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppSizes.fontS,
            ),
          ),
        )),
      ],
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
            onPressed: () {
              _studentNumberController.clear();
              final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
              paymentProvider.clearVerification();
            },
            child: const Text('Clear'),
          ),
          const SizedBox(width: AppSizes.paddingM),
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

  /// Get status color
  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
        return AppColors.success;
      case 'UNPAID':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  /// Verify student
  void _verifyStudent() async {
    if (_studentNumberController.text.trim().isEmpty) {
      _showErrorMessage('Please enter student number');
      return;
    }

    setState(() {
      _isVerifying = true;
    });

    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    
    final success = await paymentProvider.verifyStudentByNumber(_studentNumberController.text.trim());
    
    setState(() {
      _isVerifying = false;
    });

    if (success) {
      _showSuccessMessage('Verification complete');
    } else {
      _showErrorMessage(paymentProvider.errorMessage ?? 'Verification failed');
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
