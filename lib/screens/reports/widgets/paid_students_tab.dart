import 'dart:io';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../providers/report_provider.dart';
import '../../../services/report_pdf_service.dart';

/// Paid students tab widget
class PaidStudentsTab extends StatefulWidget {
  final ReportProvider reportProvider;

  const PaidStudentsTab({
    super.key,
    required this.reportProvider,
  });

  @override
  State<PaidStudentsTab> createState() => _PaidStudentsTabState();
}

class _PaidStudentsTabState extends State<PaidStudentsTab> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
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
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Column(
        children: [
          // Search and actions
          _buildSearchAndActions(),
          
          const SizedBox(height: AppSizes.paddingM),
          
          // Data table
          Expanded(
            child: _buildDataTable(),
          ),
        ],
      ),
    );
  }

  /// Build search and actions section
  Widget _buildSearchAndActions() {
    return Row(
      children: [
        // Search field
        Expanded(
          flex: 2,
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Search paid students...',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      onPressed: _clearSearch,
                      icon: const Icon(Icons.clear),
                    )
                  : null,
            ),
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

  /// Build data table
  Widget _buildDataTable() {
    final filteredStudents = widget.reportProvider.filteredPaidStudents;
    
    if (widget.reportProvider.isLoadingPaidStudents) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (filteredStudents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people,
              size: AppSizes.iconXL,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSizes.paddingM),
            Text(
              'No paid students found',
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
                    'Student No.',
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
                    'Full Name',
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
                    'Course',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: AppSizes.fontS,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'Year',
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
                    'Campus',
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
                    'Receipt No.',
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
              ],
            ),
          ),
          
          // Table data
          Expanded(
            child: ListView.builder(
              itemCount: filteredStudents.length,
              itemBuilder: (context, index) {
                final student = filteredStudents[index];
                return _buildStudentRow(student);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Build student row
  Widget _buildStudentRow(Map<String, dynamic> student) {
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
              student['studentNumber'],
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              student['fullName'],
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              student['course'],
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              student['yearLevel'],
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              student['campus'],
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontS,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              student['receiptNumber'],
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
              widget.reportProvider.formatCurrency(student['amount']),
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
              student['datePaid'],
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

  /// Load data
  void _loadData() async {
    await widget.reportProvider.loadPaidStudentsReport();
  }

  /// Clear search
  void _clearSearch() {
    _searchController.clear();
  }

  /// On search changed
  void _onSearchChanged() {
    setState(() {});
  }

  /// Export PDF
  void _exportPdf() async {
    try {
      final filePath = await ReportPdfService.exportPaidStudentsPdf(
        widget.reportProvider.paidStudents,
        widget.reportProvider.activeFee,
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
      final filePath = await ReportPdfService.exportPaidStudentsPdf(
        widget.reportProvider.paidStudents,
        widget.reportProvider.activeFee,
      );
      
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async {
          final file = File(filePath);
          return await file.readAsBytes();
        },
        name: 'Paid Students Report',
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
