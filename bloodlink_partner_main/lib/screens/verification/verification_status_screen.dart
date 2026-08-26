import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../widgets/app_button.dart';
import '../../models/partner_model.dart';

class VerificationStatusScreen extends StatefulWidget {
  const VerificationStatusScreen({super.key});

  @override
  State<VerificationStatusScreen> createState() => _VerificationStatusScreenState();
}

class _VerificationStatusScreenState extends State<VerificationStatusScreen> {
  VerificationStatus _status = VerificationStatus.pending;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verification'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: AppSpacing.allL,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildStatusIcon(),
            AppSpacing.heightL,
            _buildStatusText(),
            const Spacer(),
            if (_status == VerificationStatus.verified)
              AppButton(
                text: 'CONTINUE TO DASHBOARD',
                onPressed: () => context.go('/home'),
              ),
            if (_status == VerificationStatus.rejected)
              AppButton(
                text: 'RE-SUBMIT DOCUMENTS',
                type: AppButtonType.outlined,
                onPressed: () => context.pop(),
              ),
            AppSpacing.heightL,
            // Dev Toggle
            Container(
              padding: AppSpacing.allS,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  const Text('DEV TOOLS: Switch State', style: AppTextStyles.overline),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(
                        onPressed: () => setState(() => _status = VerificationStatus.pending),
                        child: const Text('Pending'),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _status = VerificationStatus.verified),
                        child: const Text('Verified'),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _status = VerificationStatus.rejected),
                        child: const Text('Rejected'),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _status = VerificationStatus.suspended),
                        child: const Text('Suspended'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIcon() {
    IconData icon;
    Color color;

    switch (_status) {
      case VerificationStatus.pending:
        icon = Icons.hourglass_empty_rounded;
        color = AppColors.statusPending;
        break;
      case VerificationStatus.verified:
        icon = Icons.check_circle_outline_rounded;
        color = AppColors.statusVerified;
        break;
      case VerificationStatus.rejected:
        icon = Icons.error_outline_rounded;
        color = AppColors.statusRejected;
        break;
      case VerificationStatus.suspended:
        icon = Icons.block_flipped;
        color = Colors.red;
        break;
    }

    return Icon(icon, size: 100, color: color);
  }

  Widget _buildStatusText() {
    String title;
    String description;

    switch (_status) {
      case VerificationStatus.pending:
        title = 'Verification in Progress';
        description = 'We are reviewing your profile and documents. This usually takes 24-48 hours.';
        break;
      case VerificationStatus.verified:
        title = 'Profile Verified!';
        description = 'Congratulations! You are now a certified Blood Link Partner. You can start accepting delivery requests.';
        break;
      case VerificationStatus.rejected:
        title = 'Verification Failed';
        description = 'We couldn\'t verify your profile. Please check your documents and try again.';
        break;
      case VerificationStatus.suspended:
        title = 'Account Suspended';
        description = 'Your account has been suspended by the administrator. Please contact support for more details.';
        break;
    }

    return Column(
      children: [
        Text(title, style: AppTextStyles.headline2, textAlign: TextAlign.center),
        AppSpacing.heightS,
        Text(description, style: AppTextStyles.bodyText1, textAlign: TextAlign.center),
      ],
    );
  }
}
