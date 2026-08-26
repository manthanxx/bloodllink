import 'package:bloodlink/core/theme/app_colors.dart';
import 'package:bloodlink/core/theme/app_sizes.dart';
import 'package:bloodlink/core/theme/app_text_styles.dart';
import 'package:bloodlink/core/utils/validators.dart';
import 'package:bloodlink/repositories/auth_repository.dart';
import 'package:bloodlink/repositories/user_repository.dart';
import 'package:bloodlink/routes/app_router.dart';
import 'package:bloodlink/widgets/buttons/app_button.dart';
import 'package:bloodlink/widgets/buttons/social_login_button.dart';
import 'package:bloodlink/widgets/inputs/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authRepo = context.read<AuthRepository>();
      final userRepo = context.read<UserRepository>();
      
      await authRepo.login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
      
      final user = authRepo.currentUser;
      if (user != null) {
        final userDoc = await userRepo.getUser(user.uid);
        if (!mounted) return;
        
        if (userDoc == null || !userDoc.isProfileComplete) {
          Navigator.pushReplacementNamed(context, AppRouter.completeProfile);
        } else {
          Navigator.pushReplacementNamed(context, AppRouter.home);
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loginWithGoogle() async {
    setState(() => _isGoogleLoading = true);
    try {
      final authRepo = context.read<AuthRepository>();
      final userRepo = context.read<UserRepository>();
      
      await authRepo.signInWithGoogle();
      final user = authRepo.currentUser;
      
      if (user != null) {
        final userDoc = await userRepo.getUser(user.uid);
        if (!mounted) return;
        
        if (userDoc == null || !userDoc.isProfileComplete) {
          Navigator.pushReplacementNamed(context, AppRouter.completeProfile);
        } else {
          Navigator.pushReplacementNamed(context, AppRouter.home);
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with Branding
            Container(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * 0.35,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(AppSizes.radiusRound),
                  bottomRight: Radius.circular(AppSizes.radiusRound),
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -50,
                    right: -50,
                    child: Icon(Icons.favorite, color: Colors.white.withValues(alpha: 0.1), size: 200),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.l),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSizes.s),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppSizes.radiusM),
                          ),
                          child: const Icon(Icons.favorite, color: AppColors.primary, size: 32),
                        ),
                        const SizedBox(height: AppSizes.m),
                        Text(
                          'Welcome Back',
                          style: AppTextStyles.displayMedium.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Text(
                          'Sign in to continue saving lives.',
                          style: AppTextStyles.bodyMedium.copyWith(color: Colors.white.withValues(alpha: 0.8)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Form Content
            Padding(
              padding: const EdgeInsets.all(AppSizes.l),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    AppTextField(
                      controller: _emailController,
                      label: 'Email',
                      hintText: 'Enter your email',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(Icons.email_outlined),
                      validator: Validators.validateEmail,
                    ),
                    const SizedBox(height: AppSizes.m),
                    AppTextField(
                      controller: _passwordController,
                      label: 'Password',
                      hintText: 'Enter your password',
                      obscureText: _obscurePassword,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                      validator: Validators.validatePassword,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.pushNamed(context, AppRouter.forgotPassword),
                        child: Text(
                          'Forgot Password?',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.m),
                    AppButton(
                      text: 'Log In',
                      isLoading: _isLoading,
                      onPressed: _login,
                    ),
                    const SizedBox(height: AppSizes.l),
                    Row(
                      children: [
                        Expanded(child: Divider(color: AppColors.textSecondary.withValues(alpha: 0.2))),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSizes.m),
                          child: Text('OR', style: AppTextStyles.labelSmall),
                        ),
                        Expanded(child: Divider(color: AppColors.textSecondary.withValues(alpha: 0.2))),
                      ],
                    ),
                    const SizedBox(height: AppSizes.l),
                    SocialLoginButton(
                      text: 'Continue with Google',
                      isLoading: _isGoogleLoading,
                      onPressed: _loginWithGoogle,
                    ),
                    const SizedBox(height: AppSizes.xl),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don't have an account?"),
                        TextButton(
                          onPressed: () => Navigator.pushNamed(context, AppRouter.signup),
                          child: Text(
                            'Sign Up',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.xxl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
