import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/partner_service.dart';
import '../../services/blood_request_service.dart';
import '../../models/blood_request_model.dart';
import '../../widgets/stat_card.dart';

class HospitalDashboardScreen extends StatefulWidget {
  const HospitalDashboardScreen({super.key});

  @override
  State<HospitalDashboardScreen> createState() => _HospitalDashboardScreenState();
}

class _HospitalDashboardScreenState extends State<HospitalDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final partnerService = Provider.of<PartnerService>(context, listen: false);
    final bloodRequestService = Provider.of<BloodRequestService>(context, listen: false);
    
    final partnerId = partnerService.currentPartner?.id ?? "";
    
    if (partnerId.isNotEmpty) {
      await partnerService.loadProfile(partnerId);
      bloodRequestService.startListening(partnerId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer2<PartnerService, BloodRequestService>(
        builder: (context, partnerService, bloodRequestService, child) {
          final partner = partnerService.currentPartner;
          final requests = bloodRequestService.requests;

          if (partner == null || partnerService.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: _loadData,
            child: CustomScrollView(
              slivers: [
                _buildAppBar(partner),
                SliverPadding(
                  padding: AppSpacing.allM,
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildEmergencySection(context, requests),
                      AppSpacing.heightL,
                      _buildStatsSection(requests),
                      AppSpacing.heightL,
                      _buildQuickActions(context),
                      AppSpacing.heightL,
                      _buildPartnerNetworkSection(context),
                      AppSpacing.heightL,
                      _buildActiveRequestsHeader(context),
                      AppSpacing.heightM,
                      _buildActiveRequestsList(context, requests),
                      AppSpacing.heightL,
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/hospital/create-request'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('CREATE REQUEST', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildAppBar(dynamic partner) {
    final hospitalName = partner.hospitalInfo?.hospitalName ?? "Hospital";
    return SliverAppBar(
      expandedHeight: 140.0,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: AppColors.cardBackground,
      flexibleSpace: FlexibleSpaceBar(
        background: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.m, 60, AppSpacing.m, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Good Morning,",
                          style: AppTextStyles.caption,
                        ),
                        Text(
                          hospitalName,
                          style: AppTextStyles.headline3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.verified, color: Colors.blue, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              "VERIFIED HOSPITAL",
                              style: AppTextStyles.caption.copyWith(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const CircleAvatar(
                    radius: 25,
                    backgroundColor: AppColors.backgroundLight,
                    child: Icon(Icons.local_hospital, color: AppColors.primary, size: 30),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencySection(BuildContext context, List<BloodRequestModel> requests) {
    final emergencyCount = requests
        .where((r) => r.priority == "Emergency" && r.status != BloodRequestStatus.completed && r.status != BloodRequestStatus.cancelled)
        .length;

    if (emergencyCount == 0) return const SizedBox.shrink();

    return Container(
      padding: AppSpacing.allM,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.cardRadius),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.primary, size: 32),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$emergencyCount Emergency Requests",
                  style: AppTextStyles.subtitle1.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Critical blood requirement",
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.go('/requests?priority=emergency'),
            child: const Text("VIEW", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(List<BloodRequestModel> requests) {
    final pending = requests.where((r) => r.status == BloodRequestStatus.requested || r.status == BloodRequestStatus.processing).length;
    final inTransit = requests.where((r) => r.status == BloodRequestStatus.delivering).length;
    final completed = requests.where((r) => r.status == BloodRequestStatus.completed).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Today's Overview", style: AppTextStyles.subtitle1),
        AppSpacing.heightM,
        Row(
          children: [
            Expanded(
              child: StatCard(
                title: "Pending",
                value: pending.toString().padLeft(2, '0'),
                icon: Icons.hourglass_empty,
                iconColor: Colors.orange,
              ),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: StatCard(
                title: "In Transit",
                value: inTransit.toString().padLeft(2, '0'),
                icon: Icons.local_shipping_outlined,
                iconColor: Colors.blue,
              ),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: StatCard(
                title: "Completed",
                value: completed.toString().padLeft(2, '0'),
                icon: Icons.check_circle_outline,
                iconColor: Colors.green,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Quick Actions", style: AppTextStyles.subtitle1),
        AppSpacing.heightM,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _QuickActionItem(
              icon: Icons.add_chart,
              label: "New Request",
              onTap: () => context.push('/hospital/create-request'),
            ),
            _QuickActionItem(
              icon: Icons.track_changes,
              label: "Track",
              onTap: () => context.go('/tracking'),
            ),
            _QuickActionItem(
              icon: Icons.inventory_2_outlined,
              label: "Inventory",
              onTap: () {},
            ),
            _QuickActionItem(
              icon: Icons.settings_outlined,
              label: "Settings",
              onTap: () => context.push('/settings'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPartnerNetworkSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Partner Network", style: AppTextStyles.subtitle1),
            TextButton(
              onPressed: () => context.push('/partner-hospitals'),
              child: const Text("View All"),
            ),
          ],
        ),
        AppSpacing.heightS,
        Container(
          padding: AppSpacing.allM,
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue.withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              const Icon(Icons.hub_outlined, color: Colors.blue),
              const SizedBox(width: AppSpacing.m),
              const Expanded(
                child: Text(
                  "Connect with verified blood banks and hospitals in the network.",
                  style: TextStyle(fontSize: 12),
                ),
              ),
              const Icon(Icons.chevron_right, size: 16, color: Colors.blue),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActiveRequestsHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("Active Requests", style: AppTextStyles.subtitle1),
        TextButton(
          onPressed: () => context.go('/requests'),
          child: const Text("View All"),
        ),
      ],
    );
  }

  Widget _buildActiveRequestsList(BuildContext context, List<BloodRequestModel> requests) {
    final activeRequests = requests.where((r) => r.status != BloodRequestStatus.completed && r.status != BloodRequestStatus.cancelled).take(5).toList();
    
    if (activeRequests.isEmpty) {
      return Container(
        padding: AppSpacing.allL,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppRadius.cardRadius),
          border: Border.all(color: AppColors.divider),
        ),
        child: const Center(child: Text("No active requests")),
      );
    }

    return Column(
      children: activeRequests.map((request) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s),
          child: _RequestListItem(
            id: request.id.length > 6 ? request.id.substring(request.id.length - 6) : request.id,
            bloodType: request.bloodGroup,
            units: request.units,
            status: request.status.name.toUpperCase(),
            priority: request.priority,
            time: "Requested ${DateTime.now().difference(request.createdAt).inMinutes}m ago",
            onTap: () => context.push('/hospital/request-details/${request.id}'),
          ),
        );
      }).toList(),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.s),
          Text(label, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _RequestListItem extends StatelessWidget {
  final String id;
  final String bloodType;
  final String units;
  final String status;
  final String priority;
  final String time;
  final VoidCallback? onTap;

  const _RequestListItem({
    required this.id,
    required this.bloodType,
    required this.units,
    required this.status,
    required this.priority,
    required this.time,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: AppSpacing.allM,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                bloodType,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
            AppSpacing.widthM,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Request #$id", style: AppTextStyles.bodyText1.copyWith(fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: priority == "Emergency" ? Colors.red.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          priority.toUpperCase(),
                          style: TextStyle(
                            color: priority == "Emergency" ? Colors.red : Colors.orange,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text("$units Units • $time", style: AppTextStyles.caption),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: status == "IN TRANSIT" ? Colors.blue : Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        status,
                        style: AppTextStyles.caption.copyWith(
                          fontWeight: FontWeight.bold,
                          color: status == "IN TRANSIT" ? Colors.blue : Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
