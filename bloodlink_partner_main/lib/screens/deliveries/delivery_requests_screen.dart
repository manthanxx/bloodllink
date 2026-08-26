import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../services/delivery_service.dart';
import '../../services/partner_service.dart';
import '../../models/delivery_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

class DeliveryRequestsScreen extends StatefulWidget {
  const DeliveryRequestsScreen({super.key});

  @override
  State<DeliveryRequestsScreen> createState() => _DeliveryRequestsScreenState();
}

class _DeliveryRequestsScreenState extends State<DeliveryRequestsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeliveryService>().fetchRequests();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Delivery Requests'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Urgent'),
            Tab(text: 'Nearby'),
          ],
        ),
      ),
      body: Consumer<DeliveryService>(
        builder: (context, service, child) {
          if (service.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }

          final requests = service.requests;

          return TabBarView(
            controller: _tabController,
            children: [
              _buildList(requests),
              _buildList(requests.where((r) => r.priority != DeliveryPriority.normal).toList()),
              _buildList(requests), // In mock, nearby is same as all
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(List<DeliveryModel> deliveries) {
    if (deliveries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: AppColors.textSecondary.withValues(alpha: 0.5)),
            const SizedBox(height: AppSpacing.m),
            Text(
              'No delivery requests found',
              style: AppTextStyles.subtitle1.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.m),
      itemCount: deliveries.length,
      itemBuilder: (context, index) {
        final delivery = deliveries[index];
        return _buildRequestCard(context, delivery);
      },
    );
  }

  Widget _buildRequestCard(BuildContext context, DeliveryModel delivery) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.m),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.bloodtype, color: AppColors.primary),
                        const SizedBox(width: AppSpacing.s),
                        Text(
                          '${delivery.bloodGroup} ${delivery.component}',
                          style: AppTextStyles.subtitle1.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    if (delivery.priority != DeliveryPriority.normal)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          delivery.priority.name.toUpperCase(),
                          style: AppTextStyles.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s),
                Text('${delivery.quantity} Units', style: AppTextStyles.bodyText2),
                const Divider(),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              'From: ${delivery.pickupLocation.name}',
                              style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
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
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.flag_outlined, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'To: ${delivery.destinationLocation.name}',
                        style: AppTextStyles.caption,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s),
                Row(
                  children: [
                    const Icon(Icons.directions_bike, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(delivery.distance, style: AppTextStyles.caption),
                    const SizedBox(width: AppSpacing.m),
                    const Icon(Icons.access_time, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(delivery.estimatedTime, style: AppTextStyles.caption),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 0),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s),
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => _handleReject(context, delivery),
                    child: Text('Reject', style: TextStyle(color: AppColors.textSecondary)),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _handleAccept(context, delivery),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleAccept(BuildContext context, DeliveryModel delivery) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );
    
    try {
      final partnerId = context.read<PartnerService>().currentPartner?.id ?? '';
      await context.read<DeliveryService>().acceptDelivery(delivery.id, partnerId);
      
      if (!context.mounted) return;
      
      Navigator.pop(context); // Close loading
      context.push('/delivery-details/${delivery.id}');
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  void _handleReject(BuildContext context, DeliveryModel delivery) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Request?'),
        content: const Text('Are you sure you want to reject this delivery request?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Yes, Reject')),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      // Just hide locally or show a message. Reject is not a state in the machine.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request hidden')),
      );
    }
  }
}
