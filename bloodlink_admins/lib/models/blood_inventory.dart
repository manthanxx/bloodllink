import 'package:cloud_firestore/cloud_firestore.dart';

enum BloodGroup {
  aPositive('A+'),
  aNegative('A-'),
  bPositive('B+'),
  bNegative('B-'),
  abPositive('AB+'),
  abNegative('AB-'),
  oPositive('O+'),
  oNegative('O-');

  final String label;
  const BloodGroup(this.label);

  static BloodGroup fromLabel(String label) {
    return BloodGroup.values.firstWhere((e) => e.label == label, orElse: () => BloodGroup.oPositive);
  }
}

enum BloodComponent {
  wholeBlood('Whole Blood'),
  prbc('PRBC'),
  platelets('Platelets'),
  ffp('FFP'),
  cryoprecipitate('Cryoprecipitate');

  final String label;
  const BloodComponent(this.label);

  static BloodComponent fromLabel(String label) {
    return BloodComponent.values.firstWhere((e) => e.label == label, orElse: () => BloodComponent.wholeBlood);
  }
}

class BloodInventory {
  final String id;
  final String bloodBankId;
  final BloodGroup group;
  final BloodComponent component;
  final int availableUnits;
  final int reservedUnits;
  final int dispatchedUnits;
  final int expiringUnits;
  final DateTime collectionDate;
  final DateTime expiryDate;
  final DateTime lastUpdated;

  BloodInventory({
    required this.id,
    required this.bloodBankId,
    required this.group,
    required this.component,
    required this.availableUnits,
    required this.reservedUnits,
    required this.dispatchedUnits,
    required this.expiringUnits,
    required this.collectionDate,
    required this.expiryDate,
    required this.lastUpdated,
  });

  factory BloodInventory.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return BloodInventory(
      id: doc.id,
      bloodBankId: data['bloodBankId'] ?? '',
      group: BloodGroup.values.firstWhere((e) => e.name == data['bloodGroup'], orElse: () => BloodGroup.oPositive),
      component: BloodComponent.values.firstWhere((e) => e.name == data['component'], orElse: () => BloodComponent.wholeBlood),
      availableUnits: data['availableUnits'] ?? 0,
      reservedUnits: data['reservedUnits'] ?? 0,
      dispatchedUnits: data['dispatchedUnits'] ?? 0,
      expiringUnits: data['expiringUnits'] ?? 0,
      collectionDate: (data['collectionDate'] as Timestamp).toDate(),
      expiryDate: (data['expiryDate'] as Timestamp).toDate(),
      lastUpdated: (data['lastUpdated'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bloodBankId': bloodBankId,
      'bloodGroup': group.name,
      'component': component.name,
      'availableUnits': availableUnits,
      'reservedUnits': reservedUnits,
      'dispatchedUnits': dispatchedUnits,
      'expiringUnits': expiringUnits,
      'collectionDate': collectionDate,
      'expiryDate': expiryDate,
      'lastUpdated': FieldValue.serverTimestamp(),
    };
  }
}
