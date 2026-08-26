import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../services/partner_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../widgets/stat_card.dart';
import '../../models/partner_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final service = context.read<PartnerService>();
      if (service.currentPartner == null) {
        service.loadProfile('P-001'); // Fallback for mock
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Consumer<PartnerService>(
        builder: (context, service, child) {
          final partner = service.currentPartner;
          
          if (service.isLoading || partner == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildProfileHeader(partner),
                const SizedBox(height: AppSpacing.l),
                _buildStatsSection(partner),
                const SizedBox(height: AppSpacing.l),
                _buildMenuSection(context),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(PartnerModel partner) {
    return Column(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              backgroundImage: partner.profilePhotoUrl != null
                  ? NetworkImage(partner.profilePhotoUrl!)
                  : null,
              child: partner.profilePhotoUrl == null
                  ? const Icon(Icons.person, size: 50, color: AppColors.primary)
                  : null,
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.cardBackground,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.m),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(partner.fullName, style: AppTextStyles.headline2),
            if (partner.verificationStatus == VerificationStatus.verified) ...[
              const SizedBox(width: 8),
              const Icon(Icons.verified, color: Colors.blue, size: 20),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Text(
          partner.role == PartnerRole.hospitalPartner
              ? (partner.hospitalInfo?.hospitalName ?? 'Hospital Partner')
              : '${partner.vehicleType.name.toUpperCase()} • ${partner.vehicleNumber}',
          style: AppTextStyles.bodyText2.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildStatsSection(PartnerModel partner) {
    if (partner.role == PartnerRole.hospitalPartner) {
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.s,
        mainAxisSpacing: AppSpacing.s,
        childAspectRatio: 1.5,
        children: const [
          StatCard(
            title: 'Active Requests',
            value: '07',
            icon: Icons.assignment,
            iconColor: Colors.blue,
          ),
          StatCard(
            title: 'Completed',
            value: '45',
            icon: Icons.check_circle,
            iconColor: AppColors.success,
          ),
        ],
      );
    }
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: AppSpacing.s,
      mainAxisSpacing: AppSpacing.s,
      childAspectRatio: 0.9,
      children: [
        StatCard(
          title: 'Total',
          value: partner.totalDeliveries.toString(),
          icon: Icons.assignment,
          iconColor: Colors.blue,
        ),
        StatCard(
          title: 'Completed',
          value: partner.completedDeliveries.toString(),
          icon: Icons.check_circle,
          iconColor: AppColors.success,
        ),
        StatCard(
          title: 'Cancelled',
          value: partner.cancelledDeliveries.toString(),
          icon: Icons.cancel,
          iconColor: AppColors.error,
        ),
      ],
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    final partner = context.read<PartnerService>().currentPartner;
    final isHospital = partner?.role == PartnerRole.hospitalPartner;

    return Column(
      children: [
        _buildMenuItem(
          icon: Icons.person_outline,
          title: 'Edit Profile',
          onTap: () {},
        ),
        if (!isHospital)
          _buildMenuItem(
            icon: Icons.directions_car_outlined,
            title: 'Vehicle Details',
            onTap: () {},
          )
        else
          _buildMenuItem(
            icon: Icons.local_hospital_outlined,
            title: 'Hospital Information',
            onTap: () {},
          ),
        _buildMenuItem(
          icon: Icons.description_outlined,
          title: 'Documents',
          onTap: () {},
        ),
        _buildMenuItem(
          icon: Icons.help_outline,
          title: 'Help & Support',
          onTap: () => context.push('/support'),
        ),
        const SizedBox(height: AppSpacing.m),
        _buildMenuItem(
          icon: Icons.logout,
          title: 'Logout',
          titleColor: AppColors.error,
          onTap: () => _handleLogout(context),
        ),
      ],
    );
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              // In real app, call auth service logout
              context.go('/welcome');
            },
            child: const Text('Logout', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? titleColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: titleColor ?? AppColors.primary),
        title: Text(title, style: AppTextStyles.bodyText1.copyWith(color: titleColor)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.iconColor),
        onTap: onTap,
      ),
    );
  }
}
