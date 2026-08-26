import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../widgets/app_button.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image or Gradient could go here
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.backgroundDark,
                  AppColors.primary,
                ],
                stops: [0.6, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: AppSpacing.allL,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  const Icon(
                    Icons.directions_bike,
                    size: 64,
                    color: Colors.white,
                  ),
                  AppSpacing.heightM,
                  Text(
                    'Partner with Blood Link',
                    style: AppTextStyles.headline1.copyWith(
                      color: Colors.white,
                      fontSize: 32,
                      height: 1.1,
                    ),
                  ),
                  AppSpacing.heightS,
                  Text(
                    'Choose your partner type to continue.',
                    style: AppTextStyles.bodyText1.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  AppSpacing.heightL,
                  _PartnerTypeCard(
                    title: 'Delivery Partner',
                    subtitle: 'Deliver blood safely and quickly.',
                    icon: Icons.directions_bike,
                    onTap: () => context.push('/signup?role=delivery_partner'),
                  ),
                  AppSpacing.heightM,
                  _PartnerTypeCard(
                    title: 'Hospital Partner',
                    subtitle: 'Manage requests and coordinate blood.',
                    icon: Icons.local_hospital,
                    onTap: () => context.push('/signup?role=hospital_partner'),
                  ),
                  AppSpacing.heightL,
                  Center(
                    child: AppButton(
                      text: 'ALREADY A PARTNER? LOGIN',
                      type: AppButtonType.text,
                      onPressed: () => context.push('/login'),
                    ),
                  ),
                  AppSpacing.heightL,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PartnerTypeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _PartnerTypeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: AppSpacing.allM,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.s),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppColors.primary, size: 32),
            ),
            AppSpacing.widthM,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.subtitle1.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(color: Colors.white.withValues(alpha: 0.8)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }
}
