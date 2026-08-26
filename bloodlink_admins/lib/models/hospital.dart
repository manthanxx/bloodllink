import 'package:cloud_firestore/cloud_firestore.dart';

class Hospital {
  final String id;
  final String name;
  final String address;
  final String contact;
  final String email;
  final double? latitude;
  final double? longitude;
  final bool isVerified;
  final bool isActive;
  final String registrationNumber;
  final DateTime createdAt;
  final DateTime updatedAt;

  Hospital({
    required this.id,
    required this.name,
    required this.address,
    required this.contact,
    required this.email,
    this.latitude,
    this.longitude,
    this.isVerified = false,
    this.isActive = true,
    required this.registrationNumber,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Hospital.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Hospital(
      id: doc.id,
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      contact: data['contact'] ?? '',
      email: data['email'] ?? '',
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      isVerified: data['isVerified'] ?? false,
      isActive: data['isActive'] ?? true,
      registrationNumber: data['registrationNumber'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'contact': contact,
      'email': email,
      'latitude': latitude,
      'longitude': longitude,
      'isVerified': isVerified,
      'isActive': isActive,
      'registrationNumber': registrationNumber,
      'createdAt': createdAt,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
