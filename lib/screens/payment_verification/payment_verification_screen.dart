import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/custom_appbar.dart';
import '../../routes/app_routes.dart';
import '../../providers/payment_provider.dart';
import '../../models/payment_verification_model.dart';
import 'dialogs/quick_verify_dialog.dart';

/// Payment verification screen for PTCPAY application
class PaymentVerificationScreen extends StatefulWidget {
  const PaymentVerificationScreen({super.key});

  @override
  State<PaymentVerificationScreen> createState() => _PaymentVerificationScreenState();
}

class _PaymentVerificationScreenState extends State<PaymentVerificationScreen> {
  String _currentRoute = AppRoutes.paymentVerification;
  final TextEditingController _studentNumberController = TextEditingController();
  final TextEditingController _studentNameController = TextEditingController();
  String _selectedSearchType = 'Student Number';

  @override
  void dispose() {
    _studentNumberController.dispose();
    _studentNameController.dispose();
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
                    title: 'Payment Verification',
                    actions: [
                      IconButton(
                        onPressed: _clearVerification,
                        icon: const Icon(Icons.clear),
                        tooltip: 'Clear',
                      ),
                      const SizedBox(width: AppSizes.paddingS),
                      ElevatedButton.icon(
                        onPressed: _showQuickVerifyDialog,
                        icon: const Icon(Icons.search),
                        label: const Text('Quick Verify'),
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
    return Consumer<PaymentProvider>(
      builder: (context, paymentProvider, child) {
        return Container(
          margin: EdgeInsets.zero,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            children: [
              // Header section
              _buildHeader(),
              
              // Search section
              _buildSearchSection(paymentProvider),
              
              // Results section
              Expanded(
                child: _buildResultsSection(paymentProvider),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build header section
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.verified_user,
                color: AppColors.primary,
                size: AppSizes.iconL,
              ),
              const SizedBox(width: AppSizes.paddingM),
              Text(
                'Payment Verification',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppSizes.fontL,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingS),
          Text(
            'Verify student payment status for the active academic year.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppSizes.fontS,
            ),
          ),
        ],
      ),
    );
  }

  /// Build search section
  Widget _buildSearchSection(PaymentProvider paymentProvider) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search type selector
          Row(
            children: [
              Text(
                'Search By:',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppSizes.fontM,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: AppSizes.paddingM),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: DropdownButton<String>(
                  value: _selectedSearchType,
                  underline: Container(),
                  items: const ['Student Number', 'Student Name'].map((type) {
                    return DropdownMenuItem(value: type, child: Text(type));
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedSearchType = value;
                        _studentNumberController.clear();
                        _studentNameController.clear();
                      });
                    }
                  },
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppSizes.paddingM),
          
          // Search input
          Row(
            children: [
              Expanded(
                flex: 3,
                child: _selectedSearchType == 'Student Number'
                    ? TextFormField(
                        controller: _studentNumberController,
                        decoration: const InputDecoration(
                          labelText: 'Student Number',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                      )
                    : TextFormField(
                        controller: _studentNameController,
                        decoration: const InputDecoration(
                          labelText: 'Student Name',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                      ),
              ),
              
              const SizedBox(width: AppSizes.paddingM),
              
              // Verify button
              ElevatedButton.icon(
                onPressed: paymentProvider.isVerifying ? null : _verifyStudent,
                icon: paymentProvider.isVerifying
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search),
                label: Text(paymentProvider.isVerifying ? 'Verifying...' : 'Verify'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
              
              const SizedBox(width: AppSizes.paddingM),
              
              // Reset button
              OutlinedButton.icon(
                onPressed: paymentProvider.isVerifying ? null : _resetSearch,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build results section
  Widget _buildResultsSection(PaymentProvider paymentProvider) {
    if (paymentProvider.isVerifying) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: AppSizes.paddingM),
            Text(
              'Verifying student payment...',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontM,
              ),
            ),
          ],
        ),
      );
    }

    if (paymentProvider.currentVerification == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: AppSizes.iconXL,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSizes.paddingM),
            Text(
              'No verification results',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontM,
              ),
            ),
            const SizedBox(height: AppSizes.paddingS),
            Text(
              'Search for a student to verify payment status',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Verification result card
          _buildVerificationResultCard(paymentProvider.currentVerification!),
          
          const SizedBox(height: AppSizes.paddingXL),
          
          // Payment history section
          _buildPaymentHistorySection(paymentProvider),
        ],
      ),
    );
  }

  /// Build verification result card
  Widget _buildVerificationResultCard(PaymentVerification verification) {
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
          Row(
            children: [
              Text(
                'Payment Status:',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppSizes.fontM,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: AppSizes.paddingM),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingM,
                  vertical: AppSizes.paddingS,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor(verification.paymentStatus),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: Text(
                  verification.paymentStatus,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: AppSizes.fontS,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppSizes.paddingL),
          
          // Student information
          Row(
            children: [
              Expanded(
                child: _buildInfoColumn(
                  'Student Information',
                  [
                    'Student Number: ${verification.studentNo}',
                    'Full Name: ${verification.studentName}',
                    'Course: ${verification.course}',
                    'Year Level: ${verification.yearLevel}',
                    'Campus: ${verification.campus}',
                  ],
                ),
              ),
              
              const SizedBox(width: AppSizes.paddingL),
              
              // Payment information
              Expanded(
                child: verification.isPaid
                    ? _buildInfoColumn(
                        'Payment Details',
                        [
                          'Receipt Number: ${verification.receiptNo}',
                          'Amount: ${verification.formattedAmount}',
                          'Payment Date: ${verification.formattedPaymentDate}',
                          'Academic Year: ${verification.academicYear}',
                          'Recorded By: ${verification.recordedBy}',
                        ],
                      )
                    : _buildInfoColumn(
                        'Payment Details',
                        [
                          'No payment found for the active academic year.',
                        ],
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build info column
  Widget _buildInfoColumn(String title, List<String> items) {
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

  /// Build payment history section
  Widget _buildPaymentHistorySection(PaymentProvider paymentProvider) {
    if (paymentProvider.studentPaymentHistory.isEmpty) {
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
            Text(
              'Payment History',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppSizes.fontM,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSizes.paddingM),
            Center(
              child: Text(
                'No payment history found',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppSizes.fontS,
                ),
              ),
            ),
          ],
        ),
      );
    }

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
          Text(
            'Payment History',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppSizes.fontM,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSizes.paddingM),
          
          // Payment history table
          _buildPaymentHistoryTable(paymentProvider.studentPaymentHistory),
        ],
      ),
    );
  }

  /// Build payment history table
  Widget _buildPaymentHistoryTable(List payments) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppSizes.radiusS),
                topRight: Radius.circular(AppSizes.radiusS),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Receipt Number',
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
                    'Academic Year',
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
                    'Amount',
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
                    'Payment Date',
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
                    'Recorded By',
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
          ...payments.map((payment) => _buildPaymentHistoryRow(payment)),
        ],
      ),
    );
  }

  /// Build payment history row
  Widget _buildPaymentHistoryRow(payment) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.borderLight),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              payment.receiptNo,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: AppSizes.fontS,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'AY-${payment.feeId}',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              payment.formattedAmount,
              style: TextStyle(
                color: AppColors.success,
                fontSize: AppSizes.fontS,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              payment.formattedPaymentDate,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'User ${payment.createdBy}',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontS,
              ),
            ),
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
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    
    if (_selectedSearchType == 'Student Number') {
      if (_studentNumberController.text.trim().isEmpty) {
        _showErrorMessage('Please enter student number');
        return;
      }
      
      final success = await paymentProvider.verifyStudentByNumber(_studentNumberController.text.trim());
      
      if (success) {
        _showSuccessMessage('Verification complete');
      } else {
        _showErrorMessage(paymentProvider.errorMessage ?? 'Verification failed');
      }
    } else {
      // Student name search would require additional implementation
      _showErrorMessage('Student name search not implemented yet');
    }
  }

  /// Reset search
  void _resetSearch() {
    _studentNumberController.clear();
    _studentNameController.clear();
    
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    paymentProvider.clearVerification();
  }

  /// Clear verification
  void _clearVerification() {
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    paymentProvider.clearVerification();
  }

  /// Show quick verify dialog
  void _showQuickVerifyDialog() {
    showDialog(
      context: context,
      builder: (context) => const QuickVerifyDialog(),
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
    if (route != AppRoutes.paymentVerification) {
      Navigator.pushReplacementNamed(context, route);
    }
  }
}
