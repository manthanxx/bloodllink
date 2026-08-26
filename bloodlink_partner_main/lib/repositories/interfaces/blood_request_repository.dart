import '../../models/blood_request_model.dart';

abstract class BloodRequestRepository {
  Future<void> createBloodRequest(BloodRequestModel request);
  Future<List<BloodRequestModel>> getHospitalRequests(String hospitalId);
  Stream<List<BloodRequestModel>> getHospitalRequestsStream(String hospitalId);
  Future<BloodRequestModel?> getRequestById(String requestId);
}
