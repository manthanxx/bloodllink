import 'package:bloodlink/core/theme/app_colors.dart';
import 'package:bloodlink/core/theme/app_sizes.dart';
import 'package:bloodlink/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class SocialLoginButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final dynamic iconData;
  final Color iconColor;
  final bool isLoading;

  const SocialLoginButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.iconData = FontAwesomeIcons.google,
    this.iconColor = Colors.red,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusRound),
        ),
        side: BorderSide(color: AppColors.textSecondary.withValues(alpha: 0.2)),
        backgroundColor: AppColors.surface,
      ),
      child: isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FaIcon(iconData, color: iconColor, size: 20),
                const SizedBox(width: 12),
                Text(
                  text,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
    );
  }
}
