import 'package:cloud_firestore/cloud_firestore.dart';

class HospitalModel {
  final String id;
  final String name;
  final String address;
  final GeoPoint location;
  final String? phone;

  HospitalModel({
    required this.id,
    required this.name,
    required this.address,
    required this.location,
    this.phone,
  });

  factory HospitalModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic>? data = doc.data() as Map<String, dynamic>?;
    if (data == null) throw Exception("Document data is null");
    return HospitalModel(
      id: doc.id,
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      location: data['location'] as GeoPoint? ?? const GeoPoint(0, 0),
      phone: data['phone'],
    );
  }
}
