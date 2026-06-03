import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_sizes.dart';

/// Dashboard card widget for displaying statistics
class DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color? backgroundColor;
  final VoidCallback? onTap;
  final bool isLoading;
  final String? subtitle;

  const DashboardCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    this.backgroundColor,
    this.onTap,
    this.isLoading = false,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppSizes.dashboardCardWidth,
        height: AppSizes.dashboardCardHeight,
        padding: const EdgeInsets.all(AppSizes.paddingM),
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: AppColors.borderLight,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon and title row
            Row(
              children: [
                // Icon container
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: AppSizes.iconL,
                  ),
                ),
                
                const Spacer(),
                
                // Optional menu button
                if (onTap != null)
                  Icon(
                    Icons.more_horiz,
                    color: AppColors.textSecondary,
                    size: AppSizes.iconM,
                  ),
              ],
            ),
            
            const Spacer(),
            
            // Value
            isLoading
                ? Container(
                    width: 80,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.borderLight,
                      borderRadius: BorderRadius.circular(AppSizes.radiusXS),
                    ),
                  )
                : Text(
                    value,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: AppSizes.fontXXL,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
            
            const SizedBox(height: AppSizes.paddingXS),
            
            // Title
            Text(
              title,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontS,
                fontWeight: FontWeight.w500,
              ),
            ),
            
            // Optional subtitle
            if (subtitle != null) ...[
              const SizedBox(height: AppSizes.paddingXS),
              Text(
                subtitle!,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppSizes.fontXS,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Small dashboard card variant
class SmallDashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color? backgroundColor;
  final VoidCallback? onTap;
  final bool isLoading;

  const SmallDashboardCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    this.backgroundColor,
    this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        height: 100,
        padding: const EdgeInsets.all(AppSizes.paddingM),
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
          border: Border.all(
            color: AppColors.borderLight,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: AppSizes.iconM,
              ),
            ),
            
            const SizedBox(width: AppSizes.paddingM),
            
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  isLoading
                      ? Container(
                          width: 60,
                          height: 16,
                          decoration: BoxDecoration(
                            color: AppColors.borderLight,
                            borderRadius: BorderRadius.circular(AppSizes.radiusXS),
                          ),
                        )
                      : Text(
                          value,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: AppSizes.fontXL,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                  
                  const SizedBox(height: AppSizes.paddingXS),
                  
                  Text(
                    title,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppSizes.fontXS,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dashboard card with trend indicator
class DashboardCardWithTrend extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;
  final double? trendValue;
  final bool isPositiveTrend;
  final String? trendLabel;
  final Color? backgroundColor;
  final VoidCallback? onTap;
  final bool isLoading;

  const DashboardCardWithTrend({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    this.trendValue,
    this.isPositiveTrend = true,
    this.trendLabel,
    this.backgroundColor,
    this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppSizes.dashboardCardWidth,
        height: AppSizes.dashboardCardHeight + 20,
        padding: const EdgeInsets.all(AppSizes.paddingM),
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: AppColors.borderLight,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon and trend row
            Row(
              children: [
                // Icon container
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: AppSizes.iconL,
                  ),
                ),
                
                const Spacer(),
                
                // Trend indicator
                if (trendValue != null)
                  _buildTrendIndicator(),
              ],
            ),
            
            const Spacer(),
            
            // Value
            isLoading
                ? Container(
                    width: 80,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.borderLight,
                      borderRadius: BorderRadius.circular(AppSizes.radiusXS),
                    ),
                  )
                : Text(
                    value,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: AppSizes.fontXXL,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
            
            const SizedBox(height: AppSizes.paddingXS),
            
            // Title
            Text(
              title,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppSizes.fontS,
                fontWeight: FontWeight.w500,
              ),
            ),
            
            // Trend label
            if (trendLabel != null) ...[
              const SizedBox(height: AppSizes.paddingXS),
              Text(
                trendLabel!,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppSizes.fontXS,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Build trend indicator
  Widget _buildTrendIndicator() {
    final trendColor = isPositiveTrend ? AppColors.success : AppColors.error;
    final trendIcon = isPositiveTrend ? Icons.trending_up : Icons.trending_down;
    
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingS,
        vertical: AppSizes.paddingXS,
      ),
      decoration: BoxDecoration(
        color: trendColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            trendIcon,
            color: trendColor,
            size: AppSizes.iconS,
          ),
          const SizedBox(width: AppSizes.paddingXS),
          Text(
            '${trendValue?.toStringAsFixed(1)}%',
            style: TextStyle(
              color: trendColor,
              fontSize: AppSizes.fontXS,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
