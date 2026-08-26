import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/blood_request.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_widgets.dart';

class EmergencyRequestsScreen extends StatelessWidget {
  const EmergencyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<BloodRequest>>(
      stream: context.read<FirestoreService>().getRequests(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final emergencyRequests = (snapshot.data ?? []).where((r) => r.isEmergency).toList();

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppHeader(
                title: 'Critical Emergency Monitor',
                subtitle: 'Real-time tracking of high-priority blood requirements across the network',
              ),
              Expanded(
                child: emergencyRequests.isEmpty 
                  ? const Center(child: Text('No active emergency requests'))
                  : ListView.separated(
                    itemCount: emergencyRequests.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final req = emergencyRequests[index];
                      return AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.error.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.emergency, color: AppColors.error, size: 28),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(req.id, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                      const SizedBox(width: 12),
                                      AppStatusBadge(label: req.bloodGroup.label, color: AppColors.primaryRed),
                                      const Spacer(),
                                      Text(
                                        'Time elapsed: ${DateTime.now().difference(req.requestTime).inMinutes} mins',
                                        style: const TextStyle(fontSize: 12, color: AppColors.error, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(req.hospitalName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                                  Text(
                                    'Request for ${req.units} units • ${req.status.label}',
                                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 20),
                            ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                              child: const Text('Priority Dispatch'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ),
            ],
          ),
        );
      }
    );
  }
}
