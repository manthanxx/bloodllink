import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../services/delivery_service.dart';
import '../../models/delivery_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/location_card.dart';
import '../../widgets/timeline_widget.dart';

class DeliveryDetailsScreen extends StatefulWidget {
  final String id;
  const DeliveryDetailsScreen({super.key, required this.id});

  @override
  State<DeliveryDetailsScreen> createState() => _DeliveryDetailsScreenState();
}

class _DeliveryDetailsScreenState extends State<DeliveryDetailsScreen> {
  @override
  void initState() {
    super.initState();
    // In a real app, we'd fetch details here. 
    // For now, we assume it's in the service or fetch it if needed.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Details'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: Consumer<DeliveryService>(
        builder: (context, service, child) {
          // Find the delivery in requests or active
          DeliveryModel? delivery;
          if (service.activeDelivery?.id == widget.id) {
            delivery = service.activeDelivery;
          } else {
            try {
              delivery = service.requests.firstWhere((r) => r.id == widget.id);
            } catch (_) {
              try {
                delivery = service.history.firstWhere((h) => h.id == widget.id);
              } catch (_) {}
            }
          }

          if (delivery == null) {
            return const Center(child: Text('Delivery not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoCard(delivery),
                AppSpacing.heightL,
                _buildPickupPartnerBanner(delivery),
                AppSpacing.heightL,
                const Text('Route Information', style: AppTextStyles.subtitle1),
                AppSpacing.heightS,
                LocationCard(
                  pickup: delivery.pickupLocation,
                  destination: delivery.destinationLocation,
                ),
                const SizedBox(height: AppSpacing.l),
                const Text('Delivery Timeline', style: AppTextStyles.subtitle1),
                const SizedBox(height: AppSpacing.m),
                TimelineWidget(currentStatus: delivery.status),
                const SizedBox(height: 100), // Space for bottom button
              ],
            ),
          );
        },
      ),
      bottomSheet: Consumer<DeliveryService>(
        builder: (context, service, child) {
          DeliveryModel? delivery;
          if (service.activeDelivery?.id == widget.id) {
            delivery = service.activeDelivery;
          }

          if (delivery == null) return const SizedBox.shrink();

          return Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))
              ],
            ),
            child: SafeArea(
              child: _buildActionButton(context, delivery),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard(DeliveryModel delivery) {
    return Card(
      elevation: 0,
      color: AppColors.primary.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoItem('Group', delivery.bloodGroup),
                _buildInfoItem('Component', delivery.component),
                _buildInfoItem('Quantity', '${delivery.quantity} Units'),
              ],
            ),
            const Divider(height: AppSpacing.l),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoItem('Distance', delivery.distance),
                _buildInfoItem('Est. Time', delivery.estimatedTime),
                _buildInfoItem('Priority', delivery.priority.name.toUpperCase()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPickupPartnerBanner(DeliveryModel delivery) {
    return Container(
      padding: AppSpacing.allM,
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('PICKUP FACILITY', style: AppTextStyles.caption),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.local_hospital, color: Colors.blue),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      delivery.pickupLocation.name,
                      style: AppTextStyles.bodyText1.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.verified, color: Colors.blue, size: 14),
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
                  ],
                ),
              ),
              TextButton(
                onPressed: () => context.push('/partner-facility/FAC-01'), // Mock ID
                child: const Text('DETAILS'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Text(value, style: AppTextStyles.bodyText1.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildActionButton(BuildContext context, DeliveryModel delivery) {
    String label = '';
    String route = '';

    switch (delivery.status) {
      case DeliveryStatus.accepted:
        label = 'Start Journey to Pickup';
        route = '/pickup/${delivery.id}';
        break;
      case DeliveryStatus.arrivingAtPickup:
        label = 'Arrived at Pickup';
        route = '/pickup/${delivery.id}';
        break;
      case DeliveryStatus.atPickup:
        label = 'Confirm Collection';
        route = '/collection/${delivery.id}';
        break;
      case DeliveryStatus.collected:
        label = 'Start Delivery';
        route = '/delivery-active/${delivery.id}';
        break;
      case DeliveryStatus.outForDelivery:
        label = 'Confirm Handover';
        route = '/completion/${delivery.id}';
        break;
      case DeliveryStatus.arrivedAtDestination:
        label = 'Complete Handover';
        route = '/completion/${delivery.id}';
        break;
      default:
        return const SizedBox.shrink();
    }

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () => context.push(route),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(label),
      ),
    );
  }
}
