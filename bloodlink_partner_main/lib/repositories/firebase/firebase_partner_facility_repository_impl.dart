import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/partner_facility_model.dart';
import '../interfaces/partner_facility_repository.dart';

class FirebasePartnerFacilityRepositoryImpl implements PartnerFacilityRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<List<PartnerFacilityModel>> getFacilities() async {
    final snapshot = await _firestore.collection('hospitals').get();
    return snapshot.docs.map((doc) => _mapToFacility(doc.data(), doc.id)).toList();
  }

  @override
  Future<PartnerFacilityModel?> getFacilityById(String id) async {
    final doc = await _firestore.collection('hospitals').doc(id).get();
    if (!doc.exists) return null;
    return _mapToFacility(doc.data()!, doc.id);
  }

  PartnerFacilityModel _mapToFacility(Map<String, dynamic> data, String id) {
    return PartnerFacilityModel(
      id: id,
      name: data['name'] ?? '',
      type: data['type'] ?? 'Hospital',
      address: data['address'] ?? '',
      city: data['city'] ?? '',
      distance: data['distance'] ?? '',
      isVerifiedPartner: data['isVerifiedPartner'] ?? true,
      isEmergencyAvailable: data['isEmergencyAvailable'] ?? true,
      phone: data['phone'] ?? '',
      description: data['description'] ?? '',
      services: List<String>.from(data['services'] ?? []),
    );
  }
}
