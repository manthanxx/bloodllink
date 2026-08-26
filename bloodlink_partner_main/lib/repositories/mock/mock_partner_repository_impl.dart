import '../../core/constants/app_constants.dart';
import '../../core/utils/app_utils.dart';
import '../../models/partner_model.dart';
import '../interfaces/partner_repository.dart';

class MockPartnerRepositoryImpl implements PartnerRepository {
  PartnerModel _mockPartner = PartnerModel(
    id: "P-001",
    role: PartnerRole.deliveryPartner,
    fullName: AppConstants.mockPartnerName,
    email: AppConstants.mockPartnerEmail,
    phoneNumber: AppConstants.mockPartnerPhone,
    city: AppConstants.mockPartnerCity,
    address: AppConstants.mockPartnerAddress,
    vehicleType: VehicleType.bike,
    vehicleNumber: AppConstants.mockPartnerVehicleNumber,
    verificationStatus: VerificationStatus.verified,
    totalDeliveries: 32,
    completedDeliveries: 28,
    cancelledDeliveries: 4,
    availabilityStatus: AvailabilityStatus.online,
  );

  @override
  Future<PartnerModel?> getPartnerProfile(String partnerId) async {
    await AppUtils.mockDelay();
    return _mockPartner;
  }

  @override
  Future<void> updatePartnerProfile(PartnerModel partner) async {
    await AppUtils.mockDelay();
    _mockPartner = partner;
  }

  @override
  Future<void> updateAvailabilityStatus(String partnerId, AvailabilityStatus status) async {
    await AppUtils.mockDelay();
    _mockPartner = _mockPartner.copyWith(availabilityStatus: status);
  }

  @override
  Future<VerificationStatus> getVerificationStatus(String partnerId) async {
    await AppUtils.mockDelay();
    return _mockPartner.verificationStatus;
  }

  @override
  Stream<PartnerModel?> getPartnerProfileStream(String partnerId) {
    return Stream.value(_mockPartner);
  }
}
