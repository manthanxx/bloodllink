import 'package:cloud_firestore/cloud_firestore.dart';
import 'blood_inventory.dart';

enum RequestStatus {
  pending('PENDING'),
  searching('SEARCHING'),
  matched('MATCHED'),
  available('AVAILABLE'),
  reserved('RESERVED'),
  collected('COLLECTED'),
  readyForPickup('READY FOR PICKUP'),
  dispatched('DISPATCHED'),
  outForDelivery('OUT FOR DELIVERY'),
  delivered('DELIVERED'),
  completed('COMPLETED'),
  cancelled('CANCELLED'),
  rejected('REJECTED');

  final String label;
  const RequestStatus(this.label);
}

class BloodRequest {
  final String id;
  final String requesterUid;
  final String hospitalName;
  final BloodGroup bloodGroup;
  final BloodComponent component;
  final int units;
  final RequestStatus status;
  final DateTime requestTime;
  final DateTime updatedAt;
  final bool isEmergency;
  final String? patientName;
  final String? contactNumber;
  final String? bloodBankId; // Assigned blood bank
  final String? hospitalId;
  final String? hospitalAddress;

  BloodRequest({
    required this.id,
    required this.requesterUid,
    required this.hospitalName,
    required this.bloodGroup,
    required this.component,
    required this.units,
    required this.status,
    required this.requestTime,
    required this.updatedAt,
    this.isEmergency = false,
    this.patientName,
    this.contactNumber,
    this.bloodBankId,
    this.hospitalId,
    this.hospitalAddress,
  });

  factory BloodRequest.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return BloodRequest(
      id: doc.id,
      requesterUid: data['requesterUid'] ?? '',
      hospitalName: data['hospitalName'] ?? '',
      bloodGroup: BloodGroup.values.firstWhere((e) => e.name == data['bloodGroup'], orElse: () => BloodGroup.oPositive),
      component: BloodComponent.values.firstWhere((e) => e.name == data['component'], orElse: () => BloodComponent.wholeBlood),
      units: data['units'] ?? 0,
      status: RequestStatus.values.firstWhere((e) => e.name == data['status'], orElse: () => RequestStatus.pending),
      requestTime: (data['requestTime'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? (data['requestTime'] as Timestamp).toDate(),
      isEmergency: data['isEmergency'] ?? false,
      patientName: data['patientName'],
      contactNumber: data['contactNumber'],
      bloodBankId: data['bloodBankId'],
      hospitalId: data['hospitalId'],
      hospitalAddress: data['hospitalAddress'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'requesterUid': requesterUid,
      'hospitalName': hospitalName,
      'bloodGroup': bloodGroup.name,
      'component': component.name,
      'units': units,
      'status': status.name,
      'requestTime': requestTime,
      'updatedAt': FieldValue.serverTimestamp(),
      'isEmergency': isEmergency,
      'patientName': patientName,
      'contactNumber': contactNumber,
      'bloodBankId': bloodBankId,
      'hospitalId': hospitalId,
      'hospitalAddress': hospitalAddress,
    };
  }
}
