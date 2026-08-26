import '../../models/notification_model.dart';

abstract class NotificationRepository {
  Future<List<NotificationModel>> getNotifications(String partnerId);
  Stream<List<NotificationModel>> getNotificationsStream(String partnerId);
  Future<void> markAsRead(String notificationId);
}
