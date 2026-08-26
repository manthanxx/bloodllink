import 'package:bloodlink/core/theme/app_colors.dart';
import 'package:bloodlink/core/theme/app_sizes.dart';
import 'package:bloodlink/core/theme/app_text_styles.dart';
import 'package:bloodlink/models/blood_request_model.dart';
import 'package:bloodlink/repositories/auth_repository.dart';
import 'package:bloodlink/repositories/blood_request_repository.dart';
import 'package:bloodlink/routes/app_router.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class MyRequestsScreen extends StatelessWidget {
  const MyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authRepo = context.read<AuthRepository>();
    final requestRepo = context.watch<BloodRequestRepository>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Requests'),
      ),
      body: StreamBuilder<List<BloodRequestModel>>(
        stream: requestRepo.watchUserRequests(authRepo.currentUser!.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final requests = snapshot.data ?? [];
          if (requests.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history_rounded, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text('No requests found', style: AppTextStyles.bodyLarge.copyWith(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSizes.l),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return GestureDetector(
                onTap: () => Navigator.pushNamed(
                  context, 
                  AppRouter.requestTracking, 
                  arguments: request.requestId
                ),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusL),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${request.bloodGroup} • ${request.component}',
                            style: AppTextStyles.titleLarge,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getStatusColor(request.status).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              request.status.toUpperCase(),
                              style: TextStyle(
                                color: _getStatusColor(request.status),
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Patient: ${request.patientName}',
                        style: AppTextStyles.bodyLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Hospital: ${request.hospitalName}',
                        style: AppTextStyles.bodyMedium,
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            request.createdAt != null 
                                ? DateFormat('dd MMM yyyy, hh:mm a').format(request.createdAt!) 
                                : 'Just now',
                            style: AppTextStyles.labelSmall,
                          ),
                          Row(
                            children: [
                              Text(
                                '${request.units} Units',
                                style: AppTextStyles.titleMedium.copyWith(color: AppColors.primary),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return Colors.blue;
      case 'accepted': return Colors.orange;
      case 'processing': return Colors.indigo;
      case 'ready': return Colors.teal;
      case 'outfordelivery':
      case 'out_for_delivery': return Colors.deepPurple;
      case 'delivered': return Colors.green;
      case 'cancelled':
      case 'rejected': return AppColors.primary;
      default: return Colors.grey;
    }
  }
}
