import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/custom_appbar.dart';
import '../../routes/app_routes.dart';
import '../../providers/fee_provider.dart';
import '../../models/fee_model.dart';
import 'dialogs/add_fee_dialog.dart';
import 'dialogs/edit_fee_dialog.dart';
import 'dialogs/view_fee_dialog.dart';

/// PTC Fees management screen for PTCPAY application
class FeesScreen extends StatefulWidget {
  const FeesScreen({super.key});

  @override
  State<FeesScreen> createState() => _FeesScreenState();
}

class _FeesScreenState extends State<FeesScreen> {
  String _currentRoute = AppRoutes.fees;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFees();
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
                    title: 'PTC Fee Management',
                    actions: [
                      IconButton(
                        onPressed: _loadFees,
                        icon: const Icon(Icons.refresh),
                        tooltip: 'Refresh',
                      ),
                      const SizedBox(width: AppSizes.paddingS),
                      ElevatedButton.icon(
                        onPressed: _showAddFeeDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Fee'),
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
    return Consumer<FeeProvider>(
      builder: (context, feeProvider, child) {
        if (feeProvider.isLoading) {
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
              // Current Active Fee Card
              _buildCurrentActiveFeeCard(feeProvider),
              
              // Header with search and filters
              _buildHeader(feeProvider),
              
              // Data table
              Expanded(
                child: _buildFeesTable(feeProvider),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build current active fee card
  Widget _buildCurrentActiveFeeCard(FeeProvider feeProvider) {
    final activeFee = feeProvider.activeFee;
    
    return Container(
      margin: const EdgeInsets.all(AppSizes.paddingL),
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary.withOpacity(0.1), AppColors.primary.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.account_balance_wallet,
            color: AppColors.primary,
            size: AppSizes.iconXL,
          ),
          const SizedBox(width: AppSizes.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Active Fee',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppSizes.fontS,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingXS),
                if (activeFee != null)
                  Row(
                    children: [
                      Text(
                        'Academic Year: ${activeFee.academicYear}',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: AppSizes.fontM,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: AppSizes.paddingL),
                      Text(
                        'Amount: ${activeFee.formattedAmount}',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: AppSizes.fontM,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    'No active fee set',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppSizes.fontM,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build header section with search and filters
  Widget _buildHeader(FeeProvider feeProvider) {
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
                'Search Fees',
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
                flex: 2,
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search academic year or amount...',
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
                    feeProvider.setSearchQuery(value);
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
                  value: feeProvider.selectedStatus.isEmpty ? 'All Status' : feeProvider.selectedStatus,
                  underline: Container(),
                  hint: const Text('All Status'),
                  items: ['All Status', ...feeProvider.availableStatuses].map((status) {
                    return DropdownMenuItem(value: status, child: Text(status));
                  }).toList(),
                  onChanged: (value) {
                    if (value == 'All Status') {
                      feeProvider.setStatusFilter('');
                    } else {
                      feeProvider.setStatusFilter(value!);
                    }
                  },
                ),
              ),
              
              const SizedBox(width: AppSizes.paddingM),
              
              // Clear filters button
              IconButton(
                onPressed: () {
                  _searchController.clear();
                  feeProvider.clearFilters();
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

  /// Build fees data table
  Widget _buildFeesTable(FeeProvider feeProvider) {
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
                    'PTC Fee Amount',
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
                    'Status',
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
                    'Description',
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
                    'Created Date',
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
          if (feeProvider.fees.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.account_balance_wallet,
                      size: AppSizes.iconXL,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: AppSizes.paddingM),
                    Text(
                      'No fees found',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppSizes.fontM,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingS),
                    Text(
                      'Add your first PTC fee to get started',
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
                itemCount: feeProvider.fees.length,
                itemBuilder: (context, index) {
                  final fee = feeProvider.fees[index];
                  return _buildFeeRow(fee, feeProvider);
                },
              ),
            ),
        ],
      ),
    );
  }

  /// Build fee data row
  Widget _buildFeeRow(Fee fee, FeeProvider feeProvider) {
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
              fee.academicYear,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppSizes.fontS,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              fee.formattedAmount,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: AppSizes.fontS,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingS,
                vertical: AppSizes.paddingXS,
              ),
              decoration: BoxDecoration(
                color: _getStatusColor(fee.status),
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
              ),
              child: Text(
                fee.status,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: AppSizes.fontXS,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              fee.description ?? 'No description',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontS,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              _formatDate(fee.createdAt),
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
                  onPressed: () => _showViewFeeDialog(fee),
                  icon: Icon(
                    Icons.visibility,
                    color: AppColors.info,
                    size: AppSizes.iconS,
                  ),
                  tooltip: 'View',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: AppSizes.paddingXS),
                IconButton(
                  onPressed: () => _showEditFeeDialog(fee),
                  icon: Icon(
                    Icons.edit,
                    color: AppColors.primary,
                    size: AppSizes.iconS,
                  ),
                  tooltip: 'Edit',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: AppSizes.paddingXS),
                if (!fee.isActive)
                  IconButton(
                    onPressed: () => _showActivateFeeDialog(fee),
                    icon: Icon(
                      Icons.check_circle,
                      color: AppColors.success,
                      size: AppSizes.iconS,
                    ),
                    tooltip: 'Activate',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                if (!fee.isActive) const SizedBox(width: AppSizes.paddingXS),
                IconButton(
                  onPressed: fee.isActive ? null : () => _showDeleteFeeDialog(fee),
                  icon: Icon(
                    Icons.delete,
                    color: fee.isActive ? AppColors.textSecondary : AppColors.error,
                    size: AppSizes.iconS,
                  ),
                  tooltip: fee.isActive ? 'Cannot delete active fee' : 'Delete',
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

  /// Get status color
  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return AppColors.success;
      case 'INACTIVE':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  /// Format date
  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  /// Load fees
  void _loadFees() async {
    final feeProvider = Provider.of<FeeProvider>(context, listen: false);
    await feeProvider.loadFees();
  }

  /// Show add fee dialog
  void _showAddFeeDialog() {
    showDialog(
      context: context,
      builder: (context) => const AddFeeDialog(),
    );
  }

  /// Show edit fee dialog
  void _showEditFeeDialog(Fee fee) {
    showDialog(
      context: context,
      builder: (context) => EditFeeDialog(fee: fee),
    );
  }

  /// Show view fee dialog
  void _showViewFeeDialog(Fee fee) {
    showDialog(
      context: context,
      builder: (context) => ViewFeeDialog(fee: fee),
    );
  }

  /// Show activate fee dialog
  void _showActivateFeeDialog(Fee fee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Activate Fee'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Set this fee as active?'),
            const SizedBox(height: AppSizes.paddingM),
            Text('Academic Year: ${fee.academicYear}'),
            Text('Amount: ${fee.formattedAmount}'),
            const SizedBox(height: AppSizes.paddingM),
            const Text(
              'Current active fee will be deactivated.',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.warning,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final feeProvider = Provider.of<FeeProvider>(context, listen: false);
              final success = await feeProvider.activateFee(fee.id!);
              
              if (success) {
                _showSuccessMessage('Fee activated successfully');
              } else {
                _showErrorMessage(feeProvider.errorMessage ?? 'Failed to activate fee');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
            ),
            child: const Text('Activate'),
          ),
        ],
      ),
    );
  }

  /// Show delete fee dialog
  void _showDeleteFeeDialog(Fee fee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Fee'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Delete Fee Record?'),
            const SizedBox(height: AppSizes.paddingM),
            Text('Academic Year: ${fee.academicYear}'),
            Text('Amount: ${fee.formattedAmount}'),
            const SizedBox(height: AppSizes.paddingM),
            const Text(
              'This action cannot be undone.',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.error,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final feeProvider = Provider.of<FeeProvider>(context, listen: false);
              final success = await feeProvider.deleteFee(fee.id!);
              
              if (success) {
                _showSuccessMessage('Fee deleted successfully');
              } else {
                _showErrorMessage(feeProvider.errorMessage ?? 'Failed to delete fee');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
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
    if (route != AppRoutes.fees) {
      Navigator.pushReplacementNamed(context, route);
    }
  }
}
