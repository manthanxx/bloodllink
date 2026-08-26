import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/app_widgets.dart';

class AdminDeliveryScreen extends StatelessWidget {
  const AdminDeliveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppHeader(
            title: 'Live Transit Monitor',
            subtitle: 'Real-time tracking of blood units from nodes to medical facilities',
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: AppCard(
                    title: 'Active Deliveries in Network',
                    padding: EdgeInsets.zero,
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        _deliveryItem(
                          id: 'DEL-1024',
                          group: 'O+',
                          qty: '2 Units',
                          from: 'Hibe Blood Center',
                          to: 'Sunrise Hospital',
                          partner: 'Partner 01',
                          eta: '11 min',
                          status: 'IN TRANSIT',
                          statusColor: AppColors.info,
                        ),
                        const Divider(),
                        _deliveryItem(
                          id: 'DEL-1025',
                          group: 'A+',
                          qty: '1 Unit',
                          from: 'Central Blood Bank',
                          to: 'City General',
                          partner: 'Partner 03',
                          eta: '4 min',
                          status: 'ARRIVING',
                          statusColor: AppColors.success,
                        ),
                        const Divider(),
                        _deliveryItem(
                          id: 'DEL-1026',
                          group: 'B-',
                          qty: '3 Units',
                          from: 'Lifeline Blood Center',
                          to: 'St. Marys',
                          partner: 'Partner 02',
                          eta: 'N/A',
                          status: 'PICKUP',
                          statusColor: AppColors.warning,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 2,
                  child: AppCard(
                    title: 'Network Routing Map',
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.map, size: 80, color: AppColors.textLight),
                        const SizedBox(height: 24),
                        const Text('GPS Tracking Active', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 8),
                        const Text(
                          'Showing real-time partner locations and shortest path routing between Blood Banks and Hospitals.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 24),
                        OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.fullscreen),
                          label: const Text('Expand Map'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _deliveryItem({
    required String id,
    required String group,
    required String qty,
    required String from,
    required String to,
    required String partner,
    required String eta,
    required String status,
    required Color statusColor,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.all(20),
      leading: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.lightRed,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.local_shipping, color: AppColors.primaryRed, size: 24),
      ),
      title: Row(
        children: [
          Text(id, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(width: 12),
          AppStatusBadge(label: group, color: AppColors.primaryRed),
          const SizedBox(width: 8),
          Text(qty, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const Spacer(),
          AppStatusBadge(label: status, color: statusColor),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _nodePath('FROM', from),
                  const SizedBox(height: 8),
                  _nodePath('TO', to),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(partner, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text('ETA: $eta', style: const TextStyle(fontSize: 12, color: AppColors.success, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _nodePath(String label, String value) {
    return Row(
      children: [
        SizedBox(width: 40, child: Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textLight, fontWeight: FontWeight.bold))),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
