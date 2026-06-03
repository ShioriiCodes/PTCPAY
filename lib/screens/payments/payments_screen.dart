import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/custom_appbar.dart';
import '../../routes/app_routes.dart';
import '../../providers/payment_provider.dart';
import '../../models/payment_model.dart';
import '../../models/receipt_model.dart';
import '../../services/receipt_service.dart';
import 'dialogs/record_payment_dialog.dart';
import 'dialogs/view_payment_dialog.dart';
import '../payment_verification/dialogs/quick_verify_dialog.dart';
import '../receipts/dialogs/print_preview_dialog.dart';

/// Payments management screen for PTCPAY application
class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  String _currentRoute = AppRoutes.payments;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPayments();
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
                    title: 'Payment Management',
                    actions: [
                      IconButton(
                        onPressed: _loadPayments,
                        icon: const Icon(Icons.refresh),
                        tooltip: 'Refresh',
                      ),
                      const SizedBox(width: AppSizes.paddingS),
                      ElevatedButton.icon(
                        onPressed: _showRecordPaymentDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Record Payment'),
                      ),
                      const SizedBox(width: AppSizes.paddingS),
                      ElevatedButton.icon(
                        onPressed: _showQuickVerifyDialog,
                        icon: const Icon(Icons.verified_user),
                        label: const Text('Verify Student'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.white,
                        ),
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
        if (paymentProvider.isLoading) {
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
              _buildHeader(paymentProvider),
              
              // Data table
              Expanded(
                child: _buildPaymentsTable(paymentProvider),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build header section with search and filters
  Widget _buildHeader(PaymentProvider paymentProvider) {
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
                'Search Transactions',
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
              // Search input
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search Student Number, Name, or Receipt Number...',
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
                    paymentProvider.setSearchQuery(value);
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
                  value: paymentProvider.selectedStatus.isEmpty ? 'All Status' : paymentProvider.selectedStatus,
                  underline: Container(),
                  hint: const Text('All Status'),
                  items: ['All Status', ...paymentProvider.availableStatuses].map((status) {
                    return DropdownMenuItem(value: status, child: Text(status));
                  }).toList(),
                  onChanged: (value) {
                    if (value == 'All Status') {
                      paymentProvider.setStatusFilter('');
                    } else {
                      paymentProvider.setStatusFilter(value!);
                    }
                  },
                ),
              ),
              
              const SizedBox(width: AppSizes.paddingM),
              
              // Clear filters button
              IconButton(
                onPressed: () {
                  _searchController.clear();
                  paymentProvider.clearFilters();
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

  /// Build payments data table
  Widget _buildPaymentsTable(PaymentProvider paymentProvider) {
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
                    'Receipt No',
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
                    'Student Number',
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
                    'Student Name',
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
                    'Date Paid',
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
          if (paymentProvider.payments.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.receipt_long,
                      size: AppSizes.iconXL,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: AppSizes.paddingM),
                    Text(
                      'No payments found',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppSizes.fontM,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingS),
                    Text(
                      'Record your first payment to get started',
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
                itemCount: paymentProvider.payments.length,
                itemBuilder: (context, index) {
                  final payment = paymentProvider.payments[index];
                  return _buildPaymentRow(payment, paymentProvider);
                },
              ),
            ),
        ],
      ),
    );
  }

  /// Build payment data row
  Widget _buildPaymentRow(Payment payment, PaymentProvider paymentProvider) {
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
              'STU-${payment.studentId.toString().padLeft(5, '0')}',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppSizes.fontS,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              'Student Name', // Will be updated when we join with student data
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppSizes.fontS,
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
            child: Row(
              children: [
                IconButton(
                  onPressed: () => _showViewPaymentDialog(payment),
                  icon: Icon(
                    Icons.visibility,
                    color: AppColors.info,
                    size: AppSizes.iconS,
                  ),
                  tooltip: 'View Details',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                if (payment.isPaid) ...[
                  const SizedBox(width: AppSizes.paddingXS),
                  IconButton(
                    onPressed: () => _printReceipt(payment),
                    icon: Icon(
                      Icons.print,
                      color: AppColors.primary,
                      size: AppSizes.iconS,
                    ),
                    tooltip: 'Print Receipt',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: AppSizes.paddingXS),
                  IconButton(
                    onPressed: () => _previewReceipt(payment),
                    icon: Icon(
                      Icons.receipt_long,
                      color: AppColors.accent,
                      size: AppSizes.iconS,
                    ),
                    tooltip: 'Preview Receipt',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Load payments
  void _loadPayments() async {
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    await paymentProvider.loadPayments();
  }

  /// Show record payment dialog
  void _showRecordPaymentDialog() {
    showDialog(
      context: context,
      builder: (context) => const RecordPaymentDialog(),
    );
  }

  /// Show quick verify dialog
  void _showQuickVerifyDialog() {
    showDialog(
      context: context,
      builder: (context) => const QuickVerifyDialog(),
    );
  }

  /// Show view payment dialog
  void _showViewPaymentDialog(Payment payment) {
    showDialog(
      context: context,
      builder: (context) => ViewPaymentDialog(payment: payment),
    );
  }

  /// Print receipt
  void _printReceipt(Payment payment) async {
    try {
      // Create receipt from payment data
      final receipt = Receipt.fromPayment(
        receiptNo: payment.receiptNo,
        studentNo: 'STU-${payment.studentId}', // Will be populated from student data
        studentName: 'Student Name', // Will be populated from student data
        course: 'Course', // Will be populated from student data
        yearLevel: 'Year Level', // Will be populated from student data
        campus: 'Campus', // Will be populated from student data
        academicYear: 'AY-${payment.feeId}', // Will be populated from fee data
        amount: payment.amount,
        paymentDate: payment.paymentDate,
        paymentStatus: payment.paymentStatus,
        recordedBy: 'User ${payment.createdBy}',
      );

      await ReceiptService.printReceipt(receipt);
      _showSuccessMessage('Print dialog opened');
    } catch (e) {
      _showErrorMessage('Failed to print receipt: $e');
    }
  }

  /// Preview receipt
  void _previewReceipt(Payment payment) async {
    try {
      // Create receipt from payment data
      final receipt = Receipt.fromPayment(
        receiptNo: payment.receiptNo,
        studentNo: 'STU-${payment.studentId}',
        studentName: 'Student Name',
        course: 'Course',
        yearLevel: 'Year Level',
        campus: 'Campus',
        academicYear: 'AY-${payment.feeId}',
        amount: payment.amount,
        paymentDate: payment.paymentDate,
        paymentStatus: payment.paymentStatus,
        recordedBy: 'User ${payment.createdBy}',
      );

      showDialog(
        context: context,
        builder: (context) => PrintPreviewDialog(receipt: receipt),
      );
    } catch (e) {
      _showErrorMessage('Failed to preview receipt: $e');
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

  /// Handle navigation
  void _handleNavigation(String route) {
    if (route != AppRoutes.payments) {
      Navigator.pushReplacementNamed(context, route);
    }
  }
}
