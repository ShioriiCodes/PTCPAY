import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../providers/payment_provider.dart';
import '../../../providers/fee_provider.dart';
import '../../../models/student_model.dart';
import '../../../models/fee_model.dart';
import '../../../models/receipt_model.dart';
import '../../../services/receipt_service.dart';
import '../../receipts/dialogs/print_preview_dialog.dart';

/// Record payment dialog for PTCPAY application
class RecordPaymentDialog extends StatefulWidget {
  const RecordPaymentDialog({super.key});

  @override
  State<RecordPaymentDialog> createState() => _RecordPaymentDialogState();
}

class _RecordPaymentDialogState extends State<RecordPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _studentNumberController = TextEditingController();
  final _amountController = TextEditingController();
  final _remarksController = TextEditingController();

  Student? _selectedStudent;
  Fee? _activeFee;
  String _generatedReceiptNo = '';
  String _selectedPaymentDate = '';

  bool _isLoading = false;
  bool _isSearchingStudent = false;
  bool _studentAlreadyPaid = false;

  @override
  void initState() {
    super.initState();
    _initializePaymentDate();
    _loadActiveFee();
  }

  @override
  void dispose() {
    _studentNumberController.dispose();
    _amountController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  /// Initialize payment date with today's date
  void _initializePaymentDate() {
    final now = DateTime.now();
    _selectedPaymentDate = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  /// Load active fee
  void _loadActiveFee() async {
    final feeProvider = Provider.of<FeeProvider>(context, listen: false);
    final activeFee = await feeProvider.getActiveFee();
    
    if (activeFee != null) {
      setState(() {
        _activeFee = activeFee;
        _amountController.text = activeFee.amount.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 700,
        constraints: const BoxConstraints(maxHeight: 700),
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
                      // Student Search Section
                      _buildSectionHeader('Student Information'),
                      const SizedBox(height: AppSizes.paddingM),
                      
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _studentNumberController,
                              decoration: InputDecoration(
                                labelText: 'Student Number *',
                                prefixIcon: const Icon(Icons.person_search),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  onPressed: _searchStudent,
                                  icon: _isSearchingStudent
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        )
                                      : const Icon(Icons.search),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter student number';
                                }
                                if (_selectedStudent == null) {
                                  return 'Please search and select a student';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppSizes.paddingM),
                          Expanded(
                            flex: 3,
                            child: _selectedStudent != null
                                ? Container(
                                    padding: const EdgeInsets.all(AppSizes.paddingM),
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(AppSizes.radiusS),
                                      border: Border.all(color: AppColors.success.withOpacity(0.3)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.check_circle,
                                              color: AppColors.success,
                                              size: AppSizes.iconS,
                                            ),
                                            const SizedBox(width: AppSizes.paddingS),
                                            Text(
                                              _selectedStudent!.fullName,
                                              style: TextStyle(
                                                color: AppColors.success,
                                                fontSize: AppSizes.fontS,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: AppSizes.paddingXS),
                                        Text(
                                          '${_selectedStudent!.course} - ${_selectedStudent!.yearLevel}',
                                          style: TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: AppSizes.fontXS,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : Container(
                                    padding: const EdgeInsets.all(AppSizes.paddingM),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(AppSizes.radiusS),
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    child: Text(
                                      'Search student to view details',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: AppSizes.fontS,
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                      
                      if (_studentAlreadyPaid)
                        Container(
                          margin: const EdgeInsets.only(top: AppSizes.paddingM),
                          padding: const EdgeInsets.all(AppSizes.paddingM),
                          decoration: BoxDecoration(
                            color: AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppSizes.radiusS),
                            border: Border.all(color: AppColors.error.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.warning,
                                color: AppColors.error,
                                size: AppSizes.iconS,
                              ),
                              const SizedBox(width: AppSizes.paddingS),
                              Expanded(
                                child: Text(
                                  'Student has already paid for this Academic Year',
                                  style: TextStyle(
                                    color: AppColors.error,
                                    fontSize: AppSizes.fontS,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      
                      const SizedBox(height: AppSizes.paddingXL),
                      
                      // Academic Year and Fee Section
                      _buildSectionHeader('Academic Year & Fee'),
                      const SizedBox(height: AppSizes.paddingM),
                      
                      _activeFee != null
                          ? Container(
                              padding: const EdgeInsets.all(AppSizes.paddingM),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(AppSizes.radiusS),
                                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.school,
                                    color: AppColors.primary,
                                    size: AppSizes.iconM,
                                  ),
                                  const SizedBox(width: AppSizes.paddingM),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Academic Year: ${_activeFee!.academicYear}',
                                          style: TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: AppSizes.fontS,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          'PTC Fee: ${_activeFee!.formattedAmount}',
                                          style: TextStyle(
                                            color: AppColors.primary,
                                            fontSize: AppSizes.fontM,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Container(
                              padding: const EdgeInsets.all(AppSizes.paddingM),
                              decoration: BoxDecoration(
                                color: AppColors.warning.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(AppSizes.radiusS),
                                border: Border.all(color: AppColors.warning.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.warning,
                                    color: AppColors.warning,
                                    size: AppSizes.iconM,
                                  ),
                                  const SizedBox(width: AppSizes.paddingM),
                                  Expanded(
                                    child: Text(
                                      'No active fee configured. Please set an active fee first.',
                                      style: TextStyle(
                                        color: AppColors.warning,
                                        fontSize: AppSizes.fontS,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                      
                      const SizedBox(height: AppSizes.paddingXL),
                      
                      // Payment Details Section
                      _buildSectionHeader('Payment Details'),
                      const SizedBox(height: AppSizes.paddingM),
                      
                      Row(
                        children: [
                          // Receipt Number
                          Expanded(
                            child: TextFormField(
                              initialValue: _generatedReceiptNo,
                              decoration: const InputDecoration(
                                labelText: 'Receipt Number',
                                prefixIcon: Icon(Icons.receipt),
                                border: OutlineInputBorder(),
                                filled: true,
                                fillColor: AppColors.background,
                              ),
                              readOnly: true,
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSizes.paddingM),
                          // Generate Receipt Button
                          ElevatedButton.icon(
                            onPressed: _generateReceiptNumber,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Generate'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accent,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppSizes.paddingM),
                      
                      Row(
                        children: [
                          // Payment Date
                          Expanded(
                            child: TextFormField(
                              initialValue: _selectedPaymentDate,
                              decoration: const InputDecoration(
                                labelText: 'Payment Date',
                                prefixIcon: Icon(Icons.calendar_today),
                                border: OutlineInputBorder(),
                              ),
                              readOnly: true,
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSizes.paddingM),
                          // Amount
                          Expanded(
                            child: TextFormField(
                              controller: _amountController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Amount *',
                                prefixIcon: Icon(Icons.attach_money),
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter amount';
                                }
                                try {
                                  final amount = double.parse(value);
                                  if (amount <= 0) {
                                    return 'Amount must be greater than 0';
                                  }
                                } catch (e) {
                                  return 'Please enter a valid amount';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: AppSizes.paddingM),
                      
                      // Remarks
                      TextFormField(
                        controller: _remarksController,
                        decoration: const InputDecoration(
                          labelText: 'Remarks',
                          prefixIcon: Icon(Icons.note),
                          border: OutlineInputBorder(),
                          hintText: 'Enter payment remarks (optional)',
                        ),
                        maxLines: 3,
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
            Icons.payment,
            color: Colors.white,
            size: AppSizes.iconL,
          ),
          const SizedBox(width: AppSizes.paddingM),
          Text(
            'Record Payment',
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
            onPressed: (_isLoading || _studentAlreadyPaid || _activeFee == null) ? null : _recordPayment,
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
                : const Text('Record Payment'),
          ),
        ],
      ),
    );
  }

  /// Search student
  void _searchStudent() async {
    if (_studentNumberController.text.trim().isEmpty) {
      _showErrorMessage('Please enter student number');
      return;
    }

    setState(() {
      _isSearchingStudent = true;
      _selectedStudent = null;
      _studentAlreadyPaid = false;
    });

    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    final student = await paymentProvider.getStudentByNumber(_studentNumberController.text.trim());

    if (student != null) {
      // Check if student already paid
      final existingPayment = await paymentProvider.checkStudentPaymentStatus(student.id!);
      
      setState(() {
        _selectedStudent = student;
        _studentAlreadyPaid = existingPayment != null;
        _isSearchingStudent = false;
      });
    } else {
      setState(() {
        _isSearchingStudent = false;
      });
      _showErrorMessage('Student not found');
    }
  }

  /// Generate receipt number
  void _generateReceiptNumber() async {
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    
    try {
      final receiptNo = await paymentProvider.generateReceiptNumber();
      setState(() {
        _generatedReceiptNo = receiptNo;
      });
    } catch (e) {
      _showErrorMessage('Failed to generate receipt number');
    }
  }

  /// Record payment
  void _recordPayment() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedStudent == null) {
      _showErrorMessage('Please search and select a student');
      return;
    }

    if (_activeFee == null) {
      _showErrorMessage('No active fee configured');
      return;
    }

    if (_generatedReceiptNo.isEmpty) {
      _showErrorMessage('Please generate receipt number');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    
    final success = await paymentProvider.recordPayment(
      studentId: _selectedStudent!.id!,
      feeId: _activeFee!.id!,
      amount: double.parse(_amountController.text.trim()),
      receiptNo: _generatedReceiptNo,
      paymentDate: _selectedPaymentDate,
      remarks: _remarksController.text.trim().isEmpty 
          ? null 
          : _remarksController.text.trim(),
      createdBy: paymentProvider.getCurrentUserId(),
    );

    setState(() {
      _isLoading = false;
    });

    if (success) {
      Navigator.of(context).pop();
      _showReceiptOptionsDialog();
    } else {
      _showErrorMessage(paymentProvider.errorMessage ?? 'Failed to record payment');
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

  /// Show receipt options dialog
  void _showReceiptOptionsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Payment Recorded Successfully'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Receipt Number: $_generatedReceiptNo',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            const Text('Would you like to print or preview the receipt?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              _printReceipt();
            },
            icon: const Icon(Icons.print),
            label: const Text('Print Receipt'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              _previewReceipt();
            },
            icon: const Icon(Icons.visibility),
            label: const Text('Preview Receipt'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// Print receipt
  void _printReceipt() async {
    try {
      // Create receipt from payment data
      final receipt = Receipt.fromPayment(
        receiptNo: _generatedReceiptNo,
        studentNo: _selectedStudent?.studentNo ?? '',
        studentName: '${_selectedStudent?.firstname ?? ''} ${_selectedStudent?.lastname ?? ''}',
        course: _selectedStudent?.course ?? '',
        yearLevel: _selectedStudent?.yearLevel ?? '',
        campus: _selectedStudent?.campus ?? '',
        academicYear: _activeFee?.academicYear ?? '',
        amount: double.tryParse(_amountController.text) ?? 0.0,
        paymentDate: _selectedPaymentDate,
        paymentStatus: 'PAID',
        recordedBy: 'User ${Provider.of<PaymentProvider>(context, listen: false).getCurrentUserId()}',
      );

      await ReceiptService.printReceipt(receipt);
      _showSuccessMessage('Print dialog opened');
    } catch (e) {
      _showErrorMessage('Failed to print receipt: $e');
    }
  }

  /// Preview receipt
  void _previewReceipt() async {
    try {
      // Create receipt from payment data
      final receipt = Receipt.fromPayment(
        receiptNo: _generatedReceiptNo,
        studentNo: _selectedStudent?.studentNo ?? '',
        studentName: '${_selectedStudent?.firstname ?? ''} ${_selectedStudent?.lastname ?? ''}',
        course: _selectedStudent?.course ?? '',
        yearLevel: _selectedStudent?.yearLevel ?? '',
        campus: _selectedStudent?.campus ?? '',
        academicYear: _activeFee?.academicYear ?? '',
        amount: double.tryParse(_amountController.text) ?? 0.0,
        paymentDate: _selectedPaymentDate,
        paymentStatus: 'PAID',
        recordedBy: 'User ${Provider.of<PaymentProvider>(context, listen: false).getCurrentUserId()}',
      );

      showDialog(
        context: context,
        builder: (context) => PrintPreviewDialog(receipt: receipt),
      );
    } catch (e) {
      _showErrorMessage('Failed to preview receipt: $e');
    }
  }
}
