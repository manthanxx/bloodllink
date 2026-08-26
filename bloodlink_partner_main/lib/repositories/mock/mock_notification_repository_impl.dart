import '../../core/utils/app_utils.dart';
import '../../models/notification_model.dart';
import '../interfaces/notification_repository.dart';

class MockNotificationRepositoryImpl implements NotificationRepository {
  final List<NotificationModel> _mockNotifications = [
    NotificationModel(
      id: "NOTIF-001",
      title: "Emergency Request",
      message: "New emergency delivery assigned for O+ blood.",
      timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
      type: NotificationType.emergency,
    ),
    NotificationModel(
      id: "NOTIF-002",
      title: "Collection Confirmed",
      message: "Blood collection for REQ-001 has been confirmed.",
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      type: NotificationType.deliveryUpdate,
      isRead: true,
    ),
  ];

  @override
  Future<List<NotificationModel>> getNotifications(String partnerId) async {
    await AppUtils.mockDelay();
    return _mockNotifications;
  }

  @override
  Stream<List<NotificationModel>> getNotificationsStream(String partnerId) {
    return Stream.value(_mockNotifications);
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await AppUtils.mockDelay();
    final index = _mockNotifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _mockNotifications[index] = _mockNotifications[index].copyWith(isRead: true);
    }
  }
}
