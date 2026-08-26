import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../models/blood_request.dart';
import '../../services/firestore_service.dart';
import '../../main.dart';
import '../../widgets/app_widgets.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  String _activeFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<AppState>().currentUser;
    if (currentUser == null) return const Center(child: Text('User not logged in'));

    return StreamBuilder<List<BloodRequest>>(
      stream: context.read<FirestoreService>().getRequests(bloodBankId: currentUser.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final requests = (snapshot.data ?? []).where((req) {
          if (_activeFilter == 'All') return true;
          if (_activeFilter == 'Emergency') return req.isEmergency;
          if (_activeFilter == 'Pending') return req.status == RequestStatus.pending || req.status == RequestStatus.searching;
          if (_activeFilter == 'Active') return req.status != RequestStatus.delivered;
          if (_activeFilter == 'Ready') return req.status == RequestStatus.dispatched;
          return true;
        }).toList();

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppHeader(
                title: 'Fulfillment Queue',
                subtitle: 'Manage incoming blood requests and coordinate hospital deliveries',
              ),
              // Status Tabs
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    _buildTab('All', requests.length),
                    _buildTab('Emergency', requests.where((r) => r.isEmergency).length),
                    _buildTab('Pending', requests.where((r) => r.status == RequestStatus.pending).length),
                    _buildTab('Active', requests.where((r) => r.status != RequestStatus.delivered).length),
                    _buildTab('Ready', requests.where((r) => r.status == RequestStatus.dispatched).length),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: AppCard(
                  title: 'Request Ledger',
                  padding: EdgeInsets.zero,
                  child: requests.isEmpty
                      ? _buildEmptyState()
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: DataTable(
                              horizontalMargin: 20,
                              headingRowHeight: 56,
                              dataRowMaxHeight: 72,
                              columns: const [
                                DataColumn(label: Text('REQUEST ID')),
                                DataColumn(label: Text('BLOOD')),
                                DataColumn(label: Text('HOSPITAL')),
                                DataColumn(label: Text('PRIORITY')),
                                DataColumn(label: Text('TIME')),
                                DataColumn(label: Text('STATUS')),
                                DataColumn(label: Text('ACTIONS')),
                              ],
                              rows: requests.map((request) {
                                return DataRow(
                                  color: request.isEmergency ? WidgetStateProperty.all(AppColors.error.withValues(alpha: 0.02)) : null,
                                  cells: [
                                    DataCell(Text(request.id, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                                    DataCell(
                                      Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          AppStatusBadge(label: request.bloodGroup.label, color: AppColors.primaryRed),
                                          const SizedBox(height: 4),
                                          Text('${request.units} Units', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                        ],
                                      ),
                                    ),
                                    DataCell(
                                      Text(request.hospitalName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                                    ),
                                    DataCell(
                                      AppStatusBadge(
                                        label: request.isEmergency ? 'EMERGENCY' : 'NORMAL',
                                        color: request.isEmergency ? AppColors.error : AppColors.textLight,
                                      ),
                                    ),
                                    DataCell(Text(DateFormat('HH:mm').format(request.requestTime), style: const TextStyle(fontSize: 12))),
                                    DataCell(_buildStatusChip(request.status)),
                                    DataCell(
                                      ElevatedButton(
                                        onPressed: () => _showRequestDetails(context, request, currentUser.uid),
                                        style: ElevatedButton.styleFrom(
                                          minimumSize: const Size(80, 32),
                                          padding: const EdgeInsets.symmetric(horizontal: 12),
                                        ),
                                        child: const Text('Manage', style: TextStyle(fontSize: 11)),
                                      ),
                                    ),
                                  ],
                                );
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
    );
  }

  Widget _buildTab(String label, int count) {
    final isActive = _activeFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 24.0),
      child: InkWell(
        onTap: () => setState(() => _activeFilter = label),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                    color: isActive ? AppColors.primaryRed : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.primaryRed : AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    count.toString(),
                    style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            if (isActive)
              Container(
                margin: const EdgeInsets.only(top: 8),
                height: 2,
                width: 40,
                color: AppColors.primaryRed,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_turned_in_outlined, size: 64, color: AppColors.textLight),
          SizedBox(height: 16),
          Text('Fulfillment queue is clear.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          SizedBox(height: 8),
          Text('No requests matching the selected filter.', style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildStatusChip(RequestStatus status) {
    Color color = AppColors.info;
    switch (status) {
      case RequestStatus.pending: color = AppColors.textLight;
      case RequestStatus.searching: color = AppColors.warning;
      case RequestStatus.matched: color = AppColors.info;
      case RequestStatus.available: color = AppColors.success;
      case RequestStatus.reserved: color = AppColors.reserved;
      case RequestStatus.collected: color = AppColors.collected;
      case RequestStatus.readyForPickup: color = AppColors.info;
      case RequestStatus.dispatched: color = AppColors.dispatched;
      case RequestStatus.outForDelivery: color = AppColors.info;
      case RequestStatus.delivered: color = AppColors.delivered;
      case RequestStatus.completed: color = AppColors.success;
      case RequestStatus.cancelled: color = AppColors.textLight;
      case RequestStatus.rejected: color = AppColors.error;
    }
    return AppStatusBadge(label: status.label, color: color);
  }

  void _showRequestDetails(BuildContext context, BloodRequest request, String bloodBankId) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800, maxHeight: 700),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.description_outlined, color: AppColors.primaryRed),
                            const SizedBox(width: 12),
                            Text('Management Console', style: Theme.of(context).textTheme.titleLarge),
                          ],
                        ),
                        const SizedBox(height: 24),
                        AppCard(
                          title: 'Hospital Information',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(request.hospitalName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              const Text('24 MG Road, Ahmedabad • Emergency Desk', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Icon(Icons.phone, size: 14, color: AppColors.info),
                                  const SizedBox(width: 8),
                                  Text(request.contactNumber ?? '+91 98765 43210', style: const TextStyle(fontSize: 13)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        AppCard(
                          title: 'Request Payload',
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('BLOOD GROUP', style: TextStyle(fontSize: 11, color: AppColors.textLight, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  AppStatusBadge(label: request.bloodGroup.label, color: AppColors.primaryRed),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('QUANTITY', style: TextStyle(fontSize: 11, color: AppColors.textLight, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text('${request.units} Units', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('PRIORITY', style: TextStyle(fontSize: 11, color: AppColors.textLight, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  AppStatusBadge(
                                    label: request.isEmergency ? 'EMERGENCY' : 'NORMAL',
                                    color: request.isEmergency ? AppColors.error : AppColors.textLight,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text('Operational Actions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            if (request.status == RequestStatus.pending)
                              ElevatedButton(
                                onPressed: () => _handleReservation(context, request, bloodBankId),
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                                child: const Text('Accept & Reserve Blood'),
                              ),
                            if (request.status == RequestStatus.reserved)
                              ElevatedButton(
                                onPressed: () async {
                                  await context.read<FirestoreService>().updateRequestStatus(request.id, RequestStatus.collected);
                                  if (context.mounted) Navigator.pop(context);
                                },
                                child: const Text('Start Preparation'),
                              ),
                            if (request.status == RequestStatus.collected)
                              ElevatedButton(
                                onPressed: () async {
                                  await context.read<FirestoreService>().updateRequestStatus(request.id, RequestStatus.dispatched);
                                  if (context.mounted) Navigator.pop(context);
                                },
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.info),
                                child: const Text('Ready for Pickup'),
                              ),
                            OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close Console'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const VerticalDivider(width: 48),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('ECOSYSTEM TIMELINE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textLight)),
                      const SizedBox(height: 24),
                      Expanded(
                        child: AppTimeline(
                          steps: [
                            AppTimelineStep(title: 'Request Created', subtitle: 'Hospital submitted requirement', isCompleted: true),
                            AppTimelineStep(title: 'Searching', subtitle: 'Scanning network inventory', isCompleted: request.status.index >= RequestStatus.searching.index),
                            AppTimelineStep(title: 'Blood Found', subtitle: 'Units identified at Central BB', isCompleted: request.status.index >= RequestStatus.available.index),
                            AppTimelineStep(title: 'Reserved', subtitle: 'Stock locked for patient', isCompleted: request.status.index >= RequestStatus.reserved.index, isCurrent: request.status == RequestStatus.reserved),
                            AppTimelineStep(title: 'Preparing', subtitle: 'Cross-matching and packing', isCompleted: request.status.index >= RequestStatus.collected.index, isCurrent: request.status == RequestStatus.collected),
                            AppTimelineStep(title: 'Ready for Pickup', subtitle: 'Awaiting delivery partner', isCompleted: request.status.index >= RequestStatus.dispatched.index, isCurrent: request.status == RequestStatus.dispatched),
                            AppTimelineStep(title: 'Completed', subtitle: 'Delivered to hospital', isCompleted: request.status.index >= RequestStatus.delivered.index),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleReservation(BuildContext context, BloodRequest request, String bloodBankId) async {
    final firestore = context.read<FirestoreService>();
    
    // Find matching inventory
    final inventory = await firestore.getInventory(bloodBankId).first;
    final match = inventory.firstWhere(
      (i) => i.group == request.bloodGroup && i.component == request.component && i.availableUnits >= request.units,
      orElse: () => throw Exception('Insufficient inventory'),
    );

    try {
      bool success = await firestore.reserveBlood(match.id, request.id, request.units);
      if (context.mounted) {
        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Blood reserved successfully')));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reservation failed. Please check inventory.')));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }
}
