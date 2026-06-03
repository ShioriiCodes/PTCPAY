import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/custom_appbar.dart';
import '../../routes/app_routes.dart';
import '../../providers/report_provider.dart';
import '../../providers/fee_provider.dart';
import 'widgets/dashboard_cards.dart';
import 'widgets/paid_students_tab.dart';
import 'widgets/unpaid_students_tab.dart';
import 'widgets/daily_collection_tab.dart';
import 'widgets/monthly_collection_tab.dart';
import 'widgets/academic_year_tab.dart';

/// Reports screen for PTCPAY application
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with TickerProviderStateMixin {
  String _currentRoute = AppRoutes.reports;
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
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
            child: Column(
              children: [
                // App bar
                CustomAppBar(
                  title: 'Reports & Analytics',
                  actions: [
                    IconButton(
                      onPressed: _refreshData,
                      icon: const Icon(Icons.refresh),
                      tooltip: 'Refresh Data',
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
        ],
      ),
    );
  }

  /// Build the content area
  Widget _buildContent() {
    return Consumer<ReportProvider>(
      builder: (context, reportProvider, child) {
        return Container(
          margin: EdgeInsets.zero,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            children: [
              // Dashboard overview cards
              _buildDashboardSection(reportProvider),

              // Tabs
              _buildTabSection(),

              // Tab content
              Expanded(
                child: _buildTabContent(reportProvider),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build dashboard section
  Widget _buildDashboardSection(ReportProvider reportProvider) {
    if (reportProvider.isLoading) {
      return Container(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        alignment: Alignment.center,
        child: const CircularProgressIndicator(),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Column(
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
          const SizedBox(height: AppSizes.paddingL),
          DashboardCards(reportProvider: reportProvider),
        ],
      ),
    );
  }

  /// Build tab bar
  Widget _buildTabSection() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.border),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primary,
        tabs: const [
          Tab(
            icon: Icon(Icons.people),
            text: 'Paid Students',
          ),
          Tab(
            icon: Icon(Icons.people_outline),
            text: 'Unpaid Students',
          ),
          Tab(
            icon: Icon(Icons.today),
            text: 'Daily Collection',
          ),
          Tab(
            icon: Icon(Icons.calendar_month),
            text: 'Monthly Collection',
          ),
          Tab(
            icon: Icon(Icons.summarize),
            text: 'Academic Year',
          ),
        ],
      ),
    );
  }

  /// Build tab views
  Widget _buildTabContent(ReportProvider reportProvider) {
    return TabBarView(
      controller: _tabController,
      children: [
        PaidStudentsTab(reportProvider: reportProvider),
        UnpaidStudentsTab(reportProvider: reportProvider),
        DailyCollectionTab(reportProvider: reportProvider),
        MonthlyCollectionTab(reportProvider: reportProvider),
        AcademicYearTab(reportProvider: reportProvider),
      ],
    );
  }

  /// Load initial data for reports
  Future<void> _loadData() async {
    final reportProvider = Provider.of<ReportProvider>(context, listen: false);
    final feeProvider = Provider.of<FeeProvider>(context, listen: false);

    await Future.wait([
      reportProvider.loadDashboardStatistics(),
      reportProvider.loadAvailableAcademicYears(),
      reportProvider.loadPaidStudentsReport(),
      reportProvider.loadUnpaidStudentsReport(),
      feeProvider.loadFees(),
    ]);
  }

  /// Refresh all report data
  Future<void> _refreshData() async {
    await _loadData();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Reports data refreshed'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  /// Handle navigation
  void _handleNavigation(String route) {
    if (route != AppRoutes.reports) {
      Navigator.pushReplacementNamed(context, route);
    }
  }
}
