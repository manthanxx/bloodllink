import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../services/delivery_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/qr_scanner_widget.dart';
import '../../services/partner_service.dart';

class DeliveryCompletionScreen extends StatefulWidget {
  final String id;
  const DeliveryCompletionScreen({super.key, required this.id});

  @override
  State<DeliveryCompletionScreen> createState() => _DeliveryCompletionScreenState();
}

class _DeliveryCompletionScreenState extends State<DeliveryCompletionScreen> {
  bool _isProcessing = false;
  bool _isDelivered = false;

  void _handleHandover(DeliveryService service) async {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => QRScannerWidget(
          title: 'Scan Delivery QR',
          onScan: (token) async {
            Navigator.pop(context); // Close scanner
            _performDeliveryVerification(service, token);
          },
        ),
      ),
    );
  }

  void _performDeliveryVerification(DeliveryService service, String token) async {
    setState(() {
      _isProcessing = true;
    });

    try {
      final partnerId = context.read<PartnerService>().currentPartner?.id ?? '';
      await service.verifyDelivery(widget.id, partnerId, token);

      if (mounted) {
        setState(() {
          _isProcessing = false;
          _isDelivered = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Delivery Verification Failed: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _isDelivered ? null : AppBar(title: const Text('Confirm Handover')),
      body: SafeArea(
        child: Consumer<DeliveryService>(
          builder: (context, service, child) {
            if (_isDelivered) {
              return _buildSuccessState(context);
            }

            return _buildConfirmationState(context, service);
          },
        ),
      ),
    );
  }

  Widget _buildConfirmationState(BuildContext context, DeliveryService service) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.handshake_outlined, size: 80, color: AppColors.primary),
          AppSpacing.heightL,
          const Text(
            'Confirm Handover',
            style: AppTextStyles.headline3,
          ),
          AppSpacing.heightM,
          const Text(
            'Confirm that the blood has been handed over to the authorized recipient.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyText1,
          ),
          const Spacer(),
          if (_isProcessing)
            const CircularProgressIndicator()
          else
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => _handleHandover(service),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Confirm Handover'),
              ),
            ),
          AppSpacing.heightL,
        ],
      ),
    );
  }

  Widget _buildSuccessState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 100,
            color: AppColors.success,
          ),
          AppSpacing.heightL,
          const Text(
            'Delivery Completed',
            style: AppTextStyles.headline2,
            textAlign: TextAlign.center,
          ),
          AppSpacing.heightM,
          const Text(
            'Thank you for helping save a life. The blood component has been successfully delivered.',
            style: AppTextStyles.bodyText2,
            textAlign: TextAlign.center,
          ),
          AppSpacing.heightL,
          const Divider(),
          AppSpacing.heightL,
          const Text('Delivery Summary', style: AppTextStyles.subtitle1),
          AppSpacing.heightM,
          _buildSummaryRow('Delivery ID', widget.id),
          _buildSummaryRow('Time Completed', 'Just now'),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Back to Dashboard'),
            ),
          ),
          AppSpacing.heightM,
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => context.go('/history'),
              child: const Text('View Delivery History'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyText2),
          Text(value, style: AppTextStyles.bodyText1.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
