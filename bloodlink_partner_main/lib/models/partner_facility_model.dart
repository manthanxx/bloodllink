class PartnerFacilityModel {
  final String id;
  final String name;
  final String type; // 'Hospital' or 'Blood Bank'
  final String address;
  final String city;
  final String distance;
  final bool isVerifiedPartner;
  final bool isEmergencyAvailable;
  final String phone;
  final String description;
  final List<String> services;

  const PartnerFacilityModel({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    required this.city,
    required this.distance,
    required this.isVerifiedPartner,
    required this.isEmergencyAvailable,
    required this.phone,
    required this.description,
    required this.services,
  });

  factory PartnerFacilityModel.fromJson(Map<String, dynamic> json) {
    return PartnerFacilityModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? 'Hospital',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      distance: json['distance'] ?? '0 km',
      isVerifiedPartner: json['isVerifiedPartner'] ?? true,
      isEmergencyAvailable: json['isEmergencyAvailable'] ?? true,
      phone: json['phone'] ?? '',
      description: json['description'] ?? '',
      services: List<String>.from(json['services'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'address': address,
      'city': city,
      'distance': distance,
      'isVerifiedPartner': isVerifiedPartner,
      'isEmergencyAvailable': isEmergencyAvailable,
      'phone': phone,
      'description': description,
      'services': services,
    };
  }
}
