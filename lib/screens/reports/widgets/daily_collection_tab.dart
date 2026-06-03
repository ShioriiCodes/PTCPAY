import 'dart:io';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../providers/report_provider.dart';
import '../../../services/report_pdf_service.dart';

/// Daily collection tab widget
class DailyCollectionTab extends StatefulWidget {
  final ReportProvider reportProvider;

  const DailyCollectionTab({
    super.key,
    required this.reportProvider,
  });

  @override
  State<DailyCollectionTab> createState() => _DailyCollectionTabState();
}

class _DailyCollectionTabState extends State<DailyCollectionTab> {
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Column(
        children: [
          // Date selector and actions
          _buildDateSelectorAndActions(),
          
          const SizedBox(height: AppSizes.paddingM),
          
          // Summary section
          _buildSummarySection(),
          
          const SizedBox(height: AppSizes.paddingM),
          
          // Data table
          Expanded(
            child: _buildDataTable(),
          ),
        ],
      ),
    );
  }

  /// Build date selector and actions
  Widget _buildDateSelectorAndActions() {
    return Row(
      children: [
        // Date selector
        Expanded(
          flex: 2,
          child: InkWell(
            onTap: _selectDate,
            child: Container(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    color: AppColors.primary,
                    size: AppSizes.iconM,
                  ),
                  const SizedBox(width: AppSizes.paddingM),
                  Expanded(
                    child: Text(
                      _selectedDate != null
                          ? widget.reportProvider.formatDate(_selectedDate!)
                          : 'Select Date',
                      style: TextStyle(
                        color: _selectedDate != null
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        fontSize: AppSizes.fontM,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        
        const SizedBox(width: AppSizes.paddingM),
        
        // Actions
        Row(
          children: [
            IconButton(
              onPressed: _selectedDate != null ? _exportPdf : null,
              icon: Icon(
                Icons.picture_as_pdf,
                color: _selectedDate != null ? AppColors.accent : AppColors.textSecondary,
              ),
              tooltip: 'Export PDF',
            ),
            IconButton(
              onPressed: _selectedDate != null ? _printReport : null,
              icon: Icon(
                Icons.print,
                color: _selectedDate != null ? AppColors.primary : AppColors.textSecondary,
              ),
              tooltip: 'Print Report',
            ),
            IconButton(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh',
            ),
          ],
        ),
      ],
    );
  }

  /// Build summary section
  Widget _buildSummarySection() {
    if (widget.reportProvider.isLoadingDailyCollection || 
        widget.reportProvider.dailyCollection.isEmpty) {
      return const SizedBox.shrink();
    }
    
    final dailyData = widget.reportProvider.dailyCollection;
    final totalTransactions = dailyData['totalTransactions'] as int;
    final totalAmount = dailyData['totalAmount'] as double;
    
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryCard(
              'Total Transactions',
              '$totalTransactions',
              Icons.receipt_long,
              AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSizes.paddingM),
          Expanded(
            child: _buildSummaryCard(
              'Total Amount',
              widget.reportProvider.formatCurrency(totalAmount),
              Icons.account_balance_wallet,
              AppColors.success,
            ),
          ),
        ],
      ),
    );
  }

  /// Build summary card
  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: color,
            size: AppSizes.iconL,
          ),
          const SizedBox(width: AppSizes.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppSizes.fontS,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: AppSizes.fontL,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build data table
  Widget _buildDataTable() {
    if (widget.reportProvider.isLoadingDailyCollection) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_selectedDate == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today,
              size: AppSizes.iconXL,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSizes.paddingM),
            Text(
              'Select a date to view collection report',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontM,
              ),
            ),
          ],
        ),
      );
    }
    
    final dailyData = widget.reportProvider.dailyCollection;
    final payments = dailyData['payments'] as List<Map<String, dynamic>>? ?? [];
    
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
              'No collections found for this date',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontM,
              ),
            ),
          ],
        ),
      );
    }
    
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderLight),
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
      ),
      child: Column(
        children: [
          // Table header
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppSizes.radiusM),
                topRight: Radius.circular(AppSizes.radiusM),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Receipt No.',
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
                    'Date',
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
          
          // Table data
          Expanded(
            child: ListView.builder(
              itemCount: payments.length,
              itemBuilder: (context, index) {
                final payment = payments[index];
                return _buildPaymentRow(payment);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Build payment row
  Widget _buildPaymentRow(Map<String, dynamic> payment) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSizes.paddingS,
        horizontal: AppSizes.paddingM,
      ),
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
              payment['receiptNumber'],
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
              payment['studentName'],
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              widget.reportProvider.formatCurrency(payment['amount']),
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
              payment['date'],
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'User ${payment['recordedBy']}',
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

  /// Select date
  void _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _loadData();
    }
  }

  /// Load data
  void _loadData() async {
    if (_selectedDate != null) {
      await widget.reportProvider.loadDailyCollectionReport(_selectedDate!);
    }
  }

  /// Export PDF
  void _exportPdf() async {
    if (_selectedDate == null) return;
    
    try {
      final filePath = await ReportPdfService.exportDailyCollectionPdf(
        widget.reportProvider.dailyCollection,
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF exported successfully to: $filePath'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to export PDF: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// Print report
  void _printReport() async {
    if (_selectedDate == null) return;
    
    try {
      final filePath = await ReportPdfService.exportDailyCollectionPdf(
        widget.reportProvider.dailyCollection,
      );
      
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async {
          final file = File(filePath);
          return await file.readAsBytes();
        },
        name: 'Daily Collection Report',
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Print dialog opened'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to print report: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
