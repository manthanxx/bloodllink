import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/blood_request.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_widgets.dart';

class AdminRequestsScreen extends StatefulWidget {
  const AdminRequestsScreen({super.key});

  @override
  State<AdminRequestsScreen> createState() => _AdminRequestsScreenState();
}

class _AdminRequestsScreenState extends State<AdminRequestsScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<BloodRequest>>(
      stream: context.read<FirestoreService>().getRequests(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final requests = (snapshot.data ?? []).where((req) {
          return req.id.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                 req.hospitalName.toLowerCase().contains(_searchQuery.toLowerCase());
        }).toList();

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppHeader(
                title: 'Ecosystem Request Monitor',
                subtitle: 'End-to-end visibility of all blood requirements and fulfillment cycles',
              ),
              // Toolbar
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Search by REQ ID or Hospital name...',
                          prefixIcon: Icon(Icons.search, size: 20),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                        ),
                        onChanged: (val) => setState(() => _searchQuery = val),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: AppCard(
                  title: 'Master Request Ledger',
                  padding: EdgeInsets.zero,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: DataTable(
                        horizontalMargin: 20,
                        headingRowHeight: 56,
                        columns: const [
                          DataColumn(label: Text('ID')),
                          DataColumn(label: Text('BLOOD GROUP')),
                          DataColumn(label: Text('HOSPITAL')),
                          DataColumn(label: Text('UNITS')),
                          DataColumn(label: Text('PRIORITY')),
                          DataColumn(label: Text('STATUS')),
                          DataColumn(label: Text('ACTIONS')),
                        ],
                        rows: requests.map((req) {
                          return DataRow(
                            cells: [
                              DataCell(Text(req.id, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                              DataCell(AppStatusBadge(label: req.bloodGroup.label, color: AppColors.primaryRed)),
                              DataCell(Text(req.hospitalName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500))),
                              DataCell(Text('${req.units} Units')),
                              DataCell(AppStatusBadge(
                                label: req.isEmergency ? 'EMERGENCY' : 'NORMAL',
                                color: req.isEmergency ? AppColors.error : AppColors.textLight,
                              )),
                              DataCell(_buildStatusChip(req.status)),
                              DataCell(
                                TextButton.icon(
                                  onPressed: () => _showRequestJourney(context, req),
                                  icon: const Icon(Icons.analytics_outlined, size: 16),
                                  label: const Text('Journey', style: TextStyle(fontSize: 12)),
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

  void _showRequestJourney(BuildContext context, BloodRequest request) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Fulfillment Journey • ${request.id}', style: Theme.of(context).textTheme.titleLarge),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Hospital: ${request.hospitalName} | Group: ${request.bloodGroup.label} | Units: ${request.units}',
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                const Divider(height: 32),
                Expanded(
                  child: AppTimeline(
                    steps: [
                      AppTimelineStep(title: 'Request Created', subtitle: 'Hospital submitted blood requirement', isCompleted: true),
                      AppTimelineStep(title: 'Network Search', subtitle: 'Querying nearby blood banks for inventory match', isCompleted: request.status.index >= RequestStatus.searching.index),
                      AppTimelineStep(title: 'Stock Identified', subtitle: 'Matching stock located at Central Blood Bank', isCompleted: request.status.index >= RequestStatus.available.index),
                      AppTimelineStep(title: 'Units Reserved', subtitle: '2 units successfully reserved for patient', isCompleted: request.status.index >= RequestStatus.reserved.index, isCurrent: request.status == RequestStatus.reserved),
                      AppTimelineStep(title: 'Preparation', subtitle: 'Blood bank cross-matching and packaging', isCompleted: request.status.index >= RequestStatus.collected.index, isCurrent: request.status == RequestStatus.collected),
                      AppTimelineStep(title: 'Ready for Pickup', subtitle: 'Packed and awaiting delivery partner assignment', isCompleted: request.status.index >= RequestStatus.dispatched.index, isCurrent: request.status == RequestStatus.dispatched),
                      AppTimelineStep(title: 'In Transit', subtitle: 'Partner 01 (DEL-1024) en route to destination', isCompleted: request.status.index >= RequestStatus.delivered.index),
                      AppTimelineStep(title: 'Completed', subtitle: 'Verified and accepted at Sunrise Hospital', isCompleted: request.status.index >= RequestStatus.delivered.index),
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
}
