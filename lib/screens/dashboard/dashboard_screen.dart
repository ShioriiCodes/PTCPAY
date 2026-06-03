import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/dashboard_card.dart';
import '../../routes/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/fee_provider.dart';
import '../../providers/payment_provider.dart';
import '../../providers/report_provider.dart';

/// Dashboard screen for PTCPAY application
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _currentRoute = AppRoutes.dashboard;

  @override
  void initState() {
    super.initState();
    _loadReportData();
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
            child: Column(
              children: [
                // App bar
                CustomAppBar(
                  title: AppStrings.dashboard,
                  onMenuPressed: () {
                    // Handle menu toggle (for mobile responsiveness)
                  },
                ),
                
                // Dashboard content
                Expanded(
                  child: _buildDashboardContent(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build the dashboard content
  Widget _buildDashboardContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome section
          _buildWelcomeSection(),
          
          const SizedBox(height: AppSizes.paddingXL),
          
          // Statistics cards
          _buildStatisticsCards(),
          
          const SizedBox(height: AppSizes.paddingXL),
          
          // Quick actions section
          _buildQuickActionsSection(),
          
          const SizedBox(height: AppSizes.paddingXL),
          
          // Recent activity section
          _buildRecentActivitySection(),
        ],
      ),
    );
  }

  /// Build welcome section
  Widget _buildWelcomeSection() {
    final authProvider = Provider.of<AuthProvider>(context);
    
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
            ),
            child: Icon(
              Icons.waving_hand,
              color: AppColors.primary,
              size: AppSizes.iconXL,
            ),
          ),
          
          const SizedBox(width: AppSizes.paddingL),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back, ${authProvider.currentUserFullName}!',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppSizes.fontXL,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingXS),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.paddingS,
                        vertical: AppSizes.paddingXS,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppSizes.radiusS),
                      ),
                      child: Text(
                        authProvider.currentUserRole,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: AppSizes.fontS,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.paddingM),
                    Text(
                      'Here\'s what\'s happening with your payment management system today.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppSizes.fontM,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Date and time
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingM,
              vertical: AppSizes.paddingS,
            ),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppSizes.radiusS),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _getCurrentDate(),
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppSizes.fontS,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _getCurrentTime(),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppSizes.fontXS,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build statistics cards
  Widget _buildStatisticsCards() {
    return Consumer4<StudentProvider, FeeProvider, PaymentProvider, ReportProvider>(
      builder: (context, studentProvider, feeProvider, paymentProvider, reportProvider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.overview,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppSizes.fontL,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSizes.paddingM),
            
            Wrap(
              spacing: AppSizes.paddingL,
              runSpacing: AppSizes.paddingL,
              children: [
                // Total Students card
                DashboardCard(
                  title: AppStrings.totalStudents,
                  value: reportProvider.totalStudents.toString(),
                  icon: Icons.people,
                  iconColor: AppColors.info,
                  onTap: () => _handleNavigation(AppRoutes.students),
                  subtitle: 'Registered students',
                ),
                
                // Current PTC Fee card
                DashboardCard(
                  title: 'Current PTC Fee',
                  value: feeProvider.activeFee?.formattedAmount ?? '₱0',
                  icon: Icons.account_balance_wallet,
                  iconColor: AppColors.accent,
                  onTap: () => _handleNavigation(AppRoutes.fees),
                  subtitle: feeProvider.activeFee?.academicYear ?? 'No active fee',
                ),
            
            // Total Paid card
            DashboardCard(
              title: AppStrings.totalPaid,
              value: reportProvider.paidStudentsCount.toString(),
              icon: Icons.check_circle,
              iconColor: AppColors.success,
              onTap: () => _handleNavigation(AppRoutes.paymentVerification),
              subtitle: 'Completed payments',
            ),
            
            // Total Unpaid card
            DashboardCard(
              title: AppStrings.totalUnpaid,
              value: reportProvider.unpaidStudentsCount.toString(),
              icon: Icons.pending,
              iconColor: AppColors.warning,
              onTap: () => _handleNavigation(AppRoutes.paymentVerification),
              subtitle: 'Pending payments',
            ),
            
              // Today's Collection card
              DashboardCard(
                title: AppStrings.todaysCollection,
                value: reportProvider.formatCurrency(
                  reportProvider.todayCollection,
                ),
                icon: Icons.trending_up,
                iconColor: AppColors.accent,
                onTap: () => _handleNavigation(AppRoutes.reports),
                subtitle: 'Collected today',
              ),
            ],
          ),
        ],
      );
    },
  );
}

  /// Build quick actions section
  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.quickActions,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppSizes.fontL,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSizes.paddingM),
        
        Container(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.person_add,
                  label: 'Add Student',
                  color: AppColors.info,
                  onTap: () => _handleNavigation(AppRoutes.students),
                ),
              ),
              const SizedBox(width: AppSizes.paddingL),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.payment,
                  label: 'Add Payment',
                  color: AppColors.success,
                  onTap: () => _handleNavigation(AppRoutes.payments),
                ),
              ),
              const SizedBox(width: AppSizes.paddingL),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.assessment,
                  label: 'Generate Report',
                  color: AppColors.accent,
                  onTap: () => _handleNavigation(AppRoutes.reports),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build quick action button
  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: AppSizes.iconXL,
            ),
            const SizedBox(height: AppSizes.paddingS),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: AppSizes.fontS,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Build recent activity section
  Widget _buildRecentActivitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.recentActivity,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppSizes.fontL,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSizes.paddingM),
        
        Container(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            children: [
              _buildActivityItem(
                icon: Icons.info,
                title: 'System initialized',
                description: 'PTCPAY system has been successfully set up',
                time: 'Just now',
                color: AppColors.info,
              ),
              const Divider(height: AppSizes.paddingL),
              _buildActivityItem(
                icon: Icons.storage,
                title: 'Database created',
                description: 'Database tables have been initialized',
                time: 'Just now',
                color: AppColors.success,
              ),
              const Divider(height: AppSizes.paddingL),
              _buildActivityItem(
                icon: Icons.admin_panel_settings,
                title: 'Admin account created',
                description: 'Default admin account is ready for use',
                time: 'Just now',
                color: AppColors.accent,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build activity item
  Widget _buildActivityItem({
    required IconData icon,
    required String title,
    required String description,
    required String time,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppSizes.radiusS),
          ),
          child: Icon(
            icon,
            color: color,
            size: AppSizes.iconM,
          ),
        ),
        
        const SizedBox(width: AppSizes.paddingM),
        
        Expanded(
          child: Column(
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
              const SizedBox(height: AppSizes.paddingXS),
              Text(
                description,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppSizes.fontS,
                ),
              ),
            ],
          ),
        ),
        
        Text(
          time,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppSizes.fontXS,
          ),
        ),
      ],
    );
  }

  /// Load report data for dashboard
  void _loadReportData() async {
    final reportProvider = Provider.of<ReportProvider>(context, listen: false);
    await reportProvider.loadDashboardStatistics();
  }

  /// Handle navigation
  void _handleNavigation(String route) {
    setState(() {
      _currentRoute = route;
    });
    
    if (route != AppRoutes.dashboard) {
      Navigator.pushNamed(context, route).then((_) {
        setState(() {
          _currentRoute = AppRoutes.dashboard;
        });
      });
    }
  }

  /// Get current date string
  String _getCurrentDate() {
    final now = DateTime.now();
    return '${now.day}/${now.month}/${now.year}';
  }

  /// Get current time string
  String _getCurrentTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }
}
