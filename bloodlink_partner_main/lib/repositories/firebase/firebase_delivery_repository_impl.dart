import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/delivery_model.dart';
import '../../models/location_model.dart';
import '../interfaces/delivery_repository.dart';

class FirebaseDeliveryRepositoryImpl implements DeliveryRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<List<DeliveryModel>> getDeliveryRequests() async {
    final snapshot = await _firestore
        .collection('delivery_requests')
        .where('status', isEqualTo: 'requested')
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => _mapToDelivery(doc.data(), doc.id)).toList();
  }

  @override
  Stream<List<DeliveryModel>> getDeliveryRequestsStream() {
    return _firestore
        .collection('delivery_requests')
        .where('status', isEqualTo: 'requested')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => _mapToDelivery(doc.data(), doc.id)).toList());
  }

  @override
  Future<DeliveryModel?> getActiveDelivery(String partnerId) async {
    final snapshot = await _firestore
        .collection('delivery_requests')
        .where('assignedPartnerId', isEqualTo: partnerId)
        .where('status', whereIn: [
          'accepted',
          'arrivingAtPickup',
          'atPickup',
          'collected',
          'outForDelivery',
          'arrivedAtDestination'
        ])
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return _mapToDelivery(snapshot.docs.first.data(), snapshot.docs.first.id);
  }

  @override
  Stream<DeliveryModel?> getActiveDeliveryStream(String partnerId) {
    return _firestore
        .collection('delivery_requests')
        .where('assignedPartnerId', isEqualTo: partnerId)
        .where('status', whereIn: [
          'accepted',
          'arrivingAtPickup',
          'atPickup',
          'collected',
          'outForDelivery',
          'arrivedAtDestination'
        ])
        .limit(1)
        .snapshots()
        .map((snapshot) => snapshot.docs.isEmpty
            ? null
            : _mapToDelivery(snapshot.docs.first.data(), snapshot.docs.first.id));
  }

  @override
  Future<List<DeliveryModel>> getDeliveryHistory(String partnerId) async {
    final snapshot = await _firestore
        .collection('delivery_requests')
        .where('assignedPartnerId', isEqualTo: partnerId)
        .where('status', whereIn: ['delivered', 'cancelled'])
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => _mapToDelivery(doc.data(), doc.id)).toList();
  }

  @override
  Future<void> updateDeliveryStatus(String deliveryId, DeliveryStatus status) async {
    final docRef = _firestore.collection('delivery_requests').doc(deliveryId);
    
    await _firestore.runTransaction((transaction) async {
      final doc = await transaction.get(docRef);
      if (!doc.exists) throw Exception("Delivery request not found");

      final data = doc.data()!;
      final currentStatusStr = data['status'] ?? 'requested';
      final currentStatus = DeliveryStatus.values.firstWhere(
        (e) => e.name == currentStatusStr,
        orElse: () => DeliveryStatus.requested,
      );

      // Basic transition validation
      if (!_isValidTransition(currentStatus, status)) {
        throw Exception("Invalid status transition from ${currentStatus.name} to ${status.name}");
      }

      final Map<String, dynamic> updates = {
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (status == DeliveryStatus.accepted) {
        updates['acceptedAt'] = FieldValue.serverTimestamp();
      } else if (status == DeliveryStatus.collected) {
        updates['pickedUpAt'] = FieldValue.serverTimestamp();
      } else if (status == DeliveryStatus.delivered) {
        updates['deliveredAt'] = FieldValue.serverTimestamp();
      }

      transaction.update(docRef, updates);

      // Audit log
      final eventType = _getEventTypeFromStatus(status);
      if (eventType != null) {
        final eventDoc = _firestore.collection('delivery_events').doc();
        transaction.set(eventDoc, {
          'deliveryRequestId': deliveryId,
          'bloodRequestId': data['bloodRequestId'],
          'partnerId': data['assignedPartnerId'],
          'hospitalId': data['hospitalId'],
          'eventType': eventType,
          'timestamp': FieldValue.serverTimestamp(),
          'actorUid': data['assignedPartnerId'], 
          'actorRole': 'partner',
        });
      }
    });
  }

  String? _getEventTypeFromStatus(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.accepted: return 'PARTNER_ACCEPTED';
      case DeliveryStatus.collected: return 'BLOOD_COLLECTED';
      case DeliveryStatus.outForDelivery: return 'DELIVERY_STARTED';
      case DeliveryStatus.delivered: return 'DELIVERY_COMPLETED';
      case DeliveryStatus.cancelled: return 'DELIVERY_CANCELLED';
      default: return null;
    }
  }

  @override
  Future<DeliveryModel?> getDeliveryDetails(String deliveryId) async {
    final doc = await _firestore.collection('delivery_requests').doc(deliveryId).get();
    if (!doc.exists) return null;
    return _mapToDelivery(doc.data()!, doc.id);
  }

  bool _isValidTransition(DeliveryStatus from, DeliveryStatus to) {
    if (to == DeliveryStatus.cancelled) return from != DeliveryStatus.delivered;

    switch (from) {
      case DeliveryStatus.requested:
        return to == DeliveryStatus.accepted;
      case DeliveryStatus.accepted:
        return to == DeliveryStatus.arrivingAtPickup;
      case DeliveryStatus.arrivingAtPickup:
        return to == DeliveryStatus.atPickup;
      case DeliveryStatus.atPickup:
        return to == DeliveryStatus.collected;
      case DeliveryStatus.collected:
        return to == DeliveryStatus.outForDelivery;
      case DeliveryStatus.outForDelivery:
        return to == DeliveryStatus.arrivedAtDestination;
      case DeliveryStatus.arrivedAtDestination:
        return to == DeliveryStatus.delivered;
      case DeliveryStatus.delivered:
        return false;
      default:
        return false;
    }
  }

  @override
  Future<void> acceptDelivery(String deliveryId, String partnerId) async {
    return _firestore.runTransaction((transaction) async {
      final requestDoc = _firestore.collection('delivery_requests').doc(deliveryId);
      final partnerDoc = _firestore.collection('partners').doc(partnerId);

      final requestSnapshot = await transaction.get(requestDoc);
      final partnerSnapshot = await transaction.get(partnerDoc);

      if (!requestSnapshot.exists) throw Exception("Delivery request not found");
      if (!partnerSnapshot.exists) throw Exception("Partner profile not found");

      final requestData = requestSnapshot.data()!;
      final partnerData = partnerSnapshot.data()!;

      if (requestData['status'] != 'requested' || requestData['assignedPartnerId'] != null) {
        throw Exception("Delivery is no longer available.");
      }

      if (partnerData['verificationStatus'] != 'verified') {
        throw Exception("Partner is not verified.");
      }

      if (partnerData['availabilityStatus'] != 'online') {
        throw Exception("Partner is not online.");
      }

      transaction.update(requestDoc, {
        'assignedPartnerId': partnerId,
        'status': 'accepted',
        'acceptedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      transaction.update(partnerDoc, {
        'availabilityStatus': 'busy',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Audit log
      final eventDoc = _firestore.collection('delivery_events').doc();
      transaction.set(eventDoc, {
        'deliveryRequestId': deliveryId,
        'bloodRequestId': requestData['bloodRequestId'],
        'partnerId': partnerId,
        'hospitalId': requestData['hospitalId'],
        'eventType': 'PARTNER_ACCEPTED',
        'timestamp': FieldValue.serverTimestamp(),
        'actorUid': partnerId,
        'actorRole': 'partner',
      });
    });
  }

  @override
  Future<void> verifyPickup(String deliveryId, String partnerId, String token) async {
    final tokenSnapshot = await _firestore
        .collection('verification_tokens')
        .where('token', isEqualTo: token)
        .where('purpose', isEqualTo: 'pickup')
        .where('deliveryRequestId', isEqualTo: deliveryId)
        .limit(1)
        .get();

    if (tokenSnapshot.docs.isEmpty) throw Exception("Invalid verification for this delivery.");

    final tokenDoc = tokenSnapshot.docs.first;
    final tokenData = tokenDoc.data();

    if (tokenData['usedAt'] != null) throw Exception("Verification already used.");
    
    final expiresAt = (tokenData['expiresAt'] as Timestamp).toDate();
    if (DateTime.now().isAfter(expiresAt)) throw Exception("Verification expired.");

    return _firestore.runTransaction((transaction) async {
      final requestDoc = _firestore.collection('delivery_requests').doc(deliveryId);
      final requestSnapshot = await transaction.get(requestDoc);
      
      if (!requestSnapshot.exists) throw Exception("Request not found");
      if (requestSnapshot.data()?['assignedPartnerId'] != partnerId) throw Exception("Not assigned to this partner");
      if (requestSnapshot.data()?['status'] != 'atPickup') throw Exception("Invalid status for pickup verification");

      transaction.update(requestDoc, {
        'status': 'collected',
        'pickedUpAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      transaction.update(tokenDoc.reference, {
        'usedAt': FieldValue.serverTimestamp(),
        'usedBy': partnerId,
      });

      // Audit log
      final eventDoc = _firestore.collection('delivery_events').doc();
      transaction.set(eventDoc, {
        'deliveryRequestId': deliveryId,
        'bloodRequestId': requestSnapshot.data()?['bloodRequestId'],
        'partnerId': partnerId,
        'hospitalId': requestSnapshot.data()?['hospitalId'],
        'eventType': 'PICKUP_VERIFIED',
        'timestamp': FieldValue.serverTimestamp(),
        'actorUid': partnerId,
        'actorRole': 'partner',
        'verificationId': tokenDoc.id,
      });
    });
  }

  @override
  Future<void> verifyDelivery(String deliveryId, String partnerId, String token) async {
    final tokenSnapshot = await _firestore
        .collection('verification_tokens')
        .where('token', isEqualTo: token)
        .where('purpose', isEqualTo: 'delivery')
        .where('deliveryRequestId', isEqualTo: deliveryId)
        .limit(1)
        .get();

    if (tokenSnapshot.docs.isEmpty) throw Exception("Invalid verification for this delivery.");

    final tokenDoc = tokenSnapshot.docs.first;
    final tokenData = tokenDoc.data();

    if (tokenData['usedAt'] != null) throw Exception("Verification already used.");
    
    final expiresAt = (tokenData['expiresAt'] as Timestamp).toDate();
    if (DateTime.now().isAfter(expiresAt)) throw Exception("Verification expired.");

    return _firestore.runTransaction((transaction) async {
      final requestDoc = _firestore.collection('delivery_requests').doc(deliveryId);
      final partnerDoc = _firestore.collection('partners').doc(partnerId);
      
      final requestSnapshot = await transaction.get(requestDoc);
      
      if (!requestSnapshot.exists) throw Exception("Request not found");
      if (requestSnapshot.data()?['assignedPartnerId'] != partnerId) throw Exception("Not assigned to this partner");
      if (requestSnapshot.data()?['status'] != 'arrivedAtDestination') throw Exception("Invalid status for delivery verification");

      transaction.update(requestDoc, {
        'status': 'delivered',
        'deliveredAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      transaction.update(partnerDoc, {
        'availabilityStatus': 'online',
        'completedDeliveries': FieldValue.increment(1),
        'totalDeliveries': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      transaction.update(tokenDoc.reference, {
        'usedAt': FieldValue.serverTimestamp(),
        'usedBy': partnerId,
      });

      // Audit log
      final eventDoc = _firestore.collection('delivery_events').doc();
      transaction.set(eventDoc, {
        'deliveryRequestId': deliveryId,
        'bloodRequestId': requestSnapshot.data()?['bloodRequestId'],
        'partnerId': partnerId,
        'hospitalId': requestSnapshot.data()?['hospitalId'],
        'eventType': 'DELIVERY_COMPLETED',
        'timestamp': FieldValue.serverTimestamp(),
        'actorUid': partnerId,
        'actorRole': 'partner',
        'verificationId': tokenDoc.id,
      });
    });
  }

  DeliveryModel _mapToDelivery(Map<String, dynamic> data, String id) {
    return DeliveryModel(
      id: id,
      bloodRequestId: data['bloodRequestId'] ?? '',
      hospitalId: data['hospitalId'] ?? '',
      bloodBankId: data['bloodBankId'] ?? '',
      assignedPartnerId: data['assignedPartnerId'],
      bloodGroup: data['bloodGroup'] ?? '',
      component: data['component'] ?? '',
      quantity: data['units'] ?? data['quantity'] ?? '',
      priority: _mapPriority(data['priority']),
      pickupLocation: _mapLocation(data['pickupLocation']),
      destinationLocation: _mapLocation(data['destinationLocation']),
      distance: data['distance'] ?? '',
      estimatedTime: data['estimatedTime'] ?? '',
      status: _mapStatus(data['status']),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      acceptedAt: (data['acceptedAt'] as Timestamp?)?.toDate(),
      pickedUpAt: (data['pickedUpAt'] as Timestamp?)?.toDate() ?? (data['collectedAt'] as Timestamp?)?.toDate(),
      deliveredAt: (data['deliveredAt'] as Timestamp?)?.toDate(),
    );
  }

  DeliveryPriority _mapPriority(String? priority) {
    switch (priority) {
      case 'urgent': return DeliveryPriority.urgent;
      case 'emergency': return DeliveryPriority.emergency;
      default: return DeliveryPriority.normal;
    }
  }

  DeliveryStatus _mapStatus(String? status) {
    return DeliveryStatus.values.firstWhere(
      (e) => e.name == status,
      orElse: () => DeliveryStatus.requested,
    );
  }

  LocationModel _mapLocation(Map<String, dynamic>? data) {
    if (data == null) {
      return const LocationModel(
        name: '',
        address: '',
        latitude: 0,
        longitude: 0,
      );
    }
    return LocationModel(
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
