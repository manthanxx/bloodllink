import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/notification_service.dart';
import '../../models/notification_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_spacing.dart';
import '../../widgets/emergency_badge.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationService>().fetchNotifications('partner_1');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () {
              // Mark all as read functionality could be here
            },
            child: const Text('Mark all as read'),
          ),
        ],
      ),
      body: Consumer<NotificationService>(
        builder: (context, service, child) {
          if (service.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (service.notifications.isEmpty) {
            return _buildEmptyState();
          }

          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          
          final todayNotifications = service.notifications
              .where((n) => n.timestamp.isAfter(today))
              .toList();
          final earlierNotifications = service.notifications
              .where((n) => n.timestamp.isBefore(today))
              .toList();

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
            children: [
              if (todayNotifications.isNotEmpty) ...[
                _buildSectionHeader('Today'),
                ...todayNotifications.map((n) => _buildNotificationItem(context, service, n)),
              ],
              if (earlierNotifications.isNotEmpty) ...[
                _buildSectionHeader('Earlier'),
                ...earlierNotifications.map((n) => _buildNotificationItem(context, service, n)),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.m, AppSpacing.m, AppSpacing.s),
      child: Text(
        title,
        style: AppTextStyles.headline3.copyWith(color: AppColors.textSecondary),
      ),
    );
  }

  Widget _buildNotificationItem(BuildContext context, NotificationService service, NotificationModel notification) {
    final bool isEmergency = notification.type == NotificationType.emergency;
    
    return InkWell(
      onTap: () {
        if (!notification.isRead) {
          service.markAsRead(notification.id);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: notification.isRead ? Colors.transparent : AppColors.primary.withValues(alpha: 0.05),
          border: const Border(
            bottom: BorderSide(color: AppColors.divider, width: 0.5),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildNotificationIcon(notification.type),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: AppTextStyles.bodyText1.copyWith(
                            fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        DateFormat('hh:mm a').format(notification.timestamp),
                        style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.message,
                    style: AppTextStyles.bodyText2.copyWith(color: AppColors.textSecondary),
                  ),
                  if (isEmergency) ...[
                    const SizedBox(height: 8),
                    const EmergencyBadge(label: 'URGENT'),
                  ],
                ],
              ),
            ),
            if (!notification.isRead)
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 6, left: 8),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationIcon(NotificationType type) {
    IconData iconData;
    Color color;

    switch (type) {
      case NotificationType.newRequest:
        iconData = Icons.add_alert;
        color = AppColors.primary;
        break;
      case NotificationType.deliveryUpdate:
        iconData = Icons.local_shipping;
        color = Colors.blue;
        break;
      case NotificationType.emergency:
        iconData = Icons.warning;
        color = AppColors.primary;
        break;
      case NotificationType.system:
        iconData = Icons.info;
        color = Colors.orange;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(iconData, color: color, size: 20),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none, size: 80, color: AppColors.divider),
          const SizedBox(height: AppSpacing.m),
          Text(
            'No notifications yet',
            style: AppTextStyles.headline2.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s),
          const Text(
            'We will notify you when something important happens.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
