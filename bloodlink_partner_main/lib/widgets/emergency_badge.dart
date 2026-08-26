import 'package:flutter/material.dart';
import 'package:bloodlink_partner_1/core/theme/app_colors.dart';
import 'package:bloodlink_partner_1/core/theme/app_spacing.dart';
import 'package:bloodlink_partner_1/core/theme/app_text_styles.dart';
import 'package:bloodlink_partner_1/core/theme/app_radius.dart';

class EmergencyBadge extends StatelessWidget {
  final String label;

  const EmergencyBadge({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxxs,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.s),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.flash_on,
            color: AppColors.primary,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
