import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/database/database_helper.dart';
import 'routes/app_routes.dart';
import 'providers/auth_provider.dart';
import 'providers/student_provider.dart';
import 'providers/fee_provider.dart';
import 'providers/payment_provider.dart';
import 'providers/report_provider.dart';

/// Main entry point for PTCPAY application
void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set preferred orientations for desktop
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  
  // Initialize database
  await _initializeDatabase();
  
  runApp(const PTCPAYApp());
}

/// Initialize the database
Future<void> _initializeDatabase() async {
  try {
    final databaseHelper = DatabaseHelper();
    await databaseHelper.database;
    print('Database initialized successfully');
  } catch (e) {
    print('Database initialization failed: $e');
  }
}

/// Main application widget
class PTCPAYApp extends StatelessWidget {
  const PTCPAYApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => StudentProvider()),
        ChangeNotifierProvider(create: (_) => FeeProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => ReportProvider()),
      ],
      child: MaterialApp(
        title: 'PTCPAY - Parent Teacher Council Payment Management System',
        debugShowCheckedModeBanner: false,
        
        // Theme configuration
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        
        // Route configuration
        initialRoute: AppRoutes.login,
        onGenerateRoute: RouteGenerator.generateRoute,
        navigatorKey: NavigationHelper.navigatorKey,
        
        // Builder for additional configurations
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              // Ensure text scale factor is reasonable for desktop
              textScaleFactor: 1.0,
            ),
            child: child!,
          );
        },
        
        // Localization configuration (for future use)
        supportedLocales: const [
          Locale('en', 'US'), // English
        ],
        
        // App configuration
        shortcuts: {
          ...WidgetsApp.defaultShortcuts,
          // Add custom shortcuts if needed
        },
        
        actions: {
          ...WidgetsApp.defaultActions,
          // Add custom actions if needed
        },
      ),
    );
  }
}

/// Application state provider (for future use)
class AppState extends ChangeNotifier {
  bool _isInitialized = false;
  String _currentUser = '';
  bool _isLoggedIn = false;

  bool get isInitialized => _isInitialized;
  String get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  Future<void> initialize() async {
    // Initialize app state
    await Future.delayed(const Duration(seconds: 1));
    _isInitialized = true;
    notifyListeners();
  }

  void login(String username) {
    _currentUser = username;
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _currentUser = '';
    _isLoggedIn = false;
    notifyListeners();
  }
}
