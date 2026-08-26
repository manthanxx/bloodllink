import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

class RequestTrackingScreen extends StatelessWidget {
  const RequestTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Request'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.allL,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRequestHeader(),
            AppSpacing.heightL,
            const Text('Status Timeline', style: AppTextStyles.subtitle1),
            AppSpacing.heightM,
            _buildTimeline(),
            AppSpacing.heightL,
            _buildDeliveryPartnerInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestHeader() {
    return Container(
      padding: AppSpacing.allM,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Request #BL1024", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  Text("O+ | Whole Blood | 2 Units", style: AppTextStyles.caption),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text("EMERGENCY", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 10)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    return Column(
      children: [
        _buildTimelineTile(
          title: "Request Created",
          subtitle: "10:30 AM, Today",
          isCompleted: true,
          isCurrent: false,
        ),
        _buildTimelineTile(
          title: "Blood Found",
          subtitle: "10:35 AM, Today at LifeLine Blood Centre",
          isCompleted: true,
          isCurrent: false,
        ),
        _buildTimelineTile(
          title: "Partner Assigned",
          subtitle: "10:40 AM, Delivery Partner: Rajesh Kumar",
          isCompleted: true,
          isCurrent: false,
        ),
        _buildTimelineTile(
          title: "Dispatched",
          subtitle: "10:45 AM, Partner picked up the units",
          isCompleted: true,
          isCurrent: false,
        ),
        _buildTimelineTile(
          title: "In Transit",
          subtitle: "Partner is 3.2 km away",
          isCompleted: false,
          isCurrent: true,
          showTracking: true,
        ),
        _buildTimelineTile(
          title: "Delivered",
          subtitle: "Pending arrival",
          isCompleted: false,
          isCurrent: false,
          isLast: true,
        ),
      ],
    );
  }

  Widget _buildTimelineTile({
    required String title,
    required String subtitle,
    required bool isCompleted,
    required bool isCurrent,
    bool isLast = false,
    bool showTracking = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted ? Colors.green : (isCurrent ? Colors.blue : Colors.grey.shade300),
                ),
                child: isCompleted ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isCompleted ? Colors.green : Colors.grey.shade300,
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyText1.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isCurrent ? Colors.blue : (isCompleted ? Colors.black87 : Colors.grey),
                  ),
                ),
                Text(subtitle, style: AppTextStyles.caption),
                if (showTracking) ...[
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.map_outlined, size: 16),
                    label: const Text("View on Map"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      minimumSize: const Size(0, 30),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryPartnerInfo() {
    return Container(
      padding: AppSpacing.allM,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.backgroundLight,
            child: Icon(Icons.person, color: AppColors.primary),
          ),
          AppSpacing.widthM,
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Rajesh Kumar", style: AppTextStyles.bodyText1),
                Text("Delivery Partner • Bike (GJ01 AB 1234)", style: AppTextStyles.caption),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.phone, color: Colors.green),
          ),
        ],
      ),
    );
  }
}
