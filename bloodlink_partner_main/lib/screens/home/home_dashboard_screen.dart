import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:bloodlink_partner_1/core/theme/app_colors.dart';
import 'package:bloodlink_partner_1/core/theme/app_spacing.dart';
import 'package:bloodlink_partner_1/core/theme/app_radius.dart';
import 'package:bloodlink_partner_1/core/theme/app_text_styles.dart';
import 'package:bloodlink_partner_1/services/delivery_service.dart';
import 'package:bloodlink_partner_1/services/partner_service.dart';
import 'package:bloodlink_partner_1/widgets/delivery_card.dart';
import 'package:bloodlink_partner_1/widgets/stat_card.dart';
import 'package:bloodlink_partner_1/models/partner_model.dart';
import 'package:bloodlink_partner_1/models/delivery_model.dart';
import 'package:bloodlink_partner_1/services/partner_facility_service.dart';
import 'package:bloodlink_partner_1/services/notification_service.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final partnerService = Provider.of<PartnerService>(context, listen: false);
    final deliveryService = Provider.of<DeliveryService>(context, listen: false);
    final facilityService = Provider.of<PartnerFacilityService>(context, listen: false);
    final notificationService = Provider.of<NotificationService>(context, listen: false);
    
    // In a real app, you'd get the partner ID from auth service
    final partnerId = partnerService.currentPartner?.id ?? "P-001"; 
    
    if (partnerService.currentPartner != null) {
      deliveryService.startListening(partnerService.currentPartner!.id);
      notificationService.startListening(partnerService.currentPartner!.id);
    }
    
    await Future.wait([
      if (partnerService.currentPartner == null) partnerService.loadProfile(partnerId),
      deliveryService.fetchRequests(),
      deliveryService.fetchActiveDelivery(partnerId),
      facilityService.fetchFacilities(),
    ]);
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning";
    if (hour < 17) return "Good Afternoon";
    return "Good Evening";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer2<PartnerService, DeliveryService>(
        builder: (context, partnerService, deliveryService, child) {
          final partner = partnerService.currentPartner;
          
          if (partner == null || partnerService.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: _loadData,
            child: CustomScrollView(
              slivers: [
                _buildAppBar(partner, partnerService),
                SliverPadding(
                  padding: AppSpacing.allM,
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildEmergencyBanner(deliveryService),
                      AppSpacing.heightL,
                      _buildStatsSection(partner),
                      AppSpacing.heightL,
                      _buildActiveDeliverySection(deliveryService),
                      AppSpacing.heightL,
                      _buildPartnerNetworkSection(context),
                      AppSpacing.heightL,
                      _buildSectionHeader("Quick Actions"),
                      AppSpacing.heightM,
                      _buildQuickActions(context),
                      AppSpacing.heightL,
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAppBar(PartnerModel partner, PartnerService partnerService) {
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
                        Row(
                          children: [
                            Text(
                              "${_getGreeting()}, ${partner.fullName.split(' ')[0]} 👋",
                              style: AppTextStyles.headline3,
                            ),
                            const SizedBox(width: AppSpacing.s),
                            if (partner.verificationStatus == VerificationStatus.verified)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.verified, color: Colors.blue, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      "VERIFIED",
                                      style: AppTextStyles.caption.copyWith(
                                        color: Colors.blue,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: partner.availabilityStatus == AvailabilityStatus.online 
                                    ? AppColors.success 
                                    : (partner.availabilityStatus == AvailabilityStatus.busy ? Colors.orange : AppColors.textSecondary),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              partner.availabilityStatus.name.toUpperCase(),
                              style: AppTextStyles.caption.copyWith(
                                fontWeight: FontWeight.bold,
                                color: partner.availabilityStatus == AvailabilityStatus.online 
                                    ? AppColors.success 
                                    : (partner.availabilityStatus == AvailabilityStatus.busy ? Colors.orange : AppColors.textSecondary),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              partner.availabilityStatus == AvailabilityStatus.online 
                                  ? "• You're available for deliveries" 
                                  : (partner.availabilityStatus == AvailabilityStatus.busy 
                                      ? "• You're currently on a delivery" 
                                      : "• You're currently unavailable"),
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Transform.scale(
                    scale: 0.8,
                    child: Switch(
                      value: partner.availabilityStatus == AvailabilityStatus.online,
                      onChanged: (value) => partnerService.updateAvailabilityStatus(
                        value ? AvailabilityStatus.online : AvailabilityStatus.offline
                      ),
                      activeThumbColor: AppColors.success,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyBanner(DeliveryService deliveryService) {
    final emergencyCount = deliveryService.requests
        .where((r) => r.priority == DeliveryPriority.emergency)
        .length;

    if (emergencyCount == 0) return const SizedBox.shrink();

    return Container(
      padding: AppSpacing.allM,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.cardRadius),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 32),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$emergencyCount Emergency Requests",
                  style: AppTextStyles.subtitle1.copyWith(color: Colors.white),
                ),
                Text(
                  "Immediate action required",
                  style: AppTextStyles.caption.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.go('/requests'),
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: const Text("VIEW ALL"),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(PartnerModel partner) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("Your Statistics"),
        AppSpacing.heightM,
        Row(
          children: [
            Expanded(
              child: StatCard(
                title: "Today",
                value: "4", // Mock value
                icon: Icons.today,
                iconColor: Colors.blue,
              ),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: StatCard(
                title: "Completed",
                value: partner.completedDeliveries.toString(),
                icon: Icons.check_circle_outline,
                iconColor: AppColors.success,
              ),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: StatCard(
                title: "Total",
                value: partner.totalDeliveries.toString(),
                icon: Icons.bar_chart,
                iconColor: AppColors.accent,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActiveDeliverySection(DeliveryService deliveryService) {
    final activeDelivery = deliveryService.activeDelivery;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("Active Delivery"),
        AppSpacing.heightM,
        if (activeDelivery != null)
          DeliveryCard(
            delivery: activeDelivery,
            isActive: true,
            onTap: () => context.push('/delivery-active/${activeDelivery.id}'),
          )
        else
          Container(
            padding: AppSpacing.allL,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(AppRadius.cardRadius),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              children: [
                Icon(Icons.local_shipping_outlined, size: 48, color: AppColors.textSecondary.withValues(alpha: 0.3)),
                AppSpacing.heightM,
                Text(
                  "No active delivery",
                  style: AppTextStyles.subtitle2,
                ),
                Text(
                  "Check requests to start a new delivery",
                  style: AppTextStyles.caption,
                ),
                AppSpacing.heightM,
                OutlinedButton(
                  onPressed: () => context.go('/requests'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(150, 40),
                  ),
                  child: const Text("View Requests"),
                ),
              ],
            ),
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader("OUR PARTNER NETWORK"),
                Text(
                  "Verified hospitals and blood banks\nworking with Blood Link",
                  style: AppTextStyles.caption.copyWith(height: 1.2),
                ),
              ],
            ),
            TextButton(
              onPressed: () => context.push('/partner-hospitals'),
              child: const Text("View All Partners"),
            ),
          ],
        ),
        AppSpacing.heightM,
        Consumer<PartnerFacilityService>(
          builder: (context, facilityService, child) {
            final facilities = facilityService.facilities.take(3).toList();
            if (facilities.isEmpty && !facilityService.isLoading) {
              return Container(
                padding: AppSpacing.allM,
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(AppRadius.cardRadius),
                  border: Border.all(color: AppColors.divider),
                ),
                child: const Center(child: Text("No partner facilities available")),
              );
            }

            return Column(
              children: facilities.map((facility) {
                return Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.s),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(AppRadius.cardRadius),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: 8),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        facility.type == 'Hospital' ? Icons.local_hospital : Icons.bloodtype,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                    title: Text(
                      facility.name,
                      style: AppTextStyles.bodyText1.copyWith(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.verified, color: Colors.blue, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              "Blood Link Partner",
                              style: AppTextStyles.caption.copyWith(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "${facility.type} • 24×7 Emergency • ${facility.city}",
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                    onTap: () => context.push('/partner-facility/${facility.id}'),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTextStyles.subtitle1,
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildQuickActionButton(
          context,
          icon: Icons.history,
          label: "History",
          onTap: () => context.push('/history'),
        ),
        _buildQuickActionButton(
          context,
          icon: Icons.map_outlined,
          label: "Nearby",
          onTap: () => context.push('/map'),
        ),
        _buildQuickActionButton(
          context,
          icon: Icons.help_outline,
          label: "Support",
          onTap: () => context.push('/support'),
        ),
        _buildQuickActionButton(
          context,
          icon: Icons.settings_outlined,
          label: "Settings",
          onTap: () => context.push('/settings'),
        ),
      ],
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: AppSpacing.allM,
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
