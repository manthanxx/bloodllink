import 'package:flutter/foundation.dart';

enum NotificationType {
  newRequest,
  deliveryUpdate,
  system,
  emergency,
}

@immutable
class NotificationModel {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final NotificationType type;
  final bool isRead;
  final String? deliveryId;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.type,
    this.isRead = false,
    this.deliveryId,
  });

  NotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    DateTime? timestamp,
    NotificationType? type,
    bool? isRead,
    String? deliveryId,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      deliveryId: deliveryId ?? this.deliveryId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          message == other.message &&
          timestamp == other.timestamp &&
          type == other.type &&
          isRead == other.isRead &&
          deliveryId == other.deliveryId);

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      message.hashCode ^
      timestamp.hashCode ^
      type.hashCode ^
      isRead.hashCode ^
      deliveryId.hashCode;

  @override
  String toString() {
    return 'NotificationModel{'
        ' id: $id,'
        ' title: $title,'
        ' message: $message,'
        ' timestamp: $timestamp,'
        ' type: $type,'
        ' isRead: $isRead,'
        ' deliveryId: $deliveryId,'
        ' }';
  }
}
