import 'package:bloodlink/core/constants/app_constants.dart';
import 'package:bloodlink/models/notification_model.dart';
import 'package:bloodlink/services/firestore_service.dart';

class NotificationService {
  final FirestoreService _firestoreService;

  NotificationService(this._firestoreService);

  Stream<List<NotificationModel>> watchNotifications(String userId) {
    return _firestoreService.collectionStream(
      path: '${AppConstants.usersCollection}/$userId/notifications',
      queryBuilder: (query) => query.orderBy('createdAt', descending: true),
    ).map((snapshot) => snapshot.docs
        .map((doc) => NotificationModel.fromFirestore(doc))
        .toList());
  }

  Future<void> markAsRead(String userId, String notificationId) async {
    await _firestoreService.updateData(
      path: '${AppConstants.usersCollection}/$userId/notifications/$notificationId',
      data: {'isRead': true},
    );
  }

  Future<void> deleteNotification(String userId, String notificationId) async {
    await _firestoreService.deleteData(
      path: '${AppConstants.usersCollection}/$userId/notifications/$notificationId',
    );
  }
}
