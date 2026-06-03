import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_sizes.dart';
import '../core/constants/app_strings.dart';
import '../routes/app_routes.dart';
import '../providers/auth_provider.dart';

/// Custom sidebar widget for desktop navigation
class AppSidebar extends StatelessWidget {
  final String currentRoute;
  final Function(String) onNavigate;

  const AppSidebar({
    super.key,
    required this.currentRoute,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.sidebarWidth,
      decoration: BoxDecoration(
        color: AppColors.sidebarBackground,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 4,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // App header
          _buildHeader(),
          
          // Navigation items
          Expanded(
            child: _buildNavigationItems(),
          ),
          
          // Footer
          _buildFooter(),
        ],
      ),
    );
  }

  /// Build the app header section
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.border,
            width: AppSizes.dividerThickness,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo placeholder
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
            ),
            child: const Icon(
              Icons.school,
              color: AppColors.textOnPrimary,
              size: AppSizes.iconL,
            ),
          ),
          
          const SizedBox(height: AppSizes.paddingM),
          
          // App name
          Text(
            AppStrings.appName,
            style: TextStyle(
              color: AppColors.textOnPrimary,
              fontSize: AppSizes.fontXL,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: AppSizes.paddingXS),
          
          // App subtitle
          Text(
            AppStrings.appSubtitle,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppSizes.fontXS,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Build navigation items
  Widget _buildNavigationItems() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final menuItems = _getMenuItems(authProvider);

        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingM),
          itemCount: menuItems.length,
          separatorBuilder: (context, index) => const SizedBox(height: AppSizes.paddingXS),
          itemBuilder: (context, index) {
            final item = menuItems[index];
            final isSelected = currentRoute == item.route;
            
            return _buildNavigationItem(
              icon: item.icon,
              label: item.label,
              isSelected: isSelected,
              onTap: () => onNavigate(item.route),
            );
          },
        );
      },
    );
  }

  /// Get menu items based on user role
  List<MenuItem> _getMenuItems(AuthProvider authProvider) {
    final List<MenuItem> items = [];

    // Dashboard - available to all users
    items.add(MenuItem(
      route: AppRoutes.dashboard,
      icon: Icons.dashboard,
      label: AppStrings.dashboard,
    ));

    // Campus Administrator menu items
    if (authProvider.isCurrentUserAdministrator) {
      items.addAll([
        MenuItem(
          route: AppRoutes.students,
          icon: Icons.people,
          label: AppStrings.students,
        ),
        MenuItem(
          route: AppRoutes.fees,
          icon: Icons.account_balance_wallet,
          label: 'PTC Fees',
        ),
        MenuItem(
          route: AppRoutes.payments,
          icon: Icons.payment,
          label: AppStrings.payments,
        ),
        MenuItem(
          route: AppRoutes.paymentVerification,
          icon: Icons.verified_user,
          label: 'Payment Verification',
        ),
        MenuItem(
          route: AppRoutes.receiptHistory,
          icon: Icons.receipt_long,
          label: 'Receipt History',
        ),
        MenuItem(
          route: AppRoutes.reports,
          icon: Icons.assessment,
          label: AppStrings.reports,
        ),
        MenuItem(
          route: AppRoutes.users,
          icon: Icons.manage_accounts,
          label: 'Users',
        ),
        MenuItem(
          route: AppRoutes.settings,
          icon: Icons.settings,
          label: AppStrings.settings,
        ),
      ]);
    }
    // PTC Officer menu items
    else if (authProvider.isCurrentUserPtcOfficer) {
      items.addAll([
        MenuItem(
          route: AppRoutes.payments,
          icon: Icons.payment,
          label: AppStrings.payments,
        ),
        MenuItem(
          route: AppRoutes.paymentVerification,
          icon: Icons.verified_user,
          label: 'Payment Verification',
        ),
        MenuItem(
          route: AppRoutes.receiptHistory,
          icon: Icons.receipt_long,
          label: 'Receipt History',
        ),
      ]);
    }

    return items;
  }

  /// Build individual navigation item
  Widget _buildNavigationItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusS),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingM,
          vertical: AppSizes.paddingM,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.sidebarItemSelected : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radiusS),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.textOnPrimary : AppColors.textSecondary,
              size: AppSizes.iconM,
            ),
            const SizedBox(width: AppSizes.paddingM),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? AppColors.textOnPrimary : AppColors.textSecondary,
                  fontSize: AppSizes.fontM,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected)
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Build the footer section
  Widget _buildFooter() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Container(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: AppColors.border,
                width: AppSizes.dividerThickness,
              ),
            ),
          ),
          child: _buildNavigationItem(
            icon: Icons.logout,
            label: AppStrings.logout,
            isSelected: false,
            onTap: () async {
              // Handle logout
              await authProvider.logout();
              onNavigate(AppRoutes.login);
            },
          ),
        );
      },
    );
  }
}

/// Menu item model
class MenuItem {
  final String route;
  final IconData icon;
  final String label;

  MenuItem({
    required this.route,
    required this.icon,
    required this.label,
  });
}
