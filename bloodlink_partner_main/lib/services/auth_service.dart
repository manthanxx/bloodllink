import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/partner_model.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  User? get user => _user;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  AuthService() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? user) async {
    _user = user;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      debugPrint("Sign in error: $e");
      rethrow;
    }
  }

  Future<void> signUp(PartnerModel partner, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: partner.email,
        password: password,
      );

      final uid = credential.user!.uid;

      // Create users/{uid}
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': partner.email,
        'fullName': partner.fullName,
        'role': partner.role == PartnerRole.hospitalPartner ? 'hospital' : 'partner',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Create partners/{uid}
      await _firestore.collection('partners').doc(uid).set({
        'id': uid,
        'role': partner.role == PartnerRole.hospitalPartner ? 'hospitalPartner' : 'deliveryPartner',
        'fullName': partner.fullName,
        'email': partner.email,
        'phoneNumber': partner.phoneNumber,
        'city': partner.city,
        'address': partner.address,
        'vehicleType': partner.vehicleType.name,
        'vehicleNumber': partner.vehicleNumber,
        'hospitalInfo': partner.hospitalInfo != null 
            ? {
                'hospitalName': partner.hospitalInfo!.hospitalName,
                'registrationId': partner.hospitalInfo!.registrationId,
                'hospitalType': partner.hospitalInfo!.hospitalType,
                'emergencyContact': partner.hospitalInfo!.emergencyContact,
              }
            : null,
        'verificationStatus': 'pending',
        'availabilityStatus': 'offline',
        'totalDeliveries': 0,
        'completedDeliveries': 0,
        'cancelledDeliveries': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Sign up error: $e");
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  bool get isAuthenticated => _user != null;
  String? get uid => _user?.uid;
}
