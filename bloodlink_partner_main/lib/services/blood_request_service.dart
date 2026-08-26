import 'dart:async';
import 'package:flutter/material.dart';
import '../models/blood_request_model.dart';
import '../repositories/interfaces/blood_request_repository.dart';

class BloodRequestService extends ChangeNotifier {
  final BloodRequestRepository _repository;
  List<BloodRequestModel> _requests = [];
  bool _isLoading = false;

  StreamSubscription? _subscription;

  BloodRequestService(this._repository);

  List<BloodRequestModel> get requests => _requests;
  bool get isLoading => _isLoading;

  void startListening(String hospitalId) {
    _subscription?.cancel();
    _subscription = _repository.getHospitalRequestsStream(hospitalId).listen((data) {
      _requests = data;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> fetchRequests(String hospitalId) async {
    _isLoading = true;
    notifyListeners();
    _requests = await _repository.getHospitalRequests(hospitalId);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> createRequest(BloodRequestModel request) async {
    await _repository.createBloodRequest(request);
  }
}
