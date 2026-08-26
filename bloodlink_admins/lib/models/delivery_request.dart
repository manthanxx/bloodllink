import 'package:cloud_firestore/cloud_firestore.dart';
import 'blood_inventory.dart';

enum DeliveryStatus {
  pending('PENDING'),
  assigned('ASSIGNED'),
  pickedUp('PICKED UP'),
  outForDelivery('OUT FOR DELIVERY'),
  delivered('DELIVERED'),
  cancelled('CANCELLED');

  final String label;
  const DeliveryStatus(this.label);
}

class DeliveryRequest {
  final String id;
  final String bloodRequestId;
  final String hospitalId;
  final String bloodBankId;
  final String? assignedPartnerId;
  final BloodGroup bloodGroup;
  final BloodComponent component;
  final int units;
  final String pickupLocation;
  final String destinationLocation;
  final String priority;
  final DeliveryStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? pickupToken;
  final bool pickupTokenUsed;
  final String? deliveryToken;
  final bool deliveryTokenUsed;

  DeliveryRequest({
    required this.id,
    required this.bloodRequestId,
    required this.hospitalId,
    required this.bloodBankId,
    this.assignedPartnerId,
    required this.bloodGroup,
    required this.component,
    required this.units,
    required this.pickupLocation,
    required this.destinationLocation,
    this.priority = 'NORMAL',
    this.status = DeliveryStatus.pending,
    required this.createdAt,
    required this.updatedAt,
    this.pickupToken,
    this.pickupTokenUsed = false,
    this.deliveryToken,
    this.deliveryTokenUsed = false,
  });

  factory DeliveryRequest.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return DeliveryRequest(
      id: doc.id,
      bloodRequestId: data['bloodRequestId'] ?? '',
      hospitalId: data['hospitalId'] ?? '',
      bloodBankId: data['bloodBankId'] ?? '',
      assignedPartnerId: data['assignedPartnerId'],
      bloodGroup: BloodGroup.values.firstWhere((e) => e.name == data['bloodGroup'], orElse: () => BloodGroup.oPositive),
      component: BloodComponent.values.firstWhere((e) => e.name == data['component'], orElse: () => BloodComponent.wholeBlood),
      units: data['units'] ?? 0,
      pickupLocation: data['pickupLocation'] ?? '',
      destinationLocation: data['destinationLocation'] ?? '',
      priority: data['priority'] ?? 'NORMAL',
      status: DeliveryStatus.values.firstWhere((e) => e.name == data['status'], orElse: () => DeliveryStatus.pending),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? (data['createdAt'] as Timestamp).toDate(),
      pickupToken: data['pickupToken'],
      pickupTokenUsed: data['pickupTokenUsed'] ?? false,
      deliveryToken: data['deliveryToken'],
      deliveryTokenUsed: data['deliveryTokenUsed'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bloodRequestId': bloodRequestId,
      'hospitalId': hospitalId,
      'bloodBankId': bloodBankId,
      'assignedPartnerId': assignedPartnerId,
      'bloodGroup': bloodGroup.name,
      'component': component.name,
      'units': units,
      'pickupLocation': pickupLocation,
      'destinationLocation': destinationLocation,
      'priority': priority,
      'status': status.name,
      'createdAt': createdAt,
      'updatedAt': FieldValue.serverTimestamp(),
      'pickupToken': pickupToken,
      'pickupTokenUsed': pickupTokenUsed,
      'deliveryToken': deliveryToken,
      'deliveryTokenUsed': deliveryTokenUsed,
    };
  }
}
