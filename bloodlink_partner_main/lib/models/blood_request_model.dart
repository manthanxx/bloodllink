import 'package:flutter/foundation.dart';

enum BloodRequestStatus {
  requested,
  processing,
  delivering,
  completed,
  cancelled,
}

@immutable
class BloodRequestModel {
  final String id;
  final String hospitalId;
  final String bloodGroup;
  final String component;
  final String units;
  final String priority;
  final BloodRequestStatus status;
  final DateTime createdAt;
  final String? patientReference;

  const BloodRequestModel({
    required this.id,
    required this.hospitalId,
    required this.bloodGroup,
    required this.component,
    required this.units,
    required this.priority,
    this.status = BloodRequestStatus.requested,
    required this.createdAt,
    this.patientReference,
  });

  BloodRequestModel copyWith({
    String? id,
    String? hospitalId,
    String? bloodGroup,
    String? component,
    String? units,
    String? priority,
    BloodRequestStatus? status,
    DateTime? createdAt,
    String? patientReference,
  }) {
    return BloodRequestModel(
      id: id ?? this.id,
      hospitalId: hospitalId ?? this.hospitalId,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      component: component ?? this.component,
      units: units ?? this.units,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      patientReference: patientReference ?? this.patientReference,
    );
  }
}
