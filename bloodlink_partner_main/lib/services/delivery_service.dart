import 'dart:async';
import 'package:flutter/material.dart';
import '../models/delivery_model.dart';
import '../repositories/interfaces/delivery_repository.dart';

class DeliveryService extends ChangeNotifier {
  final DeliveryRepository _repository;
  List<DeliveryModel> _requests = [];
  DeliveryModel? _activeDelivery;
  List<DeliveryModel> _history = [];
  bool _isLoading = false;

  StreamSubscription? _requestsSubscription;
  StreamSubscription? _activeDeliverySubscription;

  DeliveryService(this._repository);

  List<DeliveryModel> get requests => _requests;
  DeliveryModel? get activeDelivery => _activeDelivery;
  List<DeliveryModel> get history => _history;
  bool get isLoading => _isLoading;

  void startListening(String partnerId) {
    _requestsSubscription?.cancel();
    _requestsSubscription = _repository.getDeliveryRequestsStream().listen((data) {
      _requests = data;
      notifyListeners();
    });

    _activeDeliverySubscription?.cancel();
    _activeDeliverySubscription = _repository.getActiveDeliveryStream(partnerId).listen((data) {
      _activeDelivery = data;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _requestsSubscription?.cancel();
    _activeDeliverySubscription?.cancel();
    super.dispose();
  }

  Future<void> fetchRequests() async {
    _isLoading = true;
    notifyListeners();

    _requests = await _repository.getDeliveryRequests();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchActiveDelivery(String partnerId) async {
    _activeDelivery = await _repository.getActiveDelivery(partnerId);
    notifyListeners();
  }

  Future<void> fetchHistory(String partnerId) async {
    _isLoading = true;
    notifyListeners();

    _history = await _repository.getDeliveryHistory(partnerId);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> acceptDelivery(String deliveryId, String partnerId) async {
    try {
      await _repository.acceptDelivery(deliveryId, partnerId);
    } catch (e) {
      debugPrint("Error accepting delivery: $e");
      rethrow;
    }
  }

  Future<void> verifyPickup(String deliveryId, String partnerId, String token) async {
    try {
      await _repository.verifyPickup(deliveryId, partnerId, token);
    } catch (e) {
      debugPrint("Error verifying pickup: $e");
      rethrow;
    }
  }

  Future<void> verifyDelivery(String deliveryId, String partnerId, String token) async {
    try {
      await _repository.verifyDelivery(deliveryId, partnerId, token);
    } catch (e) {
      debugPrint("Error verifying delivery: $e");
      rethrow;
    }
  }

  Future<void> updateStatus(String deliveryId, DeliveryStatus status) async {
    try {
      await _repository.updateDeliveryStatus(deliveryId, status);
      // The stream will handle updating the UI
    } catch (e) {
      debugPrint("Error updating status: $e");
      rethrow;
    }
  }
}
