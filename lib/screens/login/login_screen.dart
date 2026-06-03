import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../routes/app_routes.dart';
import '../../providers/auth_provider.dart';

/// Login screen for PTCPAY application
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _rememberMe = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Card(
            elevation: AppSizes.cardElevation * 2,
            shadowColor: AppColors.shadow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusL),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.paddingXL),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo and app information
                    _buildAppHeader(),
                    
                    const SizedBox(height: AppSizes.paddingXL),
                    
                    // Welcome message
                    _buildWelcomeMessage(),
                    
                    const SizedBox(height: AppSizes.paddingXL),
                    
                    // Username field
                    _buildUsernameField(),
                    
                    const SizedBox(height: AppSizes.paddingM),
                    
                    // Password field
                    _buildPasswordField(),
                    
                    const SizedBox(height: AppSizes.paddingM),
                    
                    // Remember me checkbox
                    _buildRememberMeCheckbox(),
                    
                    const SizedBox(height: AppSizes.paddingL),
                    
                    // Login button
                    _buildLoginButton(),
                    
                    const SizedBox(height: AppSizes.paddingM),
                    
                    // Forgot password link
                    _buildForgotPasswordLink(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build the app header section
  Widget _buildAppHeader() {
    return Column(
      children: [
        // Logo placeholder
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppSizes.radiusL),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.school,
            color: AppColors.textOnPrimary,
            size: AppSizes.iconXL,
          ),
        ),
        
        const SizedBox(height: AppSizes.paddingL),
        
        // App name
        Text(
          AppStrings.appName,
          style: TextStyle(
            color: AppColors.primary,
            fontSize: AppSizes.fontXXL,
            fontWeight: FontWeight.bold,
          ),
        ),
        
        const SizedBox(height: AppSizes.paddingS),
        
        // App subtitle
        Text(
          AppStrings.appFullName,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppSizes.fontS,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  /// Build welcome message
  Widget _buildWelcomeMessage() {
    return Column(
      children: [
        Text(
          AppStrings.welcomeBack,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppSizes.fontXL,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSizes.paddingXS),
        Text(
          'Sign in to your account',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppSizes.fontM,
          ),
        ),
      ],
    );
  }

  /// Build username field
  Widget _buildUsernameField() {
    return TextFormField(
      controller: _usernameController,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: AppStrings.username,
        hintText: 'Enter your username',
        prefixIcon: Icon(
          Icons.person_outline,
          color: AppColors.textSecondary,
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your username';
        }
        return null;
      },
      onFieldSubmitted: (_) {
        FocusScope.of(context).requestFocus(FocusNode());
      },
    );
  }

  /// Build password field
  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        labelText: AppStrings.password,
        hintText: 'Enter your password',
        prefixIcon: Icon(
          Icons.lock_outline,
          color: AppColors.textSecondary,
        ),
        suffixIcon: IconButton(
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
          icon: Icon(
            _obscurePassword ? Icons.visibility_off : Icons.visibility,
            color: AppColors.textSecondary,
          ),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your password';
        }
        if (value.length < 6) {
          return 'Password must be at least 6 characters';
        }
        return null;
      },
      onFieldSubmitted: (_) => _handleLogin(),
    );
  }

  /// Build remember me checkbox
  Widget _buildRememberMeCheckbox() {
    return Row(
      children: [
        Checkbox(
          value: _rememberMe,
          onChanged: (value) {
            setState(() {
              _rememberMe = value ?? false;
            });
          },
          activeColor: AppColors.primary,
        ),
        Text(
          AppStrings.rememberMe,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppSizes.fontM,
          ),
        ),
      ],
    );
  }

  /// Build login button
  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeightM,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusS),
          ),
        ),
        child: _isLoading
            ? SizedBox(
                height: AppSizes.iconM,
                width: AppSizes.iconM,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.textOnPrimary),
                ),
              )
            : Text(
                AppStrings.loginButton,
                style: TextStyle(
                  fontSize: AppSizes.fontM,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  /// Build forgot password link
  Widget _buildForgotPasswordLink() {
    return TextButton(
      onPressed: () {
        // Handle forgot password
        _showForgotPasswordDialog();
      },
      child: Text(
        AppStrings.forgotPassword,
        style: TextStyle(
          color: AppColors.primary,
          fontSize: AppSizes.fontS,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  /// Handle login process
  void _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.login(
        _usernameController.text.trim(),
        _passwordController.text,
      );

      if (success) {
        // Navigate to dashboard
        if (mounted) {
          Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
        }
      } else {
        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(authProvider.errorMessage ?? AppStrings.invalidCredentials),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
              ),
            ),
          );
        }
      }
    } catch (e) {
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login failed: ${e.toString()}'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusS),
            ),
          ),
        );
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  /// Show forgot password dialog
  void _showForgotPasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppStrings.forgotPassword,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppSizes.fontL,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Please contact the system administrator to reset your password.\n\nDefault credentials:\nUsername: admin\nPassword: admin123',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppSizes.fontM,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              AppStrings.ok,
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
        ),
      ),
    );
  }
}
