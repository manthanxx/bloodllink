import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../services/partner_service.dart';
import '../../services/partner_facility_service.dart';
import '../../models/partner_facility_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

class PartnerFacilityDetailsScreen extends StatelessWidget {
  final String id;
  const PartnerFacilityDetailsScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final facilityService = Provider.of<PartnerFacilityService>(context, listen: false);

    return FutureBuilder<PartnerFacilityModel?>(
      future: facilityService.getFacility(id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.primary)));
        }

        final facility = snapshot.data;
        if (facility == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Facility Details')),
            body: const Center(child: Text('Facility not found')),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.backgroundLight,
          appBar: AppBar(
            title: Text(facility.name),
            backgroundColor: Colors.white,
            foregroundColor: AppColors.textPrimary,
            elevation: 0,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              facility.type == 'Hospital' ? Icons.local_hospital : Icons.bloodtype,
                              color: AppColors.primary,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.m),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(facility.name, style: AppTextStyles.headline3),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.verified, color: Colors.blue, size: 14),
                                    const SizedBox(width: 4),
                                    Text('Verified Blood Link Partner', style: AppTextStyles.caption.copyWith(color: Colors.blue, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: AppSpacing.l),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 18, color: AppColors.textSecondary),
                          const SizedBox(width: AppSpacing.s),
                          Expanded(
                            child: Text('${facility.address}, ${facility.city}', style: AppTextStyles.bodyText2),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s),
                      Row(
                        children: [
                          const Icon(Icons.phone_outlined, size: 18, color: AppColors.textSecondary),
                          const SizedBox(width: AppSpacing.s),
                          Text(facility.phone, style: AppTextStyles.bodyText2),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.l),
                const Text('About Facility', style: AppTextStyles.subtitle1),
                const SizedBox(height: AppSpacing.s),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    facility.description,
                    style: AppTextStyles.bodyText2.copyWith(color: AppColors.textSecondary, height: 1.5),
                  ),
                ),
                const SizedBox(height: AppSpacing.l),
                const Text('Available Services & Facilities', style: AppTextStyles.subtitle1),
                const SizedBox(height: AppSpacing.s),
                Wrap(
                  spacing: AppSpacing.s,
                  runSpacing: AppSpacing.s,
                  children: facility.services.map((service) {
                    return Chip(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: AppColors.divider),
                      ),
                      label: Text(service, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold)),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
          bottomSheet: Consumer<PartnerService>(
            builder: (context, partnerService, child) {
              final isHospital = partnerService.isHospitalPartner;

              return Container(
                padding: const EdgeInsets.all(AppSpacing.m),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2)),
                  ],
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Contacting facility dispatch desk...')),
                            );
                          },
                          icon: const Icon(Icons.phone, color: AppColors.primary),
                          label: Text(isHospital ? 'Contact Partner' : 'Contact Desk'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.m),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            if (isHospital) {
                              context.push('/hospital/create-request');
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Opening routing to facility...')),
                              );
                            }
                          },
                          icon: Icon(isHospital ? Icons.add_circle_outline : Icons.navigation, color: Colors.white),
                          label: Text(isHospital ? 'Request Blood' : 'Navigate'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
