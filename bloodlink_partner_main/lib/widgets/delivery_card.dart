import 'package:flutter/material.dart';
import 'package:bloodlink_partner_1/core/theme/app_colors.dart';
import 'package:bloodlink_partner_1/core/theme/app_spacing.dart';
import 'package:bloodlink_partner_1/core/theme/app_text_styles.dart';
import 'package:bloodlink_partner_1/core/theme/app_radius.dart';
import 'package:bloodlink_partner_1/models/delivery_model.dart';
import 'emergency_badge.dart';

class DeliveryCard extends StatelessWidget {
  final DeliveryModel delivery;
  final VoidCallback? onTap;
  final bool isActive;

  const DeliveryCard({
    super.key,
    required this.delivery,
    this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: isActive 
            ? Border.all(color: AppColors.primary, width: 2) 
            : Border.all(color: AppColors.divider, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.cardRadius),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.xs),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.bloodtype,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${delivery.bloodGroup} ${delivery.component}",
                              style: AppTextStyles.subtitle1,
                            ),
                            Text(
                              "${delivery.quantity} Units",
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (delivery.priority == DeliveryPriority.emergency)
                      const EmergencyBadge(label: "EMERGENCY"),
                  ],
                ),
                const Divider(height: AppSpacing.l),
                _buildLocationInfo(
                  icon: Icons.radio_button_checked,
                  iconColor: AppColors.primary,
                  label: "Pickup",
                  name: delivery.pickupLocation.name,
                  address: delivery.pickupLocation.address,
                  isPartner: true, // In this demo, pickup is always from a partner
                ),
                const SizedBox(height: AppSpacing.s),
                _buildLocationInfo(
                  icon: Icons.location_on,
                  iconColor: AppColors.success,
                  label: "Destination",
                  name: delivery.destinationLocation.name,
                  address: delivery.destinationLocation.address,
                ),
                const Divider(height: AppSpacing.l),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.directions_bike, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(delivery.distance, style: AppTextStyles.bodyText2),
                        const SizedBox(width: AppSpacing.m),
                        const Icon(Icons.timer, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(delivery.estimatedTime, style: AppTextStyles.bodyText2),
                      ],
                    ),
                    if (isActive)
                      ElevatedButton(
                        onPressed: onTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.s),
                          ),
                        ),
                        child: const Text("View Delivery"),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLocationInfo({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String name,
    required String address,
    bool isPartner = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      name,
                      style: AppTextStyles.bodyText2.copyWith(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isPartner) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.verified, color: Colors.blue, size: 12),
                    const SizedBox(width: 2),
                    Text(
                      "Partner",
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ],
              ),
              Text(
                address,
                style: AppTextStyles.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
