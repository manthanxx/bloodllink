import 'package:bloodlink/core/theme/app_colors.dart';
import 'package:bloodlink/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class BloodLinkLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final Color? color;
  final Color? textColor;

  const BloodLinkLogo({
    super.key,
    this.size = 80,
    this.showText = true,
    this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(size * 0.15),
          decoration: BoxDecoration(
            color: color ?? AppColors.surface,
            borderRadius: BorderRadius.circular(size * 0.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            Icons.favorite,
            color: color == null ? AppColors.primary : AppColors.surface,
            size: size * 0.6,
          ),
        ),
        if (showText) ...[
          const SizedBox(height: 12),
          Text(
            'BLOOD LINK',
            style: AppTextStyles.displayLarge.copyWith(
              fontSize: size * 0.35,
              color: textColor ?? AppColors.primary,
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ],
    );
  }
}
