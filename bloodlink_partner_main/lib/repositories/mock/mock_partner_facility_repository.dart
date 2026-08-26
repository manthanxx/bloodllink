import '../../models/partner_facility_model.dart';
import '../interfaces/partner_facility_repository.dart';

class MockPartnerFacilityRepository implements PartnerFacilityRepository {
  final List<PartnerFacilityModel> _facilities = [
    const PartnerFacilityModel(
      id: 'FAC-01',
      name: 'City Care Hospital',
      type: 'Hospital',
      address: '123 MG Road, Sector 4',
      city: 'Ahmedabad',
      distance: '2.4 km',
      isVerifiedPartner: true,
      isEmergencyAvailable: true,
      phone: '+91 79 2656 1111',
      description: 'City Care Hospital is a verified Blood Link partner facility supporting emergency blood coordination and delivery with dedicated receiving units.',
      services: ['Emergency Care', 'Blood Receiving', 'Blood Storage', '24×7 Emergency Support'],
    ),
    const PartnerFacilityModel(
      id: 'FAC-02',
      name: 'Sunrise Multispeciality Hospital',
      type: 'Hospital',
      address: '45 Stadium Cross Road',
      city: 'Ahmedabad',
      distance: '4.1 km',
      isVerifiedPartner: true,
      isEmergencyAvailable: true,
      phone: '+91 79 2741 2222',
      description: 'Sunrise Multispeciality Hospital operates round-the-clock emergency departments equipped with rapid cross-matching and transfusion units.',
      services: ['Trauma Center', 'Emergency Transfusion', 'Critical Care', '24×7 Receiving'],
    ),
    const PartnerFacilityModel(
      id: 'FAC-03',
      name: 'LifeLine Blood Centre',
      type: 'Blood Bank',
      address: '88 Ashram Road',
      city: 'Ahmedabad',
      distance: '1.8 km',
      isVerifiedPartner: true,
      isEmergencyAvailable: true,
      phone: '+91 79 2550 3333',
      description: 'LifeLine Blood Centre is an authorized regional blood storage and component separation center partnered with Blood Link.',
      services: ['Blood Collection', 'Component Separation', 'Cold Chain Storage', 'Emergency Dispatch'],
    ),
    const PartnerFacilityModel(
      id: 'FAC-04',
      name: 'Apex General Hospital',
      type: 'Hospital',
      address: '12 C.G. Road',
      city: 'Ahmedabad',
      distance: '5.2 km',
      isVerifiedPartner: true,
      isEmergencyAvailable: false,
      phone: '+91 79 2640 4444',
      description: 'Apex General Hospital provides comprehensive medical care and specialized surgical services.',
      services: ['General Surgery', 'Inpatient Care', 'Blood Bank Access'],
    ),
  ];

  @override
  Future<List<PartnerFacilityModel>> getFacilities() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _facilities;
  }

  @override
  Future<PartnerFacilityModel?> getFacilityById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _facilities.firstWhere((f) => f.id == id);
    } catch (_) {
      return null;
    }
  }
}
