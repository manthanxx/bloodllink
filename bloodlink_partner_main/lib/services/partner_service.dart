import 'package:flutter/material.dart';
import '../models/partner_model.dart';
import '../repositories/interfaces/partner_repository.dart';

class PartnerService extends ChangeNotifier {
  final PartnerRepository _repository;
  PartnerModel? _currentPartner;
  bool _isLoading = false;

  PartnerService(this._repository);

  PartnerModel? get currentPartner => _currentPartner;
  bool get isLoading => _isLoading;

  Future<void> loadProfile(String partnerId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentPartner = await _repository.getPartnerProfile(partnerId);
    } catch (e) {
      debugPrint("Error loading profile: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateAvailabilityStatus(AvailabilityStatus status) async {
    if (_currentPartner == null) return;

    await _repository.updateAvailabilityStatus(_currentPartner!.id, status);
    _currentPartner = _currentPartner!.copyWith(availabilityStatus: status);
    notifyListeners();
  }

  Stream<PartnerModel?> getProfileStream(String partnerId) {
    return _repository.getPartnerProfileStream(partnerId);
  }

  Future<void> updateProfile(PartnerModel partner) async {
    _isLoading = true;
    notifyListeners();

    await _repository.updatePartnerProfile(partner);
    _currentPartner = partner;

    _isLoading = false;
    notifyListeners();
  }

  bool get isHospitalPartner => _currentPartner?.role == PartnerRole.hospitalPartner;
  bool get isDeliveryPartner => _currentPartner?.role == PartnerRole.deliveryPartner;
}
