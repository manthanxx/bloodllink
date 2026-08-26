import 'package:cloud_firestore/cloud_firestore.dart';

class BloodBank {
  final String id;
  final String ownerUid;
  final String name;
  final String address;
  final String contact;
  final String verificationStatus; // 'pending', 'verified', 'rejected', 'suspended'
  final String licenseNumber;
  final DateTime joinedDate;
  final bool isActive;

  BloodBank({
    required this.id,
    required this.ownerUid,
    required this.name,
    required this.address,
    required this.contact,
    this.verificationStatus = 'pending',
    required this.licenseNumber,
    required this.joinedDate,
    this.isActive = true,
  });

  factory BloodBank.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return BloodBank(
      id: doc.id,
      ownerUid: data['ownerUid'] ?? '',
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      contact: data['contact'] ?? '',
      verificationStatus: data['verificationStatus'] ?? 'pending',
      licenseNumber: data['licenseNumber'] ?? '',
      joinedDate: (data['joinedDate'] as Timestamp).toDate(),
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerUid': ownerUid,
      'name': name,
      'address': address,
      'contact': contact,
      'verificationStatus': verificationStatus,
      'licenseNumber': licenseNumber,
      'joinedDate': joinedDate,
      'isActive': isActive,
    };
  }
}
