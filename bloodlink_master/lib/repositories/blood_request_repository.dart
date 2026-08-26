import 'package:bloodlink/core/constants/app_constants.dart';
import 'package:bloodlink/models/blood_request_model.dart';
import 'package:bloodlink/services/firestore_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BloodRequestRepository {
  final FirestoreService _firestoreService;

  BloodRequestRepository(this._firestoreService);

  Future<void> createRequest(BloodRequestModel request) async {
    final docRef = FirebaseFirestore.instance.collection(AppConstants.bloodRequestsCollection).doc();
    await _firestoreService.setData(
      path: '${AppConstants.bloodRequestsCollection}/${docRef.id}',
      data: request.toFirestore(),
    );
  }

  Stream<List<BloodRequestModel>> watchUserRequests(String userId) {
    return _firestoreService.collectionStream(
      path: AppConstants.bloodRequestsCollection,
      queryBuilder: (query) => query
          .where('requesterUid', isEqualTo: userId)
          .orderBy('createdAt', descending: true),
    ).map((snapshot) => snapshot.docs
        .map((doc) => BloodRequestModel.fromFirestore(doc))
        .toList());
  }

  Stream<List<BloodRequestModel>> watchAllActiveRequests() {
    return _firestoreService.collectionStream(
      path: AppConstants.bloodRequestsCollection,
      queryBuilder: (query) => query
          .where('status', isEqualTo: 'pending')
          .orderBy('createdAt', descending: true),
    ).map((snapshot) => snapshot.docs
        .map((doc) => BloodRequestModel.fromFirestore(doc))
        .toList());
  }

  Stream<BloodRequestModel?> watchRequest(String requestId) {
    return _firestoreService.documentStream(
      path: '${AppConstants.bloodRequestsCollection}/$requestId',
    ).map((doc) {
      if (doc.exists) {
        return BloodRequestModel.fromFirestore(doc);
      }
      return null;
    });
  }

  Future<void> updateRequestStatus(String requestId, String status) async {
    await _firestoreService.updateData(
      path: '${AppConstants.bloodRequestsCollection}/$requestId',
      data: {'status': status, 'updatedAt': FieldValue.serverTimestamp()},
    );
  }
}
