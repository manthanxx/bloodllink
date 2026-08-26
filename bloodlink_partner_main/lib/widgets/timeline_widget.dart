import 'package:flutter/material.dart';
import '../models/delivery_model.dart';

class TimelineWidget extends StatelessWidget {
  final DeliveryStatus currentStatus;

  const TimelineWidget({
    super.key,
    required this.currentStatus,
  });

  @override
  Widget build(BuildContext context) {
    final stages = [
      {'status': DeliveryStatus.requested, 'label': 'Requested'},
      {'status': DeliveryStatus.accepted, 'label': 'Accepted'},
      {'status': DeliveryStatus.arrivingAtPickup, 'label': 'Arriving at Pickup'},
      {'status': DeliveryStatus.atPickup, 'label': 'At Pickup'},
      {'status': DeliveryStatus.collected, 'label': 'Collected'},
      {'status': DeliveryStatus.outForDelivery, 'label': 'Out for Delivery'},
      {'status': DeliveryStatus.delivered, 'label': 'Delivered'},
    ];

    int currentIndex = stages.indexWhere((s) => s['status'] == currentStatus);
    if (currentIndex == -1) {
      // Handle intermediate or special statuses
      if (currentStatus == DeliveryStatus.arrivedAtDestination) currentIndex = 5;
      if (currentStatus == DeliveryStatus.cancelled) return const Center(child: Text('Delivery Cancelled', style: TextStyle(color: Colors.red)));
    }

    return Column(
      children: List.generate(stages.length, (index) {
        final isCompleted = index <= currentIndex;
        final isLast = index == stages.length - 1;
        final stage = stages[index];

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted ? Colors.red : Colors.grey.shade300,
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check, size: 12, color: Colors.white)
                      : null,
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 40,
                    color: isCompleted ? Colors.red : Colors.grey.shade300,
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stage['label'] as String,
                    style: TextStyle(
                      fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                      color: isCompleted ? Colors.black : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
