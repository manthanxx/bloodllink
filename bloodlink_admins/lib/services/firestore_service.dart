import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/blood_bank.dart';
import '../models/blood_inventory.dart';
import '../models/blood_request.dart';
import '../models/delivery_request.dart';
import '../models/hospital.dart';
import '../models/partner.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // --- Audit Logging ---
  Future<void> _logAction(String action, String targetCollection, String targetId, Map<String, dynamic> metadata) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _db.collection('audit_logs').add({
      'actorUid': user.uid,
      'action': action,
      'targetCollection': targetCollection,
      'targetId': targetId,
      'timestamp': FieldValue.serverTimestamp(),
      'metadata': metadata,
    });
  }

  // --- Blood Inventory ---
  Stream<List<BloodInventory>> getInventory(String bloodBankId) {
    return _db
        .collection('blood_inventory')
        .where('bloodBankId', isEqualTo: bloodBankId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => BloodInventory.fromFirestore(doc)).toList());
  }

  Future<void> addInventory(BloodInventory item) async {
    await _db.collection('blood_inventory').add(item.toMap());
    await _logAction('INVENTORY_ADDED', 'blood_inventory', '', item.toMap());
  }

  Future<void> updateInventory(String inventoryId, Map<String, dynamic> data) async {
    await _db.collection('blood_inventory').doc(inventoryId).update({
      ...data,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
    await _logAction('INVENTORY_UPDATED', 'blood_inventory', inventoryId, data);
  }

  // --- Inventory Transactions ---
  Future<bool> reserveBlood(String inventoryId, String requestId, int units) async {
    return _db.runTransaction((transaction) async {
      DocumentReference invRef = _db.collection('blood_inventory').doc(inventoryId);
      DocumentReference reqRef = _db.collection('blood_requests').doc(requestId);

      DocumentSnapshot invSnapshot = await transaction.get(invRef);
      DocumentSnapshot reqSnapshot = await transaction.get(reqRef);

      if (!invSnapshot.exists || !reqSnapshot.exists) return false;
      if (reqSnapshot['status'] == RequestStatus.reserved.name) return false; // Prevent double reservation

      int available = invSnapshot['availableUnits'] ?? 0;
      int reserved = invSnapshot['reservedUnits'] ?? 0;

      if (available < units) return false;

      transaction.update(invRef, {
        'availableUnits': available - units,
        'reservedUnits': reserved + units,
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      transaction.update(reqRef, {
        'status': RequestStatus.reserved.name,
        'bloodBankId': invSnapshot['bloodBankId'],
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Create Delivery Request Bridge
      DocumentReference delRef = _db.collection('delivery_requests').doc();
      String pickupToken = _generateSecureToken();
      String deliveryToken = _generateSecureToken();

      transaction.set(delRef, {
        'bloodRequestId': requestId,
        'hospitalId': reqSnapshot['hospitalId'] ?? 'hospital_001',
        'bloodBankId': invSnapshot['bloodBankId'],
        'bloodGroup': invSnapshot['bloodGroup'],
        'component': invSnapshot['component'],
        'units': units,
        'pickupLocation': invSnapshot['address'] ?? 'Blood Bank Location',
        'destinationLocation': reqSnapshot['hospitalAddress'] ?? 'Hospital Location',
        'priority': reqSnapshot['isEmergency'] == true ? 'HIGH' : 'NORMAL',
        'status': DeliveryStatus.pending.name,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'pickupToken': pickupToken,
        'pickupTokenUsed': false,
        'deliveryToken': deliveryToken,
        'deliveryTokenUsed': false,
      });

      return true;
    }).then((success) async {
      if (success) {
        await _logAction('INVENTORY_RESERVED', 'blood_inventory', inventoryId, {'requestId': requestId, 'units': units});
      }
      return success;
    });
  }

  Future<bool> releaseReservation(String inventoryId, String requestId, int units) async {
    return _db.runTransaction((transaction) async {
      DocumentReference invRef = _db.collection('blood_inventory').doc(inventoryId);
      DocumentReference reqRef = _db.collection('blood_requests').doc(requestId);

      DocumentSnapshot invSnapshot = await transaction.get(invRef);
      DocumentSnapshot reqSnapshot = await transaction.get(reqRef);

      if (!invSnapshot.exists || !reqSnapshot.exists) return false;
      if (reqSnapshot['status'] != RequestStatus.reserved.name) return false;

      int available = invSnapshot['availableUnits'] ?? 0;
      int reserved = invSnapshot['reservedUnits'] ?? 0;

      if (reserved < units) return false;

      transaction.update(invRef, {
        'availableUnits': available + units,
        'reservedUnits': reserved - units,
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      transaction.update(reqRef, {
        'status': RequestStatus.cancelled.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Also cancel any pending delivery request
      QuerySnapshot delSnapshot = await _db.collection('delivery_requests')
          .where('bloodRequestId', isEqualTo: requestId)
          .where('status', isEqualTo: DeliveryStatus.pending.name)
          .get();
      
      for (var doc in delSnapshot.docs) {
        transaction.update(doc.reference, {
          'status': DeliveryStatus.cancelled.name,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      return true;
    }).then((success) async {
      if (success) {
        await _logAction('INVENTORY_RELEASED', 'blood_inventory', inventoryId, {'requestId': requestId, 'units': units});
      }
      return success;
    });
  }

  Future<bool> verifyPickup(String deliveryRequestId, String token) async {
    return _db.runTransaction((transaction) async {
      DocumentReference delRef = _db.collection('delivery_requests').doc(deliveryRequestId);
      DocumentSnapshot delSnapshot = await transaction.get(delRef);

      if (!delSnapshot.exists) return false;
      if (delSnapshot['pickupToken'] != token) return false;
      if (delSnapshot['pickupTokenUsed'] == true) return false; // Anti-replay
      if (delSnapshot['status'] != DeliveryStatus.assigned.name) return false;

      String bloodRequestId = delSnapshot['bloodRequestId'];
      DocumentReference reqRef = _db.collection('blood_requests').doc(bloodRequestId);
      
      // Get inventory to move reserved to dispatched
      String bloodBankId = delSnapshot['bloodBankId'];
      String bloodGroup = delSnapshot['bloodGroup'];
      String component = delSnapshot['component'];
      
      QuerySnapshot invSnapshot = await _db.collection('blood_inventory')
          .where('bloodBankId', isEqualTo: bloodBankId)
          .where('bloodGroup', isEqualTo: bloodGroup)
          .where('component', isEqualTo: component)
          .limit(1)
          .get();

      if (invSnapshot.docs.isNotEmpty) {
        DocumentReference invRef = invSnapshot.docs.first.reference;
        int reserved = invSnapshot.docs.first['reservedUnits'] ?? 0;
        int dispatched = invSnapshot.docs.first['dispatchedUnits'] ?? 0;
        int units = delSnapshot['units'] ?? 0;

        transaction.update(invRef, {
          'reservedUnits': max(0, reserved - units),
          'dispatchedUnits': dispatched + units,
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      }

      transaction.update(delRef, {
        'status': DeliveryStatus.pickedUp.name,
        'pickupTokenUsed': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      transaction.update(reqRef, {
        'status': RequestStatus.outForDelivery.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return true;
    }).then((success) async {
      if (success) {
        await _logAction('PICKUP_VERIFIED', 'delivery_requests', deliveryRequestId, {});
      }
      return success;
    });
  }

  Future<bool> verifyDelivery(String deliveryRequestId, String token) async {
    return _db.runTransaction((transaction) async {
      DocumentReference delRef = _db.collection('delivery_requests').doc(deliveryRequestId);
      DocumentSnapshot delSnapshot = await transaction.get(delRef);

      if (!delSnapshot.exists) return false;
      if (delSnapshot['deliveryToken'] != token) return false;
      if (delSnapshot['deliveryTokenUsed'] == true) return false; // Anti-replay
      if (delSnapshot['status'] != DeliveryStatus.pickedUp.name) return false;

      String bloodRequestId = delSnapshot['bloodRequestId'];
      DocumentReference reqRef = _db.collection('blood_requests').doc(bloodRequestId);

      transaction.update(delRef, {
        'status': DeliveryStatus.delivered.name,
        'deliveryTokenUsed': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      transaction.update(reqRef, {
        'status': RequestStatus.completed.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update partner stats
      String? partnerId = delSnapshot['assignedPartnerId'];
      if (partnerId != null) {
        DocumentReference partnerRef = _db.collection('partners').doc(partnerId);
        DocumentSnapshot partnerSnapshot = await transaction.get(partnerRef);
        if (partnerSnapshot.exists) {
          int completed = partnerSnapshot['completedDeliveries'] ?? 0;
          transaction.update(partnerRef, {
            'completedDeliveries': completed + 1,
            'currentDelivery': null,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      return true;
    }).then((success) async {
      if (success) {
        await _logAction('DELIVERY_VERIFIED', 'delivery_requests', deliveryRequestId, {});
      }
      return success;
    });
  }

  // --- Blood Requests ---
  Stream<List<BloodRequest>> getRequests({String? bloodBankId}) {
    Query query = _db.collection('blood_requests');
    if (bloodBankId != null) {
      query = query.where('bloodBankId', isEqualTo: bloodBankId);
    }
    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => BloodRequest.fromFirestore(doc)).toList());
  }

  Future<void> updateRequestStatus(String requestId, RequestStatus status) async {
    await _db.collection('blood_requests').doc(requestId).update({
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _logAction('REQUEST_STATUS_UPDATED', 'blood_requests', requestId, {'status': status.name});
  }

  // --- Delivery Management ---
  Stream<List<DeliveryRequest>> getDeliveryRequests({String? bloodBankId}) {
    Query query = _db.collection('delivery_requests');
    if (bloodBankId != null) {
      query = query.where('bloodBankId', isEqualTo: bloodBankId);
    }
    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => DeliveryRequest.fromFirestore(doc)).toList());
  }

  Future<bool> assignPartner(String deliveryRequestId, String partnerId) async {
    return _db.runTransaction((transaction) async {
      DocumentReference delRef = _db.collection('delivery_requests').doc(deliveryRequestId);
      DocumentReference partnerRef = _db.collection('partners').doc(partnerId);

      DocumentSnapshot delSnapshot = await transaction.get(delRef);
      DocumentSnapshot partnerSnapshot = await transaction.get(partnerRef);

      if (!delSnapshot.exists || !partnerSnapshot.exists) return false;
      if (delSnapshot['assignedPartnerId'] != null) return false;
      if (partnerSnapshot['verificationStatus'] != PartnerVerificationStatus.verified.name) return false;

      transaction.update(delRef, {
        'assignedPartnerId': partnerId,
        'status': DeliveryStatus.assigned.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      transaction.update(partnerRef, {
        'currentDelivery': deliveryRequestId,
      });

      return true;
    }).then((success) async {
      if (success) {
        await _logAction('PARTNER_ASSIGNED', 'delivery_requests', deliveryRequestId, {'partnerId': partnerId});
      }
      return success;
    });
  }

  // --- Hospital Management ---
  Stream<List<Hospital>> getHospitals() {
    return _db.collection('hospitals').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Hospital.fromFirestore(doc)).toList());
  }

  Future<void> addHospital(Hospital hospital) async {
    await _db.collection('hospitals').add(hospital.toMap());
    await _logAction('HOSPITAL_ADDED', 'hospitals', '', hospital.toMap());
  }

  Future<void> updateHospital(String hospitalId, Map<String, dynamic> data) async {
    await _db.collection('hospitals').doc(hospitalId).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _logAction('HOSPITAL_UPDATED', 'hospitals', hospitalId, data);
  }

  // --- Partner Management ---
  Stream<List<Partner>> getPartners() {
    return _db.collection('partners').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Partner.fromFirestore(doc)).toList());
  }

  Future<void> updatePartnerVerification(String partnerId, PartnerVerificationStatus status) async {
    await _db.collection('partners').doc(partnerId).update({
      'verificationStatus': status.name,
    });
    await _logAction('PARTNER_VERIFICATION_UPDATED', 'partners', partnerId, {'status': status.name});
  }

  // --- Blood Bank Management ---
  Future<BloodBank?> getBloodBankByUid(String uid) async {
    var snapshot = await _db.collection('blood_banks').where('ownerUid', isEqualTo: uid).limit(1).get();
    if (snapshot.docs.isEmpty) return null;
    return BloodBank.fromFirestore(snapshot.docs.first);
  }

  Stream<List<BloodBank>> getBloodBanks() {
    return _db.collection('blood_banks').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => BloodBank.fromFirestore(doc)).toList());
  }

  Future<void> updateBloodBankStatus(String bankId, String status) async {
    await _db.collection('blood_banks').doc(bankId).update({
      'verificationStatus': status,
    });
    await _logAction('BLOOD_BANK_STATUS_UPDATED', 'blood_banks', bankId, {'status': status});
  }

  // --- Statistics ---
  Future<Map<String, dynamic>> getAdminStats() async {
    var bloodBanks = await _db.collection('blood_banks').get();
    var hospitals = await _db.collection('hospitals').get();
    var requests = await _db.collection('blood_requests').get();
    var inventory = await _db.collection('blood_inventory').get();
    
    int totalUnits = 0;
    for (var doc in inventory.docs) {
      totalUnits += (doc['availableUnits'] as int? ?? 0);
    }

    return {
      'totalBloodBanks': bloodBanks.size,
      'verifiedBloodBanks': bloodBanks.docs.where((d) => d['verificationStatus'] == 'verified').length,
      'totalHospitals': hospitals.size,
      'activeRequests': requests.docs.where((d) => d['status'] != 'delivered' && d['status'] != 'cancelled').length,
      'emergencyRequests': requests.docs.where((d) => d['isEmergency'] == true).length,
      'totalInventoryUnits': totalUnits,
    };
  }

  // --- Inventory Alerts ---
  Future<List<BloodInventory>> getLowStockInventory(String bloodBankId, int threshold) async {
    QuerySnapshot snapshot = await _db
        .collection('blood_inventory')
        .where('bloodBankId', isEqualTo: bloodBankId)
        .where('availableUnits', isLessThanOrEqualTo: threshold)
        .get();
    return snapshot.docs.map((doc) => BloodInventory.fromFirestore(doc)).toList();
  }

  Future<List<BloodInventory>> getExpiringInventory(String bloodBankId, int days) async {
    DateTime now = DateTime.now();
    DateTime thresholdDate = now.add(Duration(days: days));
    
    QuerySnapshot snapshot = await _db
        .collection('blood_inventory')
        .where('bloodBankId', isEqualTo: bloodBankId)
        .where('expiryDate', isLessThanOrEqualTo: Timestamp.fromDate(thresholdDate))
        .get();
    
    return snapshot.docs.map((doc) => BloodInventory.fromFirestore(doc)).toList();
  }

  // --- QR & Security ---
  String _generateSecureToken() {
    final random = Random.secure();
    const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List.generate(16, (index) => chars[random.nextInt(chars.length)]).join();
  }

  Future<bool> verifyQRToken(String deliveryRequestId, String token, bool isPickup) async {
    DocumentSnapshot doc = await _db.collection('delivery_requests').doc(deliveryRequestId).get();
    if (!doc.exists) return false;

    String? expectedToken = isPickup ? doc['pickupToken'] : doc['deliveryToken'];
    bool isUsed = isPickup ? (doc['pickupTokenUsed'] ?? false) : (doc['deliveryTokenUsed'] ?? false);
    
    if (expectedToken == null || expectedToken != token || isUsed) return false;

    return true;
  }
}
