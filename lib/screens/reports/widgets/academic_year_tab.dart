import 'dart:io';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../providers/report_provider.dart';
import '../../../services/report_pdf_service.dart';

/// Academic year summary tab widget
class AcademicYearTab extends StatefulWidget {
  final ReportProvider reportProvider;

  const AcademicYearTab({
    super.key,
    required this.reportProvider,
  });

  @override
  State<AcademicYearTab> createState() => _AcademicYearTabState();
}

class _AcademicYearTabState extends State<AcademicYearTab> {
  String? _selectedAcademicYear;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Column(
        children: [
          // Academic year selector and actions
          _buildAcademicYearSelectorAndActions(),
          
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

  /// Build academic year selector and actions
  Widget _buildAcademicYearSelectorAndActions() {
    return Row(
      children: [
        // Academic year selector
        Expanded(
          flex: 2,
          child: DropdownButtonFormField<String>(
            value: _selectedAcademicYear,
            decoration: const InputDecoration(
              labelText: 'Select Academic Year',
              prefixIcon: Icon(Icons.school),
              border: OutlineInputBorder(),
            ),
            items: widget.reportProvider.availableAcademicYears.map((year) {
              return DropdownMenuItem<String>(
                value: year,
                child: Text(year),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedAcademicYear = value;
              });
            },
          ),
        ),
        
        const SizedBox(width: AppSizes.paddingM),
        
        // Actions
        Row(
          children: [
            IconButton(
              onPressed: _exportPdf,
              icon: Icon(
                Icons.picture_as_pdf,
                color: AppColors.accent,
              ),
              tooltip: 'Export PDF',
            ),
            IconButton(
              onPressed: _printReport,
              icon: Icon(
                Icons.print,
                color: AppColors.primary,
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
    if (widget.reportProvider.isLoadingAcademicYear || 
        widget.reportProvider.academicYearSummary.isEmpty) {
      return const SizedBox.shrink();
    }
    
    final academicYearData = widget.reportProvider.academicYearSummary;
    final totalStudents = academicYearData.fold<int>(0, (sum, year) => sum + (year['totalStudents'] as int));
    final totalPaid = academicYearData.fold<int>(0, (sum, year) => sum + (year['paidStudents'] as int));
    final totalCollection = academicYearData.fold<double>(0.0, (sum, year) => sum + (year['collectionAmount'] as double));
    final overallPaymentRate = totalStudents > 0 ? (totalPaid / totalStudents * 100) : 0.0;
    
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
              'Total Academic Years',
              '${academicYearData.length}',
              Icons.school,
              AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSizes.paddingM),
          Expanded(
            child: _buildSummaryCard(
              'Total Collection',
              widget.reportProvider.formatCurrency(totalCollection),
              Icons.account_balance_wallet,
              AppColors.success,
            ),
          ),
          const SizedBox(width: AppSizes.paddingM),
          Expanded(
            child: _buildSummaryCard(
              'Payment Rate',
              widget.reportProvider.formatPercentage(overallPaymentRate),
              Icons.trending_up,
              AppColors.info,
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
    if (widget.reportProvider.isLoadingAcademicYear) {
      return const Center(child: CircularProgressIndicator());
    }
    
    final academicYearData = widget.reportProvider.academicYearSummary;
    final filteredData = _selectedAcademicYear != null
        ? academicYearData.where((year) => year['academicYear'] == _selectedAcademicYear).toList()
        : academicYearData;
    
    if (filteredData.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.summarize,
              size: AppSizes.iconXL,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSizes.paddingM),
            Text(
              'No academic year data found',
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
                    'Total Students',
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
                    'Paid Students',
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
                    'Unpaid Students',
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
                    'Collection Amount',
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
                    'Payment Rate',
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
              itemCount: filteredData.length,
              itemBuilder: (context, index) {
                final year = filteredData[index];
                return _buildYearRow(year);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Build year row
  Widget _buildYearRow(Map<String, dynamic> year) {
    final isActive = year['status'] == 'ACTIVE';
    
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSizes.paddingS,
        horizontal: AppSizes.paddingM,
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.borderLight),
        ),
        color: isActive ? AppColors.primary.withOpacity(0.05) : null,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Text(
                  year['academicYear'],
                  style: TextStyle(
                    color: isActive ? AppColors.primary : AppColors.textPrimary,
                    fontSize: AppSizes.fontS,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                if (isActive) ...[
                  const SizedBox(width: AppSizes.paddingXS),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingXS,
                      vertical: AppSizes.paddingXS,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppSizes.radiusS),
                    ),
                    child: Text(
                      'ACTIVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: AppSizes.fontXS,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${year['totalStudents']}',
            textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppSizes.fontS,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${year['paidStudents']}',
              textAlign: TextAlign.center,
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
              '${year['unpaidStudents']}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.error,
                fontSize: AppSizes.fontS,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              widget.reportProvider.formatCurrency(year['collectionAmount']),
              textAlign: TextAlign.right,
              style: TextStyle(
                color: AppColors.accent,
                fontSize: AppSizes.fontS,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingXS,
                vertical: AppSizes.paddingXS,
              ),
              decoration: BoxDecoration(
                color: _getPaymentRateColor(year['paymentRate']).withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
                border: Border.all(color: _getPaymentRateColor(year['paymentRate']).withOpacity(0.3)),
              ),
              child: Text(
                widget.reportProvider.formatPercentage(year['paymentRate']),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _getPaymentRateColor(year['paymentRate']),
                  fontSize: AppSizes.fontXS,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Get payment rate color
  Color _getPaymentRateColor(double paymentRate) {
    if (paymentRate >= 80) {
      return AppColors.success;
    } else if (paymentRate >= 50) {
      return AppColors.warning;
    } else {
      return AppColors.error;
    }
  }

  /// Load data
  void _loadData() async {
    await Future.wait([
      widget.reportProvider.loadAcademicYearSummaryReport(),
      widget.reportProvider.loadAvailableAcademicYears(),
    ]);
  }

  /// Export PDF
  void _exportPdf() async {
    try {
      final filePath = await ReportPdfService.exportAcademicYearPdf(
        widget.reportProvider.academicYearSummary,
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
    try {
      final filePath = await ReportPdfService.exportAcademicYearPdf(
        widget.reportProvider.academicYearSummary,
      );
      
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async {
          final file = File(filePath);
          return await file.readAsBytes();
        },
        name: 'Academic Year Summary Report',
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
