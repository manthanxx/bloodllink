import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../services/delivery_service.dart';
import '../../models/delivery_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/status_badge.dart';

class ArrivedAtPickupScreen extends StatelessWidget {
  final String id;
  const ArrivedAtPickupScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pickup Arrival'),
      ),
      body: Consumer<DeliveryService>(
        builder: (context, service, child) {
          final delivery = service.activeDelivery;

          if (delivery == null || delivery.id != id) {
            return const Center(child: CircularProgressIndicator());
          }

          final bool isAtPickup = delivery.status == DeliveryStatus.atPickup;

          return Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  size: 100,
                  color: AppColors.primary,
                ),
                AppSpacing.heightL,
                Text(
                  isAtPickup
                      ? 'You are at the pickup location'
                      : 'Arrived at the location?',
                  style: AppTextStyles.headline3,
                  textAlign: TextAlign.center,
                ),
                AppSpacing.heightS,
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Column(
                    children: [
                      Text(
                        delivery.pickupLocation.name,
                        style: AppTextStyles.subtitle1.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.verified, color: Colors.blue, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            'Verified Blood Link Partner',
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        delivery.pickupLocation.address,
                        style: AppTextStyles.caption,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                AppSpacing.heightM,
                Text(
                  isAtPickup
                      ? 'Please verify the blood components and collect them.'
                      : 'Confirm your arrival to proceed with blood collection.',
                  style: AppTextStyles.bodyText2,
                  textAlign: TextAlign.center,
                ),
                AppSpacing.heightL,
                if (isAtPickup)
                  const StatusBadge(
                    text: 'AT PICKUP',
                    color: AppColors.success,
                  ),
                const Spacer(),
                if (!isAtPickup)
                  Column(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          // Mock navigation
                        },
                        icon: const Icon(Icons.navigation),
                        label: const Text('Navigate to Hospital'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.m),
                      ElevatedButton(
                        onPressed: () {
                          service.updateStatus(delivery.id, DeliveryStatus.atPickup);
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        child: const Text('I\'ve Arrived'),
                      ),
                    ],
                  )
                else
                  ElevatedButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => ConfirmationDialog(
                          title: 'Confirm Blood Collection',
                          content: 'Have you verified and collected the blood components from ${delivery.pickupLocation.name}?',
                          confirmText: 'Confirm Collection',
                          onConfirm: () {
                            context.push('/collection/${delivery.id}');
                          },
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text('Proceed to Collection'),
                  ),
                AppSpacing.heightL,
              ],
            ),
          );
        },
      ),
    );
  }
}
