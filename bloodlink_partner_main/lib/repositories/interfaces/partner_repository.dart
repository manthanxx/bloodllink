import '../../models/partner_model.dart';

abstract class PartnerRepository {
  Future<PartnerModel?> getPartnerProfile(String partnerId);
  Future<void> updatePartnerProfile(PartnerModel partner);
  Future<void> updateAvailabilityStatus(String partnerId, AvailabilityStatus status);
  Future<VerificationStatus> getVerificationStatus(String partnerId);
  Stream<PartnerModel?> getPartnerProfileStream(String partnerId);
}
