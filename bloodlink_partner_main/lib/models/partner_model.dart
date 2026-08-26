import 'package:flutter/foundation.dart';

enum PartnerRole {
  deliveryPartner,
  hospitalPartner,
}

enum VerificationStatus {
  pending,
  verified,
  rejected,
  suspended,
}

enum AvailabilityStatus {
  offline,
  online,
  busy,
}

enum VehicleType {
  bike,
  scooter,
  car,
  van,
  none,
}

@immutable
class HospitalInfo {
  final String hospitalName;
  final String registrationId;
  final String hospitalType;
  final String emergencyContact;

  const HospitalInfo({
    required this.hospitalName,
    required this.registrationId,
    required this.hospitalType,
    required this.emergencyContact,
  });

  HospitalInfo copyWith({
    String? hospitalName,
    String? registrationId,
    String? hospitalType,
    String? emergencyContact,
  }) {
    return HospitalInfo(
      hospitalName: hospitalName ?? this.hospitalName,
      registrationId: registrationId ?? this.registrationId,
      hospitalType: hospitalType ?? this.hospitalType,
      emergencyContact: emergencyContact ?? this.emergencyContact,
    );
  }
}

@immutable
class PartnerModel {
  final String id;
  final PartnerRole role;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String? profilePhotoUrl;
  final String city;
  final String address;
  
  // Delivery specific
  final VehicleType vehicleType;
  final String vehicleNumber;
  
  // Hospital specific
  final HospitalInfo? hospitalInfo;
  
  final VerificationStatus verificationStatus;
  final AvailabilityStatus availabilityStatus;
  final int totalDeliveries;
  final int completedDeliveries;
  final int cancelledDeliveries;

  const PartnerModel({
    required this.id,
    required this.role,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    this.profilePhotoUrl,
    required this.city,
    required this.address,
    this.vehicleType = VehicleType.none,
    this.vehicleNumber = '',
    this.hospitalInfo,
    this.verificationStatus = VerificationStatus.pending,
    this.availabilityStatus = AvailabilityStatus.offline,
    this.totalDeliveries = 0,
    this.completedDeliveries = 0,
    this.cancelledDeliveries = 0,
  });

  PartnerModel copyWith({
    String? id,
    PartnerRole? role,
    String? fullName,
    String? email,
    String? phoneNumber,
    String? profilePhotoUrl,
    String? city,
    String? address,
    VehicleType? vehicleType,
    String? vehicleNumber,
    HospitalInfo? hospitalInfo,
    VerificationStatus? verificationStatus,
    AvailabilityStatus? availabilityStatus,
    int? totalDeliveries,
    int? completedDeliveries,
    int? cancelledDeliveries,
  }) {
    return PartnerModel(
      id: id ?? this.id,
      role: role ?? this.role,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      city: city ?? this.city,
      address: address ?? this.address,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      hospitalInfo: hospitalInfo ?? this.hospitalInfo,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      totalDeliveries: totalDeliveries ?? this.totalDeliveries,
      completedDeliveries: completedDeliveries ?? this.completedDeliveries,
      cancelledDeliveries: cancelledDeliveries ?? this.cancelledDeliveries,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartnerModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          role == other.role &&
          fullName == other.fullName &&
          email == other.email &&
          phoneNumber == other.phoneNumber &&
          profilePhotoUrl == other.profilePhotoUrl &&
          city == other.city &&
          address == other.address &&
          vehicleType == other.vehicleType &&
          vehicleNumber == other.vehicleNumber &&
          hospitalInfo == other.hospitalInfo &&
          verificationStatus == other.verificationStatus &&
          availabilityStatus == other.availabilityStatus &&
          totalDeliveries == other.totalDeliveries &&
          completedDeliveries == other.completedDeliveries &&
          cancelledDeliveries == other.cancelledDeliveries);

  @override
  int get hashCode =>
      id.hashCode ^
      role.hashCode ^
      fullName.hashCode ^
      email.hashCode ^
      phoneNumber.hashCode ^
      profilePhotoUrl.hashCode ^
      city.hashCode ^
      address.hashCode ^
      vehicleType.hashCode ^
      vehicleNumber.hashCode ^
      hospitalInfo.hashCode ^
      verificationStatus.hashCode ^
      availabilityStatus.hashCode ^
      totalDeliveries.hashCode ^
      completedDeliveries.hashCode ^
      cancelledDeliveries.hashCode;

  @override
  String toString() {
    return 'PartnerModel{'
        ' id: $id,'
        ' role: $role,'
        ' fullName: $fullName,'
        ' email: $email,'
        ' phoneNumber: $phoneNumber,'
        ' profilePhotoUrl: $profilePhotoUrl,'
        ' city: $city,'
        ' address: $address,'
        ' vehicleType: $vehicleType,'
        ' vehicleNumber: $vehicleNumber,'
        ' hospitalInfo: $hospitalInfo,'
        ' verificationStatus: $verificationStatus,'
        ' availabilityStatus: $availabilityStatus,'
        ' totalDeliveries: $totalDeliveries,'
        ' completedDeliveries: $completedDeliveries,'
        ' cancelledDeliveries: $cancelledDeliveries,'
        ' }';
  }
}
