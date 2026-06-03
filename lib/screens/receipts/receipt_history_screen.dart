import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/custom_appbar.dart';
import '../../routes/app_routes.dart';
import '../../providers/payment_provider.dart';
import '../../models/receipt_model.dart';
import '../../models/payment_model.dart';
import 'dialogs/print_preview_dialog.dart';
import '../../services/receipt_service.dart';

/// Receipt history screen for PTCPAY application
class ReceiptHistoryScreen extends StatefulWidget {
  const ReceiptHistoryScreen({super.key});

  @override
  State<ReceiptHistoryScreen> createState() => _ReceiptHistoryScreenState();
}

class _ReceiptHistoryScreenState extends State<ReceiptHistoryScreen> {
  String _currentRoute = AppRoutes.receiptHistory;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<Payment> _filteredPayments = [];

  @override
  void initState() {
    super.initState();
    _loadPayments();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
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
                    title: 'Receipt History',
                    actions: [
                      IconButton(
                        onPressed: _loadPayments,
                        icon: const Icon(Icons.refresh),
                        tooltip: 'Refresh',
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
        final payments = _getFilteredPayments(paymentProvider.allPayments);
        
        return Container(
          margin: EdgeInsets.zero,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            children: [
              // Search section
              _buildSearchSection(),
              
              // Data table
              Expanded(
                child: _buildReceiptsTable(payments),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build search section
  Widget _buildSearchSection() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search receipts...',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: _clearSearch,
                        icon: const Icon(Icons.clear),
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.paddingL),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM, vertical: AppSizes.paddingS),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppSizes.radiusS),
            ),
            child: Text(
              '${_getFilteredPayments(_filteredPayments).length} receipts',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontS,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build receipts table
  Widget _buildReceiptsTable(List<Payment> payments) {
    if (payments.isEmpty) {
      return Center(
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
              'No receipts found',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontM,
              ),
            ),
            const SizedBox(height: AppSizes.paddingS),
            Text(
              'Receipts will appear here after payments are recorded',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: Column(
        children: [
          // Table header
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
          
          // Table data
          Expanded(
            child: ListView.builder(
              itemCount: payments.length,
              itemBuilder: (context, index) {
                final payment = payments[index];
                return _buildReceiptRow(payment);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Build receipt row
  Widget _buildReceiptRow(Payment payment) {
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
            flex: 3,
            child: Text(
              'Student Name', // Will be populated from student data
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
                  onPressed: () => _previewReceipt(payment),
                  icon: Icon(
                    Icons.visibility,
                    color: AppColors.info,
                    size: AppSizes.iconS,
                  ),
                  tooltip: 'Preview',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: AppSizes.paddingXS),
                IconButton(
                  onPressed: () => _printReceipt(payment),
                  icon: Icon(
                    Icons.print,
                    color: AppColors.primary,
                    size: AppSizes.iconS,
                  ),
                  tooltip: 'Print',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: AppSizes.paddingXS),
                IconButton(
                  onPressed: () => _downloadPdf(payment),
                  icon: Icon(
                    Icons.download,
                    color: AppColors.accent,
                    size: AppSizes.iconS,
                  ),
                  tooltip: 'Download PDF',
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

  /// Get filtered payments
  List<Payment> _getFilteredPayments(List<Payment> payments) {
    if (_searchQuery.isEmpty) {
      return payments.where((p) => p.isPaid).toList();
    }

    final query = _searchQuery.toLowerCase();
    return payments.where((payment) {
      if (!payment.isPaid) return false;
      
      return payment.receiptNo.toLowerCase().contains(query) ||
             payment.studentId.toString().contains(query) ||
             // Add student name search when available
             payment.formattedPaymentDate.contains(query);
    }).toList();
  }

  /// Load payments
  void _loadPayments() async {
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    await paymentProvider.loadPayments();
    setState(() {
      _filteredPayments = paymentProvider.allPayments;
    });
  }

  /// Clear search
  void _clearSearch() {
    _searchController.clear();
  }

  /// On search changed
  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
    });
  }

  /// Preview receipt
  void _previewReceipt(Payment payment) async {
    // Create receipt from payment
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

    showDialog(
      context: context,
      builder: (context) => PrintPreviewDialog(receipt: receipt),
    );
  }

  /// Print receipt
  void _printReceipt(Payment payment) async {
    // Create receipt from payment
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

    try {
      await ReceiptService.printReceipt(receipt);
      _showSuccessMessage('Print dialog opened');
    } catch (e) {
      _showErrorMessage('Failed to print: $e');
    }
  }

  /// Download PDF
  void _downloadPdf(Payment payment) async {
    // Create receipt from payment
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

    try {
      final pdfBytes = await ReceiptService.generateReceiptPdf(receipt);
      final filePath = await ReceiptService.saveReceiptPdf(receipt, pdfBytes);
      _showSuccessMessage('PDF saved to: $filePath');
    } catch (e) {
      _showErrorMessage('Failed to save PDF: $e');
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
    if (route != AppRoutes.receiptHistory) {
      Navigator.pushReplacementNamed(context, route);
    }
  }
}
