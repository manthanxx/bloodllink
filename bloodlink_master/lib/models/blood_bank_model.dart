import 'package:cloud_firestore/cloud_firestore.dart';

class BloodBankModel {
  final String id;
  final String name;
  final String address;
  final GeoPoint location;
  final Map<String, int> stock; // e.g. {'A+': 10, 'O-': 5}

  BloodBankModel({
    required this.id,
    required this.name,
    required this.address,
    required this.location,
    required this.stock,
  });

  factory BloodBankModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic>? data = doc.data() as Map<String, dynamic>?;
    if (data == null) throw Exception("Document data is null");
    return BloodBankModel(
      id: doc.id,
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      location: data['location'] as GeoPoint? ?? const GeoPoint(0, 0),
      stock: Map<String, int>.from(data['stock'] ?? {}),
    );
  }
}
