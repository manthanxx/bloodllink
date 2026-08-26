import 'package:bloodlink/core/theme/app_colors.dart';
import 'package:bloodlink/core/theme/app_sizes.dart';
import 'package:bloodlink/core/theme/app_text_styles.dart';
import 'package:bloodlink/repositories/auth_repository.dart';
import 'package:bloodlink/repositories/user_repository.dart';
import 'package:bloodlink/routes/app_router.dart';
import 'package:bloodlink/widgets/buttons/app_button.dart';
import 'package:bloodlink/widgets/common/blood_group_selector.dart';
import 'package:bloodlink/widgets/inputs/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _addressController = TextEditingController();
  
  String? _selectedBloodGroup;
  String? _selectedGender;
  DateTime? _selectedDob;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedBloodGroup == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your blood group')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authRepo = context.read<AuthRepository>();
      final userRepo = context.read<UserRepository>();
      
      final currentUser = await userRepo.getUser(authRepo.currentUser!.uid);
      if (currentUser != null) {
        final updatedUser = currentUser.copyWith(
          phone: _phoneController.text.trim(),
          city: _cityController.text.trim(),
          state: _stateController.text.trim(),
          pincode: _pincodeController.text.trim(),
          address: _addressController.text.trim(),
          bloodGroup: _selectedBloodGroup,
          gender: _selectedGender,
          dateOfBirth: _selectedDob,
          isProfileComplete: true,
        );
        await userRepo.updateUser(updatedUser);
      }

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRouter.home);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDob) {
      setState(() => _selectedDob = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Complete Profile'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.l),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Almost There!',
                style: AppTextStyles.headlineLarge.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: AppSizes.s),
              const Text('Please provide a few more details to help us connect you.'),
              const SizedBox(height: AppSizes.xl),
              
              AppTextField(
                controller: _phoneController,
                label: 'Phone Number',
                hintText: 'Enter 10-digit mobile number',
                keyboardType: TextInputType.phone,
                prefixIcon: const Icon(Icons.phone),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Phone is required';
                  if (val.length != 10) return 'Enter a valid 10-digit number';
                  return null;
                },
              ),
              const SizedBox(height: AppSizes.m),
              
              const Text('Blood Group', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSizes.s),
              BloodGroupSelector(
                selectedGroup: _selectedBloodGroup,
                onSelected: (g) => setState(() => _selectedBloodGroup = g),
              ),
              const SizedBox(height: AppSizes.m),

              const Text('Gender', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSizes.s),
              Row(
                children: ['Male', 'Female', 'Other'].map((gender) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: ChoiceChip(
                      label: Text(gender),
                      selected: _selectedGender == gender,
                      onSelected: (sel) => setState(() => _selectedGender = sel ? gender : null),
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(color: _selectedGender == gender ? Colors.white : Colors.black),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSizes.m),

              const Text('Date of Birth', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSizes.s),
              InkWell(
                onTap: () => _selectDate(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedDob == null 
                            ? 'Select your birthday' 
                            : DateFormat('dd MMM yyyy').format(_selectedDob!),
                        style: TextStyle(color: _selectedDob == null ? Colors.grey : Colors.black),
                      ),
                      const Icon(Icons.calendar_today, size: 20, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.m),

              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _cityController,
                      label: 'City',
                      hintText: 'e.g., Delhi',
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AppTextField(
                      controller: _pincodeController,
                      label: 'Pincode',
                      hintText: '6-digits',
                      keyboardType: TextInputType.number,
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.m),

              AppTextField(
                controller: _stateController,
                label: 'State',
                hintText: 'e.g., Maharashtra',
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: AppSizes.m),

              AppTextField(
                controller: _addressController,
                label: 'Full Address',
                hintText: 'House No, Street, Area',
                validator: (val) => val == null || val.isEmpty ? 'Address is required' : null,
              ),
              const SizedBox(height: AppSizes.xl),
              
              AppButton(
                text: 'Finish Setup',
                isLoading: _isLoading,
                onPressed: _submit,
              ),
              const SizedBox(height: AppSizes.xxl),
            ],
          ),
        ),
      ),
    );
  }
}
