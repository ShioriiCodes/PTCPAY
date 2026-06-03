import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_sizes.dart';
import '../core/constants/app_strings.dart';

/// Custom app bar widget for desktop layout
class CustomAppBar extends StatelessWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final VoidCallback? onMenuPressed;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.onMenuPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.appBarHeight,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(
            color: AppColors.border,
            width: AppSizes.dividerThickness,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingL),
        child: Row(
          children: [
            // Leading widget or menu button
            if (leading != null)
              leading!
            else if (automaticallyImplyLeading && onMenuPressed != null)
              IconButton(
                onPressed: onMenuPressed,
                icon: Icon(
                  Icons.menu,
                  color: AppColors.textPrimary,
                  size: AppSizes.iconL,
                ),
                tooltip: 'Menu',
              ),
            
            // Title
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppSizes.fontXL,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            
            // Actions
            if (actions != null) ...actions! else ..._buildDefaultActions(),
          ],
        ),
      ),
    );
  }

  /// Build default actions for the app bar
  List<Widget> _buildDefaultActions() {
    return [
      // Search button
      IconButton(
        onPressed: () {
          // Handle search
        },
        icon: Icon(
          Icons.search,
          color: AppColors.textSecondary,
          size: AppSizes.iconM,
        ),
        tooltip: 'Search',
      ),
      
      const SizedBox(width: AppSizes.paddingS),
      
      // Notifications button
      Stack(
        children: [
          IconButton(
            onPressed: () {
              // Handle notifications
            },
            icon: Icon(
              Icons.notifications_outlined,
              color: AppColors.textSecondary,
              size: AppSizes.iconM,
            ),
            tooltip: 'Notifications',
          ),
          // Notification badge (placeholder)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
      
      const SizedBox(width: AppSizes.paddingS),
      
      // User profile button
      PopupMenuButton<String>(
        icon: CircleAvatar(
          radius: AppSizes.iconS,
          backgroundColor: AppColors.primary,
          child: Icon(
            Icons.person,
            color: AppColors.textOnPrimary,
            size: AppSizes.iconS,
          ),
        ),
        tooltip: 'User Profile',
        onSelected: (value) {
          // Handle menu selection
        },
        itemBuilder: (context) => [
          PopupMenuItem<String>(
            value: 'profile',
            child: Row(
              children: [
                Icon(
                  Icons.person,
                  color: AppColors.textSecondary,
                  size: AppSizes.iconM,
                ),
                const SizedBox(width: AppSizes.paddingM),
                Text(
                  'Profile',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppSizes.fontM,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: 'settings',
            child: Row(
              children: [
                Icon(
                  Icons.settings,
                  color: AppColors.textSecondary,
                  size: AppSizes.iconM,
                ),
                const SizedBox(width: AppSizes.paddingM),
                Text(
                  'Settings',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppSizes.fontM,
                  ),
                ),
              ],
            ),
          ),
          const PopupMenuDivider(),
          PopupMenuItem<String>(
            value: 'logout',
            child: Row(
              children: [
                Icon(
                  Icons.logout,
                  color: AppColors.error,
                  size: AppSizes.iconM,
                ),
                const SizedBox(width: AppSizes.paddingM),
                Text(
                  AppStrings.logout,
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: AppSizes.fontM,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ];
  }
}

/// App bar with breadcrumb navigation
class AppBarWithBreadcrumb extends StatelessWidget {
  final String title;
  final List<BreadcrumbItem> breadcrumbs;
  final List<Widget>? actions;

  const AppBarWithBreadcrumb({
    super.key,
    required this.title,
    required this.breadcrumbs,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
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
          // Breadcrumb navigation
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingL),
            child: Row(
              children: [
                Icon(
                  Icons.home,
                  color: AppColors.textSecondary,
                  size: AppSizes.iconS,
                ),
                const SizedBox(width: AppSizes.paddingXS),
                ..._buildBreadcrumbItems(),
              ],
            ),
          ),
          
          // Main app bar
          CustomAppBar(
            title: title,
            actions: actions,
            automaticallyImplyLeading: false,
          ),
        ],
      ),
    );
  }

  /// Build breadcrumb items
  List<Widget> _buildBreadcrumbItems() {
    final List<Widget> items = [];
    
    for (int i = 0; i < breadcrumbs.length; i++) {
      final item = breadcrumbs[i];
      
      if (i > 0) {
        items.add(
          Icon(
            Icons.chevron_right,
            color: AppColors.textSecondary,
            size: AppSizes.iconS,
          ),
        );
        items.add(const SizedBox(width: AppSizes.paddingXS));
      }
      
      items.add(
        GestureDetector(
          onTap: item.onTap,
          child: Text(
            item.label,
            style: TextStyle(
              color: item.isActive ? AppColors.primary : AppColors.textSecondary,
              fontSize: AppSizes.fontS,
              fontWeight: item.isActive ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      );
    }
    
    return items;
  }
}

/// Breadcrumb item model
class BreadcrumbItem {
  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  BreadcrumbItem({
    required this.label,
    this.isActive = false,
    this.onTap,
  });
}
