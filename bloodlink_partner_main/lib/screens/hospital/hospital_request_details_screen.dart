import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_button.dart';
import 'package:go_router/go_router.dart';

class HospitalRequestDetailsScreen extends StatelessWidget {
  final String requestId;
  const HospitalRequestDetailsScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text('Request #$requestId'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.allM,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusHeader(),
            AppSpacing.heightL,
            const Text('Blood Requirement', style: AppTextStyles.subtitle1),
            AppSpacing.heightS,
            _buildBloodInfoCard(),
            AppSpacing.heightL,
            const Text('Fulfillment Status', style: AppTextStyles.subtitle1),
            AppSpacing.heightM,
            _buildTrackingTimeline(),
            AppSpacing.heightL,
            _buildPartnerInfo(context),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomActions(context),
    );
  }

  Widget _buildStatusHeader() {
    return Container(
      padding: AppSpacing.allM,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_shipping, color: Colors.white, size: 40),
          AppSpacing.widthM,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'IN TRANSIT',
                  style: AppTextStyles.subtitle1.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Partner is on the way to your hospital',
                  style: AppTextStyles.caption.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBloodInfoCard() {
    return Container(
      padding: AppSpacing.allM,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildInfoItem('Group', 'O+'),
          _buildVerticalDivider(),
          _buildInfoItem('Component', 'Whole Blood'),
          _buildVerticalDivider(),
          _buildInfoItem('Quantity', '2 Units'),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 4),
        Text(value, style: AppTextStyles.bodyText1.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(height: 30, width: 1, color: AppColors.divider);
  }

  Widget _buildTrackingTimeline() {
    return Column(
      children: [
        _buildTimelineStep("Request Submitted", "10:30 AM", true),
        _buildTimelineStep("Blood Source Found", "LifeLine Blood Bank", true),
        _buildTimelineStep("Partner Picked Up", "10:45 AM", true),
        _buildTimelineStep("In Transit", "Expected in 12 mins", false, isCurrent: true),
        _buildTimelineStep("Delivery", "Pending", false, isLast: true),
      ],
    );
  }

  Widget _buildTimelineStep(String title, String subtitle, bool isDone, {bool isCurrent = false, bool isLast = false}) {
    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDone ? Colors.green : (isCurrent ? Colors.blue : Colors.grey.shade300),
                ),
                child: isDone ? const Icon(Icons.check, size: 10, color: Colors.white) : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(width: 2, color: isDone ? Colors.green : Colors.grey.shade300),
                ),
            ],
          ),
          AppSpacing.widthM,
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyText2.copyWith(fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal, color: isCurrent ? Colors.blue : Colors.black87)),
                Text(subtitle, style: AppTextStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartnerInfo(BuildContext context) {
    return Container(
      padding: AppSpacing.allM,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Delivery Partner', style: AppTextStyles.caption),
          AppSpacing.heightS,
          Row(
            children: [
              const CircleAvatar(child: Icon(Icons.person)),
              AppSpacing.widthM,
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Rajesh Kumar', style: AppTextStyles.bodyText1),
                    Text('Bike • GJ01 AB 1234', style: AppTextStyles.caption),
                  ],
                ),
              ),
              IconButton(onPressed: () {}, icon: const Icon(Icons.phone, color: Colors.green)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: AppSpacing.allM,
        child: Row(
          children: [
            Expanded(
              child: AppButton(
                text: 'TRACK ON MAP',
                type: AppButtonType.outlined,
                onPressed: () => context.go('/tracking'),
              ),
            ),
            AppSpacing.widthM,
            Expanded(
              child: AppButton(
                text: 'CANCEL REQUEST',
                type: AppButtonType.outlined,
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
