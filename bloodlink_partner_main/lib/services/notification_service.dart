import 'dart:async';
import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../repositories/interfaces/notification_repository.dart';

class NotificationService extends ChangeNotifier {
  final NotificationRepository _repository;
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;

  StreamSubscription? _subscription;

  NotificationService(this._repository);

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;

  void startListening(String partnerId) {
    _subscription?.cancel();
    _subscription = _repository.getNotificationsStream(partnerId).listen((data) {
      _notifications = data;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> fetchNotifications(String partnerId) async {
    _isLoading = true;
    notifyListeners();

    _notifications = await _repository.getNotifications(partnerId);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> markAsRead(String notificationId) async {
    await _repository.markAsRead(notificationId);
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }
}
