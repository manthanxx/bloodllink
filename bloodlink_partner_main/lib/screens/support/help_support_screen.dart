import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../widgets/app_button.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Help & Support'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildEmergencySection(context),
            const SizedBox(height: AppSpacing.l),
            _buildFAQSection(),
            const SizedBox(height: AppSpacing.l),
            _buildContactSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencySection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.warning, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                'Emergency Support',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'In case of an accident or emergency during delivery, use this button for immediate assistance.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          AppButton(
            text: 'Call Emergency Support',
            icon: Icons.phone_in_talk,
            onPressed: () {
              // Simulate emergency call
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Connecting to Emergency Support...'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFAQSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Frequently Asked Questions', style: AppTextStyles.headline2),
        const SizedBox(height: AppSpacing.m),
        _buildFAQItem(
          'How do I accept a delivery?',
          'New delivery requests will appear in your "Requests" tab. Tap on a request to see details and then swipe "Accept" to begin.',
        ),
        _buildFAQItem(
          'What if the hospital is closed?',
          'If you encounter issues at the pickup or destination, use the "Report Problem" button on the active delivery screen or contact support.',
        ),
        _buildFAQItem(
          'How is my payment calculated?',
          'Payments are calculated based on distance, time, and delivery priority. You can see your earnings in the earnings tab.',
        ),
        _buildFAQItem(
          'How do I update my vehicle info?',
          'Go to Profile > Vehicle Details to update your information. Changes may require re-verification.',
        ),
      ],
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ExpansionTile(
        title: Text(question, style: AppTextStyles.bodyText1.copyWith(fontWeight: FontWeight.bold)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(answer, style: AppTextStyles.bodyText2),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Contact Us', style: AppTextStyles.headline2),
        const SizedBox(height: AppSpacing.m),
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.chat_bubble_outline, color: AppColors.primary),
                title: const Text('Chat with Support'),
                subtitle: const Text('Typical response time: 5 mins'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.report_problem_outlined, color: AppColors.primary),
                title: const Text('Report a Problem'),
                subtitle: const Text('Issues with app or delivery'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.email_outlined, color: AppColors.primary),
                title: const Text('Email Support'),
                subtitle: const Text('support@bloodlink.com'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }
}
