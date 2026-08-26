import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/partner.dart';
import '../../widgets/app_widgets.dart';

class PartnersScreen extends StatelessWidget {
  const PartnersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final partners = [
      Partner(
        id: 'PART-01',
        uid: 'u1',
        name: 'Partner 01 (Aarav Sharma)',
        contact: '+91 91111 22222',
        verificationStatus: PartnerVerificationStatus.verified,
        isOnline: true,
        currentDelivery: 'DEL-1024',
        completedDeliveries: 142,
        vehicleType: 'Motorcycle',
        licensePlate: 'MH-31-AA-1234',
        joinedDate: DateTime.now().subtract(const Duration(days: 365)),
        updatedAt: DateTime.now(),
      ),
      Partner(
        id: 'PART-02',
        uid: 'u2',
        name: 'Partner 02 (Rohan Verma)',
        contact: '+91 93333 44444',
        verificationStatus: PartnerVerificationStatus.verified,
        isOnline: false,
        completedDeliveries: 89,
        vehicleType: 'Van',
        licensePlate: 'MH-31-BB-5678',
        joinedDate: DateTime.now().subtract(const Duration(days: 200)),
        updatedAt: DateTime.now(),
      ),
      Partner(
        id: 'PART-03',
        uid: 'u3',
        name: 'Partner 03 (Priya Patel)',
        contact: '+91 95555 66666',
        verificationStatus: PartnerVerificationStatus.pending,
        isOnline: true,
        completedDeliveries: 12,
        vehicleType: 'Motorcycle',
        licensePlate: 'MH-31-CC-9012',
        joinedDate: DateTime.now().subtract(const Duration(days: 30)),
        updatedAt: DateTime.now(),
      ),
      Partner(
        id: 'PART-04',
        uid: 'u4',
        name: 'Partner 04 (Amit Singh)',
        contact: '+91 96666 77777',
        verificationStatus: PartnerVerificationStatus.verified,
        isOnline: true,
        completedDeliveries: 56,
        vehicleType: 'Bike',
        licensePlate: 'MH-31-DD-3456',
        joinedDate: DateTime.now().subtract(const Duration(days: 150)),
        updatedAt: DateTime.now(),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppHeader(
            title: 'Logistics Fleet',
            subtitle: 'Monitor and manage the dedicated delivery partners coordinating life-saving transit',
          ),
          Expanded(
            child: AppCard(
              title: 'Fleet Directory',
              padding: EdgeInsets.zero,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: DataTable(
                    horizontalMargin: 20,
                    headingRowHeight: 56,
                    columns: const [
                      DataColumn(label: Text('PARTNER ID')),
                      DataColumn(label: Text('NAME & CONTACT')),
                      DataColumn(label: Text('AVAILABILITY')),
                      DataColumn(label: Text('TRUST SCORE')),
                      DataColumn(label: Text('COMPLETED')),
                      DataColumn(label: Text('STATUS')),
                      DataColumn(label: Text('ACTIONS')),
                    ],
                    rows: partners.map((p) {
                      return DataRow(cells: [
                        DataCell(Text(p.id, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              Text(p.contact, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        DataCell(
                          Row(
                            children: [
                              Container(width: 8, height: 8, decoration: BoxDecoration(color: p.isOnline ? AppColors.success : AppColors.textLight, shape: BoxShape.circle)),
                              const SizedBox(width: 8),
                              Text(p.isOnline ? 'ONLINE' : 'OFFLINE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: p.isOnline ? AppColors.success : AppColors.textLight)),
                            ],
                          ),
                        ),
                        DataCell(
                          Row(
                            children: const [
                              Icon(Icons.star, size: 14, color: AppColors.warning),
                              Icon(Icons.star, size: 14, color: AppColors.warning),
                              Icon(Icons.star, size: 14, color: AppColors.warning),
                              Icon(Icons.star, size: 14, color: AppColors.warning),
                              Icon(Icons.star_half, size: 14, color: AppColors.warning),
                            ],
                          ),
                        ),
                        DataCell(Text('${p.completedDeliveries}', style: const TextStyle(fontWeight: FontWeight.bold))),
                        DataCell(
                          AppStatusBadge(
                            label: p.isVerified ? 'VERIFIED' : 'PENDING',
                            color: p.isVerified ? AppColors.success : AppColors.warning,
                          ),
                        ),
                        DataCell(
                          IconButton(icon: const Icon(Icons.more_vert, size: 18), onPressed: () {}),
                        ),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
