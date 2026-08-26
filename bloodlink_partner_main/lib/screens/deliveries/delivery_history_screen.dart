import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/delivery_service.dart';
import '../../models/delivery_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

class DeliveryHistoryScreen extends StatefulWidget {
  const DeliveryHistoryScreen({super.key});

  @override
  State<DeliveryHistoryScreen> createState() => _DeliveryHistoryScreenState();
}

class _DeliveryHistoryScreenState extends State<DeliveryHistoryScreen> {
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeliveryService>().fetchHistory('current_partner_id');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Delivery History'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) => setState(() => _filter = value),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'All', child: Text('All')),
              const PopupMenuItem(value: 'Completed', child: Text('Completed')),
              const PopupMenuItem(value: 'Cancelled', child: Text('Cancelled')),
            ],
          ),
        ],
      ),
      body: Consumer<DeliveryService>(
        builder: (context, service, child) {
          if (service.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }

          var history = service.history;
          if (_filter == 'Completed') {
            history = history.where((h) => h.status == DeliveryStatus.delivered).toList();
          } else if (_filter == 'Cancelled') {
            history = history.where((h) => h.status == DeliveryStatus.cancelled).toList();
          }

          if (history.isEmpty) {
            return Center(
              child: Text('No delivery history found', style: AppTextStyles.bodyText1),
            );
          }

          final groupedHistory = _groupHistory(history);

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.m),
            itemCount: groupedHistory.length,
            itemBuilder: (context, index) {
              final group = groupedHistory[index];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                    child: Text(
                      group.title,
                      style: AppTextStyles.subtitle2.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ...group.items.map((delivery) => _buildHistoryCard(delivery)),
                ],
              );
            },
          );
        },
      ),
    );
  }

  List<_HistoryGroup> _groupHistory(List<DeliveryModel> history) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final Map<String, List<DeliveryModel>> groups = {
      'Today': [],
      'Yesterday': [],
      'Earlier': [],
    };

    for (var delivery in history) {
      final date = DateTime(delivery.createdAt.year, delivery.createdAt.month, delivery.createdAt.day);
      if (date == today) {
        groups['Today']!.add(delivery);
      } else if (date == yesterday) {
        groups['Yesterday']!.add(delivery);
      } else {
        groups['Earlier']!.add(delivery);
      }
    }

    return groups.entries
        .where((e) => e.value.isNotEmpty)
        .map((e) => _HistoryGroup(e.key, e.value))
        .toList();
  }

  Widget _buildHistoryCard(DeliveryModel delivery) {
    final isCompleted = delivery.status == DeliveryStatus.delivered;
    
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.s),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (isCompleted ? Colors.green : Colors.red).withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isCompleted ? Icons.check : Icons.close,
            color: isCompleted ? Colors.green : Colors.red,
            size: 20,
          ),
        ),
        title: Text(
          '${delivery.bloodGroup} ${delivery.component}',
          style: AppTextStyles.bodyText1.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${delivery.destinationLocation.name} • ${DateFormat('hh:mm a').format(delivery.createdAt)}',
          style: AppTextStyles.caption,
        ),
        trailing: Text(
          isCompleted ? 'Completed' : 'Cancelled',
          style: AppTextStyles.caption.copyWith(
            color: isCompleted ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _HistoryGroup {
  final String title;
  final List<DeliveryModel> items;
  _HistoryGroup(this.title, this.items);
}
