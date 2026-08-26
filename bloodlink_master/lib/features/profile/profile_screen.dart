import 'package:bloodlink/core/theme/app_colors.dart';
import 'package:bloodlink/core/theme/app_sizes.dart';
import 'package:bloodlink/core/theme/app_text_styles.dart';
import 'package:bloodlink/models/user_model.dart';
import 'package:bloodlink/repositories/auth_repository.dart';
import 'package:bloodlink/repositories/user_repository.dart';
import 'package:bloodlink/routes/app_router.dart';
import 'package:bloodlink/widgets/buttons/app_button.dart';
import 'package:bloodlink/widgets/common/blood_group_selector.dart';
import 'package:bloodlink/widgets/inputs/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();
  
  String? _selectedBloodGroup;
  bool _isSaving = false;
  bool _isInitialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _initializeControllers(UserModel user) {
    if (!_isInitialized) {
      _nameController.text = user.name;
      _phoneController.text = user.phone;
      _cityController.text = user.city ?? '';
      _addressController.text = user.address ?? '';
      _selectedBloodGroup = user.bloodGroup;
      _isInitialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authRepo = context.read<AuthRepository>();
    final userRepo = context.watch<UserRepository>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: StreamBuilder<UserModel?>(
        stream: userRepo.watchUser(authRepo.currentUser!.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !_isInitialized) {
            return const Center(child: CircularProgressIndicator());
          }
          final user = snapshot.data;
          if (user == null) {
            return const Center(child: Text('User not found'));
          }

          _initializeControllers(user);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.l),
            child: Column(
              children: [
                // Profile Header
                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary, width: 3),
                          image: user.profileImage != null && user.profileImage!.isNotEmpty
                              ? DecorationImage(image: NetworkImage(user.profileImage!), fit: BoxFit.cover)
                              : null,
                        ),
                        child: user.profileImage == null || user.profileImage!.isEmpty
                            ? const Icon(Icons.person, size: 80, color: AppColors.primary)
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.m),
                Text(user.name, style: AppTextStyles.headlineLarge),
                Text(user.email, style: AppTextStyles.bodyMedium),
                
                const SizedBox(height: AppSizes.xl),
                
                // Form Fields
                AppTextField(
                  controller: _nameController,
                  label: 'Full Name',
                ),
                const SizedBox(height: AppSizes.m),
                AppTextField(
                  controller: _phoneController,
                  label: 'Phone Number',
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: AppSizes.m),
                
                // Info Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusL),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Medical Information', style: AppTextStyles.titleLarge),
                      const Divider(height: 32),
                      Text('Blood Group', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 16),
                      BloodGroupSelector(
                        selectedGroup: _selectedBloodGroup,
                        onSelected: (g) => setState(() => _selectedBloodGroup = g),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: AppSizes.m),
                AppTextField(
                  controller: _cityController,
                  label: 'City',
                ),
                const SizedBox(height: AppSizes.m),
                AppTextField(
                  controller: _addressController,
                  label: 'Full Address',
                ),
                
                const SizedBox(height: AppSizes.xl),
                
                AppButton(
                  text: 'Save Changes',
                  isLoading: _isSaving,
                  onPressed: () => _saveProfile(userRepo, user),
                ),
                
                const SizedBox(height: AppSizes.l),
                
                _buildOptionTile(
                  icon: Icons.history_rounded,
                  title: 'My Requests',
                  onTap: () => Navigator.pushNamed(context, AppRouter.myRequests),
                ),
                _buildOptionTile(
                  icon: Icons.settings_outlined,
                  title: 'Settings',
                  onTap: () {},
                ),
                const SizedBox(height: AppSizes.xxl),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOptionTile({required IconData icon, required String title, required VoidCallback onTap}) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(title, style: AppTextStyles.bodyLarge),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }

  Future<void> _saveProfile(UserRepository userRepo, UserModel user) async {
    setState(() => _isSaving = true);
    try {
      await userRepo.updateUser(user.copyWith(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        city: _cityController.text.trim(),
        address: _addressController.text.trim(),
        bloodGroup: _selectedBloodGroup,
      ));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile Updated!'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _logout(BuildContext context) async {
    final authRepo = context.read<AuthRepository>();
    await authRepo.logout();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRouter.login, (route) => false);
  }
}
