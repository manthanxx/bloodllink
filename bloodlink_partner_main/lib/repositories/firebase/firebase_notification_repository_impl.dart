import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/notification_model.dart';
import '../interfaces/notification_repository.dart';

class FirebaseNotificationRepositoryImpl implements NotificationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<List<NotificationModel>> getNotifications(String partnerId) async {
    final snapshot = await _firestore
        .collection('notifications')
        .where('recipientId', isEqualTo: partnerId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => _mapToNotification(doc.data(), doc.id)).toList();
  }

  @override
  Stream<List<NotificationModel>> getNotificationsStream(String partnerId) {
    return _firestore
        .collection('notifications')
        .where('recipientId', isEqualTo: partnerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => _mapToNotification(doc.data(), doc.id)).toList());
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await _firestore.collection('notifications').doc(notificationId).update({
      'isRead': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  NotificationModel _mapToNotification(Map<String, dynamic> data, String id) {
    return NotificationModel(
      id: id,
      title: data['title'] ?? '',
      message: data['body'] ?? data['message'] ?? '',
      timestamp: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: data['isRead'] ?? false,
      type: _mapType(data['type']),
      deliveryId: data['deliveryId'] ?? data['requestId'],
    );
  }

  NotificationType _mapType(String? type) {
    switch (type) {
      case 'newRequest': return NotificationType.newRequest;
      case 'deliveryUpdate': return NotificationType.deliveryUpdate;
      case 'emergency': return NotificationType.emergency;
      case 'system': 
      default: return NotificationType.system;
    }
  }
}
