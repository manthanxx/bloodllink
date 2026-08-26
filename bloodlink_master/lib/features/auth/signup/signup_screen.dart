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

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authRepo = context.read<AuthRepository>();

      await authRepo.register(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        _nameController.text.trim(),
      );

      if (!mounted) return;
      // After signup, always go to complete profile
      Navigator.pushReplacementNamed(context, AppRouter.completeProfile);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleGoogleSignup() async {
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
      appBar: AppBar(
        title: const Text('Create Account'),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.l),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Join Blood Link',
                style: AppTextStyles.displayMedium.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: AppSizes.s),
              const Text('Start your journey as a life saver today.'),
              const SizedBox(height: AppSizes.xl),
              AppTextField(
                controller: _nameController,
                label: 'Full Name',
                hintText: 'Enter your name',
                prefixIcon: const Icon(Icons.person_outline),
                validator: Validators.validateName,
              ),
              const SizedBox(height: AppSizes.m),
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
                hintText: 'Minimum 6 characters',
                obscureText: _obscurePassword,
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
                validator: Validators.validatePassword,
              ),
              const SizedBox(height: AppSizes.m),
              AppTextField(
                controller: _confirmPasswordController,
                label: 'Confirm Password',
                hintText: 'Re-enter password',
                obscureText: _obscurePassword,
                prefixIcon: const Icon(Icons.lock_outline),
                validator: (val) => Validators.validateConfirmPassword(val, _passwordController.text),
              ),
              const SizedBox(height: AppSizes.xl),
              AppButton(
                text: 'Sign Up',
                isLoading: _isLoading,
                onPressed: _handleSignup,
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
                text: 'Sign up with Google',
                isLoading: _isGoogleLoading,
                onPressed: _handleGoogleSignup,
              ),
              const SizedBox(height: AppSizes.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Already have an account?"),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Login',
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
    );
  }
}
