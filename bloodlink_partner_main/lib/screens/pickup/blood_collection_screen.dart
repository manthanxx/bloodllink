import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../services/delivery_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/qr_scanner_widget.dart';
import '../../services/partner_service.dart';

class BloodCollectionScreen extends StatefulWidget {
  final String id;
  const BloodCollectionScreen({super.key, required this.id});

  @override
  State<BloodCollectionScreen> createState() => _BloodCollectionScreenState();
}

class _BloodCollectionScreenState extends State<BloodCollectionScreen> {
  bool _isCollecting = false;

  void _handleCollection(DeliveryService service, String deliveryId) async {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => QRScannerWidget(
          title: 'Scan Pickup QR',
          onScan: (token) async {
            Navigator.pop(context); // Close scanner
            _performVerification(service, deliveryId, token);
          },
        ),
      ),
    );
  }

  void _performVerification(DeliveryService service, String deliveryId, String token) async {
    setState(() {
      _isCollecting = true;
    });

    try {
      final partnerId = context.read<PartnerService>().currentPartner?.id ?? '';
      await service.verifyPickup(deliveryId, partnerId, token);

      if (mounted) {
        context.pushReplacement('/delivery-active/$deliveryId');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCollecting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Verification Failed: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blood Collection'),
      ),
      body: Consumer<DeliveryService>(
        builder: (context, service, child) {
          final delivery = service.activeDelivery;

          if (delivery == null || delivery.id != widget.id) {
            return const Center(child: CircularProgressIndicator());
          }

          return Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BLOOD COLLECTION',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Pickup Facility',
                  style: AppTextStyles.headline3,
                ),
                const SizedBox(height: AppSpacing.s),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.local_hospital, color: AppColors.primary),
                      const SizedBox(width: AppSpacing.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              delivery.pickupLocation.name,
                              style: AppTextStyles.subtitle1.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Row(
                              children: [
                                const Icon(Icons.verified, color: Colors.blue, size: 14),
                                const SizedBox(width: 4),
                                Text(
                                  'Verified Blood Link Partner',
                                  style: AppTextStyles.caption.copyWith(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.heightL,
                const Text(
                  'Component Details',
                  style: AppTextStyles.subtitle1,
                ),
                AppSpacing.heightM,
                _buildDetailTile(Icons.bloodtype, 'Blood Group', delivery.bloodGroup),
                _buildDetailTile(Icons.layers, 'Component', delivery.component),
                _buildDetailTile(Icons.scale, 'Quantity', '${delivery.quantity} Units'),
                const Spacer(),
                if (_isCollecting)
                  Center(
                    child: Column(
                      children: [
                        const CircularProgressIndicator(color: AppColors.primary),
                        AppSpacing.heightM,
                        Text('Recording collection...', style: AppTextStyles.bodyText2),
                      ],
                    ),
                  )
                else
                  Column(
                    children: [
                      Container(
                        padding: AppSpacing.allM,
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, color: Colors.orange),
                            const SizedBox(width: AppSpacing.m),
                            Expanded(
                              child: Text(
                                "Have you received the correct blood unit from the authorized facility?",
                                style: AppTextStyles.caption.copyWith(color: Colors.black87),
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.heightL,
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.m),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _handleCollection(service, delivery.id),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Confirm Collection'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                AppSpacing.heightL,
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          AppSpacing.widthM,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.caption),
              Text(value, style: AppTextStyles.bodyText1.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
