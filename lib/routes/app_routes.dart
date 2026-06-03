import 'package:flutter/material.dart';
import '../screens/login/login_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/students/students_screen.dart';
import '../screens/fees/fees_screen.dart';
import '../screens/payments/payments_screen.dart';
import '../screens/payment_verification/payment_verification_screen.dart';
import '../screens/receipts/receipt_history_screen.dart';
import '../screens/reports/reports_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/users/users_screen.dart';

/// Application route names
class AppRoutes {
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String students = '/students';
  static const String fees = '/fees';
  static const String payments = '/payments';
  static const String paymentVerification = '/payment_verification';
  static const String receiptHistory = '/receipt_history';
  static const String reports = '/reports';
  static const String settings = '/settings';
  static const String users = '/users';
}

/// Application route generator
class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
        
      case AppRoutes.dashboard:
        return MaterialPageRoute(
          builder: (_) => const DashboardScreen(),
          settings: settings,
        );
        
      case AppRoutes.students:
        return MaterialPageRoute(
          builder: (_) => const StudentsScreen(),
          settings: settings,
        );
        
      case AppRoutes.fees:
        return MaterialPageRoute(
          builder: (_) => const FeesScreen(),
          settings: settings,
        );
        
      case AppRoutes.payments:
        return MaterialPageRoute(
          builder: (_) => const PaymentsScreen(),
          settings: settings,
        );
        
      case AppRoutes.paymentVerification:
        return MaterialPageRoute(
          builder: (_) => const PaymentVerificationScreen(),
          settings: settings,
        );
        
      case AppRoutes.receiptHistory:
        return MaterialPageRoute(
          builder: (_) => const ReceiptHistoryScreen(),
          settings: settings,
        );
        
      case AppRoutes.reports:
        return MaterialPageRoute(
          builder: (_) => const ReportsScreen(),
          settings: settings,
        );
        
      case AppRoutes.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
          settings: settings,
        );
        
      case AppRoutes.users:
        return MaterialPageRoute(
          builder: (_) => const UsersScreen(),
          settings: settings,
        );
        
      default:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
    }
  }
}

/// Navigation helper class
class NavigationHelper {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Navigate to a specific route
  static Future<dynamic> navigateTo(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushNamed(routeName, arguments: arguments);
  }

  /// Navigate to a route and replace the current one
  static Future<dynamic> navigateAndReplace(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushReplacementNamed(routeName, arguments: arguments);
  }

  /// Navigate to a route and clear all previous routes
  static Future<dynamic> navigateAndClearAll(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushNamedAndRemoveUntil(
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  /// Go back to the previous screen
  static void goBack() {
    return navigatorKey.currentState!.pop();
  }

  /// Check if we can go back
  static bool canGoBack() {
    return navigatorKey.currentState!.canPop();
  }

  /// Get current route name
  static String? getCurrentRoute() {
    return navigatorKey.currentState?.toString();
  }
}
