import 'package:cloud_firestore/cloud_firestore.dart';

enum PartnerVerificationStatus {
  pending('PENDING'),
  verified('VERIFIED'),
  rejected('REJECTED'),
  suspended('SUSPENDED');

  final String label;
  const PartnerVerificationStatus(this.label);
}

class Partner {
  final String id;
  final String uid;
  final String name;
  final String contact;
  final PartnerVerificationStatus verificationStatus;
  final bool isOnline;
  final bool isActive;
  final String? currentDelivery;
  final int completedDeliveries;
  final String vehicleType;
  final String licensePlate;
  final DateTime joinedDate;
  final DateTime updatedAt;

  bool get isVerified => verificationStatus == PartnerVerificationStatus.verified;

  Partner({
    required this.id,
    required this.uid,
    required this.name,
    required this.contact,
    this.verificationStatus = PartnerVerificationStatus.pending,
    this.isOnline = true,
    this.isActive = true,
    this.currentDelivery,
    this.completedDeliveries = 0,
    required this.vehicleType,
    required this.licensePlate,
    required this.joinedDate,
    required this.updatedAt,
  });

  factory Partner.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Partner(
      id: doc.id,
      uid: data['uid'] ?? '',
      name: data['name'] ?? '',
      contact: data['contact'] ?? '',
      verificationStatus: PartnerVerificationStatus.values.firstWhere(
        (e) => e.name == data['verificationStatus'],
        orElse: () => PartnerVerificationStatus.pending,
      ),
      isOnline: data['isOnline'] ?? false,
      isActive: data['isActive'] ?? true,
      currentDelivery: data['currentDelivery'],
      completedDeliveries: data['completedDeliveries'] ?? 0,
      vehicleType: data['vehicleType'] ?? '',
      licensePlate: data['licensePlate'] ?? '',
      joinedDate: (data['joinedDate'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? (data['joinedDate'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'contact': contact,
      'verificationStatus': verificationStatus.name,
      'isOnline': isOnline,
      'isActive': isActive,
      'currentDelivery': currentDelivery,
      'completedDeliveries': completedDeliveries,
      'vehicleType': vehicleType,
      'licensePlate': licensePlate,
      'joinedDate': joinedDate,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
