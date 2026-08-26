import 'package:bloodlink/core/theme/app_colors.dart';
import 'package:bloodlink/core/theme/app_sizes.dart';
import 'package:bloodlink/core/theme/app_text_styles.dart';
import 'package:bloodlink/models/blood_request_model.dart';
import 'package:bloodlink/repositories/blood_request_repository.dart';
import 'package:bloodlink/routes/app_router.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class RequestTrackingScreen extends StatelessWidget {
  final String requestId;

  const RequestTrackingScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    final requestRepo = context.watch<BloodRequestRepository>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Track Request'),
      ),
      body: StreamBuilder<BloodRequestModel?>(
        stream: requestRepo.watchRequest(requestId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final request = snapshot.data;
          if (request == null) {
            return const Center(child: Text('Request not found.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(request),
                const SizedBox(height: AppSizes.xl),
                Text('Status Timeline', style: AppTextStyles.headlineMedium),
                const SizedBox(height: AppSizes.m),
                _buildTimeline(request),
                const SizedBox(height: AppSizes.xl),
                _buildDetailsCard(request),
                if (request.status.toLowerCase() == 'readyforpickup' || 
                    request.status.toLowerCase() == 'ready_for_pickup')
                  Padding(
                    padding: const EdgeInsets.only(top: AppSizes.xl),
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pushNamed(
                        context, 
                        AppRouter.qrVerification, 
                        arguments: request
                      ),
                      icon: const Icon(Icons.qr_code_2),
                      label: const Text('Show Verification QR'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                const SizedBox(height: AppSizes.xxl),
                if (request.status.toUpperCase() == 'PENDING')
                  Center(
                    child: TextButton(
                      onPressed: () => _cancelRequest(context, requestRepo),
                      child: const Text('Cancel Request', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BloodRequestModel request) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: const Icon(Icons.bloodtype, color: Colors.white, size: 35),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${request.bloodGroup} • ${request.component}',
                  style: AppTextStyles.titleLarge.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Units: ${request.units}',
                  style: AppTextStyles.bodyMedium.copyWith(color: Colors.white.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              request.status.toUpperCase(),
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(BloodRequestModel request) {
    final statuses = ['pending', 'searching', 'matched', 'reserved', 'readyForPickup', 'outForDelivery', 'delivered', 'completed'];
    final currentIndex = statuses.indexOf(request.status.toLowerCase());

    return Column(
      children: statuses.asMap().entries.map((entry) {
        final index = entry.key;
        final status = entry.value;
        final isCompleted = index <= currentIndex;
        final isCancelled = request.status.toUpperCase() == 'CANCELLED';
        final isRejected = request.status.toUpperCase() == 'REJECTED';
        final isLast = index == statuses.length - 1;

        if ((isCancelled || isRejected) && !isCompleted) {
           return const SizedBox.shrink();
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isCompleted ? AppColors.primary : Colors.grey.shade300,
                    shape: BoxShape.circle,
                  ),
                  child: isCompleted ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 40,
                    color: isCompleted ? AppColors.primary : Colors.grey.shade300,
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.replaceAll('_', ' '),
                    style: TextStyle(
                      fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                      color: isCompleted ? Colors.black : Colors.grey,
                    ),
                  ),
                  if (isCompleted && status == 'PENDING' && request.createdAt != null)
                    Text(
                      DateFormat('dd MMM, hh:mm a').format(request.createdAt!),
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildDetailsCard(BloodRequestModel request) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoRow(Icons.person_outline, 'Patient', request.patientName),
          const Divider(height: 32),
          _infoRow(Icons.local_hospital_outlined, 'Hospital', request.hospitalName),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 32),
            child: Text(request.hospitalAddress, style: AppTextStyles.bodyMedium),
          ),
          const Divider(height: 32),
          _infoRow(Icons.priority_high_rounded, 'Urgency', request.priority),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 12),
        Text('$label: ', style: const TextStyle(color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }

  void _cancelRequest(BuildContext context, BloodRequestRepository repo) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Request?'),
        content: const Text('Are you sure you want to cancel this blood request?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Yes, Cancel')),
        ],
      ),
    );

    if (confirm == true) {
      await repo.updateRequestStatus(requestId, 'cancelled');
    }
  }
}
