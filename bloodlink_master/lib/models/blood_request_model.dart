import 'package:cloud_firestore/cloud_firestore.dart';

class BloodRequestModel {
  final String? requestId;
  final String requesterUid;
  final String patientName;
  final String bloodGroup;
  final String component;
  final int units;
  final String? hospitalId;
  final String hospitalName;
  final String hospitalAddress;
  final double? latitude;
  final double? longitude;
  final String priority;
  final bool isEmergency;
  final String? reason;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? assignedBloodBankId;
  final String? assignedPartnerId;
  final DateTime? reservedAt;
  final DateTime? collectedAt;
  final DateTime? deliveredAt;

  BloodRequestModel({
    this.requestId,
    required this.requesterUid,
    required this.patientName,
    required this.bloodGroup,
    required this.component,
    required this.units,
    this.hospitalId,
    required this.hospitalName,
    required this.hospitalAddress,
    this.latitude,
    this.longitude,
    required this.priority,
    this.isEmergency = false,
    this.reason,
    this.status = 'pending',
    this.createdAt,
    this.updatedAt,
    this.assignedBloodBankId,
    this.assignedPartnerId,
    this.reservedAt,
    this.collectedAt,
    this.deliveredAt,
  });

  factory BloodRequestModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return BloodRequestModel(
      requestId: doc.id,
      requesterUid: data['requesterUid'] ?? data['userId'] ?? '',
      patientName: data['patientName'] ?? '',
      bloodGroup: data['bloodGroup'] ?? '',
      component: data['component'] ?? 'Whole Blood',
      units: data['units'] ?? data['quantity'] ?? 1,
      hospitalId: data['hospitalId'],
      hospitalName: data['hospitalName'] ?? '',
      hospitalAddress: data['hospitalAddress'] ?? '',
      latitude: data['latitude']?.toDouble(),
      longitude: data['longitude']?.toDouble(),
      priority: data['priority'] ?? data['urgency'] ?? 'Standard',
      isEmergency: data['isEmergency'] ?? false,
      reason: data['reason'],
      status: data['status']?.toLowerCase() ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      assignedBloodBankId: data['assignedBloodBankId'],
      assignedPartnerId: data['assignedPartnerId'],
      reservedAt: (data['reservedAt'] as Timestamp?)?.toDate(),
      collectedAt: (data['collectedAt'] as Timestamp?)?.toDate(),
      deliveredAt: (data['deliveredAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'requesterUid': requesterUid,
      'patientName': patientName,
      'bloodGroup': bloodGroup,
      'component': component,
      'units': units,
      'hospitalId': hospitalId,
      'hospitalName': hospitalName,
      'hospitalAddress': hospitalAddress,
      'latitude': latitude,
      'longitude': longitude,
      'priority': priority,
      'isEmergency': isEmergency,
      'reason': reason,
      'status': status,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'assignedBloodBankId': assignedBloodBankId,
      'assignedPartnerId': assignedPartnerId,
      'reservedAt': reservedAt != null ? Timestamp.fromDate(reservedAt!) : null,
      'collectedAt': collectedAt != null ? Timestamp.fromDate(collectedAt!) : null,
      'deliveredAt': deliveredAt != null ? Timestamp.fromDate(deliveredAt!) : null,
    };
  }

  BloodRequestModel copyWith({
    String? status,
    String? assignedBloodBankId,
    String? assignedPartnerId,
    DateTime? reservedAt,
    DateTime? collectedAt,
    DateTime? deliveredAt,
  }) {
    return BloodRequestModel(
      requestId: requestId,
      requesterUid: requesterUid,
      patientName: patientName,
      bloodGroup: bloodGroup,
      component: component,
      units: units,
      hospitalId: hospitalId,
      hospitalName: hospitalName,
      hospitalAddress: hospitalAddress,
      latitude: latitude,
      longitude: longitude,
      priority: priority,
      isEmergency: isEmergency,
      reason: reason,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      assignedBloodBankId: assignedBloodBankId ?? this.assignedBloodBankId,
      assignedPartnerId: assignedPartnerId ?? this.assignedPartnerId,
      reservedAt: reservedAt ?? this.reservedAt,
      collectedAt: collectedAt ?? this.collectedAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
    );
  }
}
