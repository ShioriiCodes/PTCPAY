import 'dart:io';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../providers/report_provider.dart';
import '../../../services/report_pdf_service.dart';

/// Monthly collection tab widget
class MonthlyCollectionTab extends StatefulWidget {
  final ReportProvider reportProvider;

  const MonthlyCollectionTab({
    super.key,
    required this.reportProvider,
  });

  @override
  State<MonthlyCollectionTab> createState() => _MonthlyCollectionTabState();
}

class _MonthlyCollectionTabState extends State<MonthlyCollectionTab> {
  int? _selectedMonth;
  int? _selectedYear;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = now.month;
    _selectedYear = now.year;
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Column(
        children: [
          // Month/Year selector and actions
          _buildMonthYearSelectorAndActions(),
          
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

  /// Build month/year selector and actions
  Widget _buildMonthYearSelectorAndActions() {
    return Row(
      children: [
        // Month selector
        Expanded(
          child: InkWell(
            onTap: _selectMonth,
            child: Container(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_month,
                    color: AppColors.primary,
                    size: AppSizes.iconM,
                  ),
                  const SizedBox(width: AppSizes.paddingM),
                  Expanded(
                    child: Text(
                      _selectedMonth != null && _selectedYear != null
                          ? widget.reportProvider.formatMonthYear(_selectedYear!, _selectedMonth!)
                          : 'Select Month',
                      style: TextStyle(
                        color: _selectedMonth != null && _selectedYear != null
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
              onPressed: _selectedMonth != null ? _exportPdf : null,
              icon: Icon(
                Icons.picture_as_pdf,
                color: _selectedMonth != null ? AppColors.accent : AppColors.textSecondary,
              ),
              tooltip: 'Export PDF',
            ),
            IconButton(
              onPressed: _selectedMonth != null ? _printReport : null,
              icon: Icon(
                Icons.print,
                color: _selectedMonth != null ? AppColors.primary : AppColors.textSecondary,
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
    if (widget.reportProvider.isLoadingMonthlyCollection || 
        widget.reportProvider.monthlyCollection.isEmpty) {
      return const SizedBox.shrink();
    }
    
    final monthlyData = widget.reportProvider.monthlyCollection;
    final monthlyTransactions = monthlyData['monthlyTransactions'] as int;
    final monthlyTotal = monthlyData['monthlyTotal'] as double;
    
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
              'Monthly Transactions',
              '$monthlyTransactions',
              Icons.receipt_long,
              AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSizes.paddingM),
          Expanded(
            child: _buildSummaryCard(
              'Monthly Total',
              widget.reportProvider.formatCurrency(monthlyTotal),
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
    if (widget.reportProvider.isLoadingMonthlyCollection) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_selectedMonth == null || _selectedYear == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_month,
              size: AppSizes.iconXL,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSizes.paddingM),
            Text(
              'Select a month to view collection report',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontM,
              ),
            ),
          ],
        ),
      );
    }
    
    final monthlyData = widget.reportProvider.monthlyCollection;
    final dailyData = monthlyData['dailyData'] as List<Map<String, dynamic>>? ?? [];
    
    if (dailyData.isEmpty) {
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
              'No collections found for this month',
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
                    'Transactions',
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
                    'Collection Amount',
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
              itemCount: dailyData.length,
              itemBuilder: (context, index) {
                final day = dailyData[index];
                return _buildDayRow(day);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Build day row
  Widget _buildDayRow(Map<String, dynamic> day) {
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
              day['date'],
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${day['transactions']}',
              textAlign: TextAlign.center,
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
              widget.reportProvider.formatCurrency(day['amount']),
              textAlign: TextAlign.right,
              style: TextStyle(
                color: AppColors.success,
                fontSize: AppSizes.fontS,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Select month
  void _selectMonth() async {
    final now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_selectedYear ?? now.year, _selectedMonth ?? now.month),
      firstDate: DateTime(2020),
      lastDate: now,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    
    if (picked != null) {
      setState(() {
        _selectedMonth = picked.month;
        _selectedYear = picked.year;
      });
      _loadData();
    }
  }

  /// Load data
  void _loadData() async {
    if (_selectedMonth != null && _selectedYear != null) {
      await widget.reportProvider.loadMonthlyCollectionReport(_selectedYear!, _selectedMonth!);
    }
  }

  /// Export PDF
  void _exportPdf() async {
    if (_selectedMonth == null || _selectedYear == null) return;
    
    try {
      final filePath = await ReportPdfService.exportMonthlyCollectionPdf(
        widget.reportProvider.monthlyCollection,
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
    if (_selectedMonth == null || _selectedYear == null) return;
    
    try {
      final filePath = await ReportPdfService.exportMonthlyCollectionPdf(
        widget.reportProvider.monthlyCollection,
      );
      
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async {
          final file = File(filePath);
          return await file.readAsBytes();
        },
        name: 'Monthly Collection Report',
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
