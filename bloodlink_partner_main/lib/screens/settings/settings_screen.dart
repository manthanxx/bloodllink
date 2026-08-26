import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/app_button.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.m),
        children: [
          _buildSettingsGroup('Preferences', [
            _buildSettingsItem(
              icon: Icons.person_outline,
              title: 'Account',
              onTap: () {},
            ),
            _buildSettingsItem(
              icon: Icons.notifications_none,
              title: 'Notifications',
              onTap: () {},
            ),
            _buildSettingsItem(
              icon: Icons.palette_outlined,
              title: 'Appearance',
              onTap: () {},
            ),
            _buildSettingsItem(
              icon: Icons.language,
              title: 'Language',
              onTap: () {},
            ),
          ]),
          const SizedBox(height: AppSpacing.l),
          _buildSettingsGroup('Support', [
            _buildSettingsItem(
              icon: Icons.help_outline,
              title: 'Help & Support',
              onTap: () => context.push('/support'),
            ),
            _buildSettingsItem(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              onTap: () {},
            ),
            _buildSettingsItem(
              icon: Icons.description_outlined,
              title: 'Terms & Conditions',
              onTap: () {},
            ),
          ]),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            text: 'Logout',
            type: AppButtonType.outlined,
            onPressed: () => _showLogoutDialog(context),
          ),
          const SizedBox(height: AppSpacing.m),
          const Center(
            child: Text(
              'Version 1.0.0 (1)',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsGroup(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.s, bottom: AppSpacing.s),
          child: Text(
            title,
            style: AppTextStyles.headline3.copyWith(color: AppColors.textSecondary),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: items,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: AppTextStyles.bodyText1),
      trailing: const Icon(Icons.chevron_right, color: AppColors.iconColor),
      onTap: onTap,
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => ConfirmationDialog(
        title: 'Logout',
        content: 'Are you sure you want to logout from Blood Link Partner?',
        confirmText: 'Logout',
        confirmColor: AppColors.error,
        onConfirm: () {
          // Clear local state if necessary
          context.go('/login');
        },
      ),
    );
  }
}
