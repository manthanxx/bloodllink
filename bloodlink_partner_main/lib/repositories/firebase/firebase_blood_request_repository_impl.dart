import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/blood_request_model.dart';
import '../interfaces/blood_request_repository.dart';

class FirebaseBloodRequestRepositoryImpl implements BloodRequestRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<void> createBloodRequest(BloodRequestModel request) async {
    await _firestore.collection('blood_requests').doc(request.id).set({
      'id': request.id,
      'hospitalId': request.hospitalId,
      'bloodGroup': request.bloodGroup,
      'component': request.component,
      'units': request.units,
      'priority': request.priority,
      'status': request.status.name,
      'createdAt': FieldValue.serverTimestamp(),
      'patientReference': request.patientReference,
    });
  }

  @override
  Future<List<BloodRequestModel>> getHospitalRequests(String hospitalId) async {
    final snapshot = await _firestore
        .collection('blood_requests')
        .where('hospitalId', isEqualTo: hospitalId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => _mapToRequest(doc.data(), doc.id)).toList();
  }

  @override
  Stream<List<BloodRequestModel>> getHospitalRequestsStream(String hospitalId) {
    return _firestore
        .collection('blood_requests')
        .where('hospitalId', isEqualTo: hospitalId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => _mapToRequest(doc.data(), doc.id)).toList());
  }

  @override
  Future<BloodRequestModel?> getRequestById(String requestId) async {
    final doc = await _firestore.collection('blood_requests').doc(requestId).get();
    if (!doc.exists) return null;
    return _mapToRequest(doc.data()!, doc.id);
  }

  BloodRequestModel _mapToRequest(Map<String, dynamic> data, String id) {
    return BloodRequestModel(
      id: id,
      hospitalId: data['hospitalId'] ?? '',
      bloodGroup: data['bloodGroup'] ?? '',
      component: data['component'] ?? '',
      units: data['units'] ?? '',
      priority: data['priority'] ?? 'Normal',
      status: _mapStatus(data['status']),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      patientReference: data['patientReference'],
    );
  }

  BloodRequestStatus _mapStatus(String? status) {
    return BloodRequestStatus.values.firstWhere(
      (e) => e.name == status,
      orElse: () => BloodRequestStatus.requested,
    );
  }
}
