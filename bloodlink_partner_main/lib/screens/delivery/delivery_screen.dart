import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../services/delivery_service.dart';
import '../../models/delivery_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/location_card.dart';

class DeliveryScreen extends StatelessWidget {
  final String id;
  const DeliveryScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Delivery'),
      ),
      body: Consumer<DeliveryService>(
        builder: (context, service, child) {
          final delivery = service.activeDelivery;

          if (delivery == null || delivery.id != id) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: AppColors.success),
                      AppSpacing.widthS,
                      const Expanded(
                        child: Text(
                          'Blood Collected Successfully',
                          style: TextStyle(
                            color: AppColors.success,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.heightL,
                const Text('Destination Details', style: AppTextStyles.subtitle1),
                AppSpacing.heightS,
                LocationCard(
                  pickup: delivery.pickupLocation,
                  destination: delivery.destinationLocation,
                ),
                AppSpacing.heightL,
                const Text('Recipient Info', style: AppTextStyles.subtitle1),
                AppSpacing.heightS,
                _buildRecipientCard(),
                const SizedBox(height: 100),
              ],
            ),
          );
        },
      ),
      bottomSheet: Consumer<DeliveryService>(
        builder: (context, service, child) {
          final delivery = service.activeDelivery;
          if (delivery == null) return const SizedBox.shrink();

          final bool isOutForDelivery = delivery.status == DeliveryStatus.outForDelivery;

          return Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isOutForDelivery)
                    ElevatedButton(
                      onPressed: () {
                        service.updateStatus(delivery.id, DeliveryStatus.outForDelivery);
                      },
                      child: const Text('Start Delivery'),
                    )
                  else ...[
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              // Mock navigation
                            },
                            icon: const Icon(Icons.navigation),
                            label: const Text('Navigate'),
                          ),
                        ),
                        AppSpacing.widthM,
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              context.push('/completion/${delivery.id}');
                            },
                            child: const Text('Confirm Delivery'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecipientCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: AppColors.backgroundLight,
              child: Icon(Icons.person, color: AppColors.primary),
            ),
            AppSpacing.widthM,
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dr. Sarah Johnson', style: AppTextStyles.bodyText1),
                  Text('Head of Hematology', style: AppTextStyles.caption),
                ],
              ),
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.phone, color: AppColors.success),
            ),
          ],
        ),
      ),
    );
  }
}
