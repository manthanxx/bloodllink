import 'package:flutter/foundation.dart';

@immutable
class LocationModel {
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  const LocationModel({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  LocationModel copyWith({
    String? name,
    String? address,
    double? latitude,
    double? longitude,
  }) {
    return LocationModel(
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocationModel &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          address == other.address &&
          latitude == other.latitude &&
          longitude == other.longitude);

  @override
  int get hashCode =>
      name.hashCode ^ address.hashCode ^ latitude.hashCode ^ longitude.hashCode;

  @override
  String toString() {
    return 'LocationModel{'
        ' name: $name,'
        ' address: $address,'
        ' latitude: $latitude,'
        ' longitude: $longitude,'
        ' }';
  }
}
