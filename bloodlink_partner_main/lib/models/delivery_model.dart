import 'package:flutter/foundation.dart';
import 'location_model.dart';

enum DeliveryPriority {
  normal,
  urgent,
  emergency,
}

enum DeliveryStatus {
  requested,
  accepted,
  arrivingAtPickup,
  atPickup,
  collected,
  outForDelivery,
  arrivedAtDestination,
  delivered,
  cancelled,
}

@immutable
class DeliveryModel {
  final String id;
  final String bloodRequestId;
  final String hospitalId;
  final String bloodBankId;
  final String? assignedPartnerId;
  final String bloodGroup;
  final String component;
  final String quantity; // units
  final DeliveryPriority priority;
  final LocationModel pickupLocation;
  final LocationModel destinationLocation;
  final String distance;
  final String estimatedTime;
  final DeliveryStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? acceptedAt;
  final DateTime? pickedUpAt;
  final DateTime? deliveredAt;

  const DeliveryModel({
    required this.id,
    required this.bloodRequestId,
    required this.hospitalId,
    required this.bloodBankId,
    this.assignedPartnerId,
    required this.bloodGroup,
    required this.component,
    required this.quantity,
    required this.priority,
    required this.pickupLocation,
    required this.destinationLocation,
    required this.distance,
    required this.estimatedTime,
    this.status = DeliveryStatus.requested,
    required this.createdAt,
    this.updatedAt,
    this.acceptedAt,
    this.pickedUpAt,
    this.deliveredAt,
  });

  DeliveryModel copyWith({
    String? id,
    String? bloodRequestId,
    String? hospitalId,
    String? bloodBankId,
    String? assignedPartnerId,
    String? bloodGroup,
    String? component,
    String? quantity,
    DeliveryPriority? priority,
    LocationModel? pickupLocation,
    LocationModel? destinationLocation,
    String? distance,
    String? estimatedTime,
    DeliveryStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? acceptedAt,
    DateTime? pickedUpAt,
    DateTime? deliveredAt,
  }) {
    return DeliveryModel(
      id: id ?? this.id,
      bloodRequestId: bloodRequestId ?? this.bloodRequestId,
      hospitalId: hospitalId ?? this.hospitalId,
      bloodBankId: bloodBankId ?? this.bloodBankId,
      assignedPartnerId: assignedPartnerId ?? this.assignedPartnerId,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      component: component ?? this.component,
      quantity: quantity ?? this.quantity,
      priority: priority ?? this.priority,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      destinationLocation: destinationLocation ?? this.destinationLocation,
      distance: distance ?? this.distance,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      pickedUpAt: pickedUpAt ?? this.pickedUpAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeliveryModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          bloodRequestId == other.bloodRequestId &&
          hospitalId == other.hospitalId &&
          bloodBankId == other.bloodBankId &&
          assignedPartnerId == other.assignedPartnerId &&
          bloodGroup == other.bloodGroup &&
          component == other.component &&
          quantity == other.quantity &&
          priority == other.priority &&
          pickupLocation == other.pickupLocation &&
          destinationLocation == other.destinationLocation &&
          distance == other.distance &&
          estimatedTime == other.estimatedTime &&
          status == other.status &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          acceptedAt == other.acceptedAt &&
          pickedUpAt == other.pickedUpAt &&
          deliveredAt == other.deliveredAt);

  @override
  int get hashCode =>
      id.hashCode ^
      bloodRequestId.hashCode ^
      hospitalId.hashCode ^
      bloodBankId.hashCode ^
      assignedPartnerId.hashCode ^
      bloodGroup.hashCode ^
      component.hashCode ^
      quantity.hashCode ^
      priority.hashCode ^
      pickupLocation.hashCode ^
      destinationLocation.hashCode ^
      distance.hashCode ^
      estimatedTime.hashCode ^
      status.hashCode ^
      createdAt.hashCode ^
      updatedAt.hashCode ^
      acceptedAt.hashCode ^
      pickedUpAt.hashCode ^
      deliveredAt.hashCode;

  @override
  String toString() {
    return 'DeliveryModel{'
        ' id: $id,'
        ' bloodRequestId: $bloodRequestId,'
        ' hospitalId: $hospitalId,'
        ' bloodBankId: $bloodBankId,'
        ' assignedPartnerId: $assignedPartnerId,'
        ' bloodGroup: $bloodGroup,'
        ' component: $component,'
        ' quantity: $quantity,'
        ' priority: $priority,'
        ' pickupLocation: $pickupLocation,'
        ' destinationLocation: $destinationLocation,'
        ' distance: $distance,'
        ' estimatedTime: $estimatedTime,'
        ' status: $status,'
        ' createdAt: $createdAt,'
        ' updatedAt: $updatedAt,'
        ' acceptedAt: $acceptedAt,'
        ' pickedUpAt: $pickedUpAt,'
        ' deliveredAt: $deliveredAt,'
        ' }';
  }
}
