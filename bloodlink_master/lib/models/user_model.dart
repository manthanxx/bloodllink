import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String? profileImage;
  final String? bloodGroup;
  final String? gender;
  final DateTime? dateOfBirth;
  final String? city;
  final String? state;
  final String? pincode;
  final String? area;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String role;
  final bool isActive;
  final bool isVerified;
  final String? provider;
  final bool isProfileComplete;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastLoginAt;
  final String? fcmToken;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.phone = '',
    this.profileImage,
    this.bloodGroup,
    this.gender,
    this.dateOfBirth,
    this.city,
    this.state,
    this.pincode,
    this.area,
    this.address,
    this.latitude,
    this.longitude,
    this.role = 'user',
    this.isActive = true,
    this.isVerified = false,
    this.provider,
    this.isProfileComplete = false,
    this.createdAt,
    this.updatedAt,
    this.lastLoginAt,
    this.fcmToken,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      profileImage: data['profileImage'] ?? data['photoUrl'],
      bloodGroup: data['bloodGroup'],
      gender: data['gender'],
      dateOfBirth: (data['dateOfBirth'] as Timestamp?)?.toDate(),
      city: data['city'],
      state: data['state'],
      pincode: data['pincode'],
      area: data['area'],
      address: data['address'],
      latitude: data['latitude']?.toDouble(),
      longitude: data['longitude']?.toDouble(),
      role: data['role'] ?? 'user',
      isActive: data['isActive'] ?? true,
      isVerified: data['isVerified'] ?? false,
      provider: data['provider'],
      isProfileComplete: data['isProfileComplete'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      lastLoginAt: (data['lastLoginAt'] as Timestamp?)?.toDate(),
      fcmToken: data['fcmToken'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'profileImage': profileImage,
      'bloodGroup': bloodGroup,
      'gender': gender,
      'dateOfBirth': dateOfBirth != null ? Timestamp.fromDate(dateOfBirth!) : null,
      'city': city,
      'state': state,
      'pincode': pincode,
      'area': area,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'role': role,
      'isActive': isActive,
      'isVerified': isVerified,
      'provider': provider,
      'isProfileComplete': isProfileComplete,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'lastLoginAt': lastLoginAt != null ? Timestamp.fromDate(lastLoginAt!) : null,
      'fcmToken': fcmToken,
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? profileImage,
    String? bloodGroup,
    String? gender,
    DateTime? dateOfBirth,
    String? city,
    String? state,
    String? pincode,
    String? area,
    String? address,
    double? latitude,
    double? longitude,
    String? role,
    bool? isActive,
    bool? isVerified,
    String? provider,
    bool? isProfileComplete,
    DateTime? updatedAt,
    DateTime? lastLoginAt,
    String? fcmToken,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      area: area ?? this.area,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      isVerified: isVerified ?? this.isVerified,
      provider: provider ?? this.provider,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }
}
