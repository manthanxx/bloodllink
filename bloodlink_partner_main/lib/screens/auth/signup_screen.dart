import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

import '../../models/partner_model.dart';

class SignupScreen extends StatefulWidget {
  final PartnerRole role;
  const SignupScreen({super.key, required this.role});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  
  // Hospital specific
  final _hospitalNameController = TextEditingController();
  final _registrationIdController = TextEditingController();
  final _hospitalTypeController = TextEditingController();
  final _emergencyContactController = TextEditingController();

  bool _isLoading = false;

  void _handleSignup() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final authService = Provider.of<AuthService>(context, listen: false);

        final newPartner = PartnerModel(
          id: '', // Will be set by authService after user creation
          role: widget.role,
          fullName: _nameController.text,
          email: _emailController.text,
          phoneNumber: _phoneController.text,
          city: "Ahmedabad", 
          address: "", 
          hospitalInfo: widget.role == PartnerRole.hospitalPartner
            ? HospitalInfo(
                hospitalName: _hospitalNameController.text,
                registrationId: _registrationIdController.text,
                hospitalType: _hospitalTypeController.text,
                emergencyContact: _emergencyContactController.text,
              )
            : null,
          verificationStatus: VerificationStatus.pending,
          availabilityStatus: AvailabilityStatus.offline,
        );

        await authService.signUp(newPartner, _passwordController.text.trim());

        if (mounted) {
          context.push('/profile-completion');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Sign up failed: ${e.toString()}')),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.allL,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.role == PartnerRole.deliveryPartner ? 'Join the Fleet' : 'Partner Your Hospital',
                style: AppTextStyles.headline1,
              ),
              AppSpacing.heightXs,
              Text(
                widget.role == PartnerRole.deliveryPartner
                    ? 'Register to start delivering life-saving blood.'
                    : 'Register your hospital to manage blood requests.',
                style: AppTextStyles.bodyText2,
              ),
              AppSpacing.heightXl,
              AppTextField(
                label: widget.role == PartnerRole.deliveryPartner ? 'Full Name' : 'Admin Full Name',
                hint: 'John Doe',
                controller: _nameController,
                prefixIcon: Icons.person_outline,
                validator: (value) => value!.isEmpty ? 'Please enter name' : null,
              ),
              AppSpacing.heightM,
              if (widget.role == PartnerRole.hospitalPartner) ...[
                AppTextField(
                  label: 'Hospital Name',
                  hint: 'City General Hospital',
                  controller: _hospitalNameController,
                  prefixIcon: Icons.local_hospital_outlined,
                  validator: (value) => value!.isEmpty ? 'Please enter hospital name' : null,
                ),
                AppSpacing.heightM,
                AppTextField(
                  label: 'Registration ID',
                  hint: 'HOSP-123456',
                  controller: _registrationIdController,
                  prefixIcon: Icons.badge_outlined,
                  validator: (value) => value!.isEmpty ? 'Please enter registration ID' : null,
                ),
                AppSpacing.heightM,
                AppTextField(
                  label: 'Hospital Type',
                  hint: 'Public / Private / Charitable',
                  controller: _hospitalTypeController,
                  prefixIcon: Icons.category_outlined,
                  validator: (value) => value!.isEmpty ? 'Please enter hospital type' : null,
                ),
                AppSpacing.heightM,
              ],
              AppTextField(
                label: 'Email Address',
                hint: 'name@example.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_outlined,
                validator: (value) => value!.isEmpty ? 'Please enter email' : null,
              ),
              AppSpacing.heightM,
              AppTextField(
                label: 'Phone Number',
                hint: '+1 234 567 890',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_outlined,
                validator: (value) => value!.isEmpty ? 'Please enter phone number' : null,
              ),
              if (widget.role == PartnerRole.hospitalPartner) ...[
                AppSpacing.heightM,
                AppTextField(
                  label: 'Emergency Contact Number',
                  hint: '+1 234 567 911',
                  controller: _emergencyContactController,
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.emergency_outlined,
                  validator: (value) => value!.isEmpty ? 'Please enter emergency contact' : null,
                ),
              ],
              AppSpacing.heightM,
              AppTextField(
                label: 'Password',
                hint: 'Minimum 6 characters',
                controller: _passwordController,
                isPassword: true,
                prefixIcon: Icons.lock_outline,
                validator: (value) => value!.length < 6 ? 'Password too short' : null,
              ),
              AppSpacing.heightL,
              AppButton(
                text: 'SIGN UP',
                onPressed: _handleSignup,
                isLoading: _isLoading,
              ),
              AppSpacing.heightM,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Already have an account? "),
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Text(
                      'Login',
                      style: AppTextStyles.subtitle2.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
