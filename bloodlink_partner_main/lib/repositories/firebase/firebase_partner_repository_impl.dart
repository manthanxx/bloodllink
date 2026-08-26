import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/partner_model.dart';
import '../interfaces/partner_repository.dart';

class FirebasePartnerRepositoryImpl implements PartnerRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<PartnerModel?> getPartnerProfile(String partnerId) async {
    final doc = await _firestore.collection('partners').doc(partnerId).get();
    if (!doc.exists) return null;
    return _mapToPartner(doc.data()!, doc.id);
  }

  @override
  Future<void> updatePartnerProfile(PartnerModel partner) async {
    await _firestore.collection('partners').doc(partner.id).set(
      _mapFromPartner(partner),
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> updateAvailabilityStatus(String partnerId, AvailabilityStatus status) async {
    await _firestore.collection('partners').doc(partnerId).update({
      'availabilityStatus': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Stream<PartnerModel?> getPartnerProfileStream(String partnerId) {
    return _firestore
        .collection('partners')
        .doc(partnerId)
        .snapshots()
        .map((snapshot) => snapshot.exists 
            ? _mapToPartner(snapshot.data()!, snapshot.id) 
            : null);
  }

  @override
  Future<VerificationStatus> getVerificationStatus(String partnerId) async {
    final doc = await _firestore.collection('partners').doc(partnerId).get();
    if (!doc.exists) return VerificationStatus.pending;
    final statusStr = doc.data()?['verificationStatus'] ?? 'pending';
    return _mapVerificationStatus(statusStr);
  }

  PartnerModel _mapToPartner(Map<String, dynamic> data, String id) {
    return PartnerModel(
      id: id,
      role: data['role'] == 'hospitalPartner' 
          ? PartnerRole.hospitalPartner 
          : PartnerRole.deliveryPartner,
      fullName: data['fullName'] ?? '',
      email: data['email'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      profilePhotoUrl: data['profilePhotoUrl'],
      city: data['city'] ?? '',
      address: data['address'] ?? '',
      vehicleType: _mapVehicleType(data['vehicleType']),
      vehicleNumber: data['vehicleNumber'] ?? '',
      availabilityStatus: _mapAvailabilityStatus(data['availabilityStatus']),
      verificationStatus: _mapVerificationStatus(data['verificationStatus']),
      totalDeliveries: data['totalDeliveries'] ?? 0,
      completedDeliveries: data['completedDeliveries'] ?? 0,
      cancelledDeliveries: data['cancelledDeliveries'] ?? 0,
      hospitalInfo: data['hospitalInfo'] != null 
          ? HospitalInfo(
              hospitalName: data['hospitalInfo']['hospitalName'] ?? '',
              registrationId: data['hospitalInfo']['registrationId'] ?? '',
              hospitalType: data['hospitalInfo']['hospitalType'] ?? '',
              emergencyContact: data['hospitalInfo']['emergencyContact'] ?? '',
            )
          : null,
    );
  }

  Map<String, dynamic> _mapFromPartner(PartnerModel partner) {
    return {
      'role': partner.role == PartnerRole.hospitalPartner ? 'hospitalPartner' : 'deliveryPartner',
      'fullName': partner.fullName,
      'email': partner.email,
      'phoneNumber': partner.phoneNumber,
      'profilePhotoUrl': partner.profilePhotoUrl,
      'city': partner.city,
      'address': partner.address,
      'vehicleType': partner.vehicleType.name,
      'vehicleNumber': partner.vehicleNumber,
      'availabilityStatus': partner.availabilityStatus.name,
      'verificationStatus': partner.verificationStatus.name,
      'totalDeliveries': partner.totalDeliveries,
      'completedDeliveries': partner.completedDeliveries,
      'cancelledDeliveries': partner.cancelledDeliveries,
      'hospitalInfo': partner.hospitalInfo != null 
          ? {
              'hospitalName': partner.hospitalInfo!.hospitalName,
              'registrationId': partner.hospitalInfo!.registrationId,
              'hospitalType': partner.hospitalInfo!.hospitalType,
              'emergencyContact': partner.hospitalInfo!.emergencyContact,
            }
          : null,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  VerificationStatus _mapVerificationStatus(String? status) {
    switch (status) {
      case 'verified': return VerificationStatus.verified;
      case 'rejected': return VerificationStatus.rejected;
      case 'suspended': return VerificationStatus.suspended;
      default: return VerificationStatus.pending;
    }
  }

  AvailabilityStatus _mapAvailabilityStatus(String? status) {
    switch (status) {
      case 'online': return AvailabilityStatus.online;
      case 'busy': return AvailabilityStatus.busy;
      default: return AvailabilityStatus.offline;
    }
  }

  VehicleType _mapVehicleType(String? type) {
    switch (type) {
      case 'bike': return VehicleType.bike;
      case 'scooter': return VehicleType.scooter;
      case 'car': return VehicleType.car;
      case 'van': return VehicleType.van;
      default: return VehicleType.none;
    }
  }
}
