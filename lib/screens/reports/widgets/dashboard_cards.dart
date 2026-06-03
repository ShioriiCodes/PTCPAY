import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../providers/report_provider.dart';

/// Dashboard cards widget for reports screen
class DashboardCards extends StatelessWidget {
  final ReportProvider reportProvider;

  const DashboardCards({
    super.key,
    required this.reportProvider,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 5,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: AppSizes.paddingM,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          'Total Students',
          '${reportProvider.totalStudents}',
          Icons.people,
          AppColors.primary,
        ),
        _buildStatCard(
          'Paid Students',
          '${reportProvider.paidStudentsCount}',
          Icons.people,
          AppColors.success,
        ),
        _buildStatCard(
          'Unpaid Students',
          '${reportProvider.unpaidStudentsCount}',
          Icons.people_outline,
          AppColors.error,
        ),
        _buildStatCard(
          'Total Collection',
          reportProvider.formatCurrency(reportProvider.totalCollection),
          Icons.account_balance_wallet,
          AppColors.accent,
        ),
        _buildStatCard(
          'Today\'s Collection',
          reportProvider.formatCurrency(reportProvider.todayCollection),
          Icons.today,
          AppColors.info,
        ),
      ],
    );
  }

  /// Build individual stat card
  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: color,
                size: AppSizes.iconM,
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingXS,
                  vertical: AppSizes.paddingXS,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: Text(
                  _getPercentageText(title),
                  style: TextStyle(
                    color: color,
                    fontSize: AppSizes.fontXS,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: AppSizes.fontXL,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSizes.paddingXS),
          Text(
            title,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppSizes.fontS,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Get percentage text for cards
  String _getPercentageText(String title) {
    switch (title) {
      case 'Paid Students':
        return reportProvider.formatPercentage(reportProvider.paymentRate);
      case 'Unpaid Students':
        return reportProvider.formatPercentage(reportProvider.unpaidRate);
      default:
        return '';
    }
  }
}
