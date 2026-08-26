import '../../models/partner_facility_model.dart';

abstract class PartnerFacilityRepository {
  Future<List<PartnerFacilityModel>> getFacilities();
  Future<PartnerFacilityModel?> getFacilityById(String id);
}
