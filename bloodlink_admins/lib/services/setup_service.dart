import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/blood_inventory.dart';
import '../models/blood_request.dart';

class SetupService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> seedDatabase({
    String adminEmail = 'admin@bloodlink.com',
    String adminPassword = 'Admin@123456',
    String bbEmail = 'bloodbank@bloodlink.com',
    String bbPassword = 'BloodBank@123456',
  }) async {
    print('Starting database seeding...');

    // 1. Create Admin User
    String adminUid = await _createAuthUser(adminEmail, adminPassword);
    
    if (adminUid.isNotEmpty) {
      await _db.collection('users').doc(adminUid).set({
        'uid': adminUid,
        'name': 'System Administrator',
        'email': adminEmail,
        'phone': '+919999999999',
        'role': 'admin',
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      print('Admin user document created/updated.');
    }

    // 2. Create Blood Bank User
    String bbUid = await _createAuthUser(bbEmail, bbPassword);

    if (bbUid.isNotEmpty) {
      await _db.collection('users').doc(bbUid).set({
        'uid': bbUid,
        'name': 'Blood Link Central Blood Bank',
        'email': bbEmail,
        'phone': '+919888888888',
        'role': 'blood_bank',
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      print('Blood bank user document created/updated.');

      // 3. Create Blood Bank Portfolio
      String bbDocId = 'mock_bank_123';
      await _db.collection('blood_banks').doc(bbDocId).set({
        'ownerUid': bbUid,
        'name': 'Blood Link Central Blood Bank',
        'address': 'Nagpur, Maharashtra',
        'contact': '+919888888888',
        'verificationStatus': 'verified',
        'licenseNumber': 'BLB-MH-2026-001',
        'joinedDate': FieldValue.serverTimestamp(),
        'isActive': true,
      }, SetOptions(merge: true));
      print('Blood bank portfolio created/updated.');

      // 4. Create Blood Inventory
      await _seedInventory(bbDocId);
      
      // 5. Create Blood Requests
      await _seedRequests(bbDocId, bbUid);
    }

    // 6. Create Hospital
    await _db.collection('hospitals').doc('hospital_001').set({
      'name': 'Sunrise Hospital',
      'address': 'Nagpur, Maharashtra',
      'contact': '+919777777777',
      'isVerified': true,
      'registrationNumber': 'HOSP-MH-001',
    }, SetOptions(merge: true));
    print('Hospital document created/updated.');

    print('Seeding completed successfully.');
  }

  Future<String> _createAuthUser(String email, String password) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user?.uid ?? '';
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        // Find user by email is not directly possible on client side without Admin SDK
        // But we can sign in to get the UID if we know the password
        try {
          UserCredential credential = await _auth.signInWithEmailAndPassword(
            email: email,
            password: password,
          );
          return credential.user?.uid ?? '';
        } catch (e) {
          print('Error signing in to existing user: $e');
        }
      }
      print('Error creating auth user ($email): ${e.message}');
      return '';
    }
  }

  Future<void> _seedInventory(String bbDocId) async {
    List<Map<String, dynamic>> items = [
      {
        'bloodGroup': BloodGroup.oPositive.name,
        'component': BloodComponent.wholeBlood.name,
        'availableUnits': 40,
        'reservedUnits': 0,
        'dispatchedUnits': 0,
        'expiringUnits': 2,
      },
      {
        'bloodGroup': BloodGroup.aPositive.name,
        'component': BloodComponent.prbc.name,
        'availableUnits': 25,
        'reservedUnits': 0,
        'dispatchedUnits': 0,
        'expiringUnits': 5,
      },
      {
        'bloodGroup': BloodGroup.bPositive.name,
        'component': BloodComponent.platelets.name,
        'availableUnits': 30,
        'reservedUnits': 0,
        'dispatchedUnits': 0,
        'expiringUnits': 0,
      },
      {
        'bloodGroup': BloodGroup.abPositive.name,
        'component': BloodComponent.ffp.name,
        'availableUnits': 10,
        'reservedUnits': 0,
        'dispatchedUnits': 0,
        'expiringUnits': 0,
      },
      {
        'bloodGroup': BloodGroup.oNegative.name,
        'component': BloodComponent.wholeBlood.name,
        'availableUnits': 7,
        'reservedUnits': 0,
        'dispatchedUnits': 0,
        'expiringUnits': 1,
      },
    ];

    for (var item in items) {
      String invId = '${bbDocId}_${item['bloodGroup']}_${item['component']}';
      await _db.collection('blood_inventory').doc(invId).set({
        ...item,
        'bloodBankId': bbDocId,
        'collectionDate': FieldValue.serverTimestamp(),
        'expiryDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 35))),
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    print('Inventory items seeded.');
  }

  Future<void> _seedRequests(String bbDocId, String requesterUid) async {
    // Normal Request
    await _db.collection('blood_requests').doc('req_norm_001').set({
      'requesterUid': requesterUid,
      'hospitalName': 'Sunrise Hospital',
      'bloodGroup': BloodGroup.oPositive.name,
      'component': BloodComponent.wholeBlood.name,
      'units': 2,
      'status': RequestStatus.pending.name,
      'requestTime': FieldValue.serverTimestamp(),
      'isEmergency': false,
      'patientName': 'John Doe',
      'contactNumber': '+919000000001',
      'bloodBankId': bbDocId,
    }, SetOptions(merge: true));

    // Emergency Request
    await _db.collection('blood_requests').doc('req_emer_001').set({
      'requesterUid': requesterUid,
      'hospitalName': 'City Hospital',
      'bloodGroup': BloodGroup.aPositive.name,
      'component': BloodComponent.prbc.name,
      'units': 4,
      'status': RequestStatus.searching.name,
      'requestTime': FieldValue.serverTimestamp(),
      'isEmergency': true,
      'patientName': 'Jane Smith',
      'contactNumber': '+919000000002',
      'bloodBankId': bbDocId,
    }, SetOptions(merge: true));
    print('Blood requests seeded.');
  }
}
