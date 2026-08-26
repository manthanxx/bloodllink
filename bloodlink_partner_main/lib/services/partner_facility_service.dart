import 'package:flutter/foundation.dart';
import '../models/partner_facility_model.dart';
import '../repositories/interfaces/partner_facility_repository.dart';

class PartnerFacilityService extends ChangeNotifier {
  final PartnerFacilityRepository _repository;

  PartnerFacilityService(this._repository);

  List<PartnerFacilityModel> _facilities = [];
  bool _isLoading = false;
  String? _error;

  List<PartnerFacilityModel> get facilities => _facilities;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchFacilities() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _facilities = await _repository.getFacilities();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<PartnerFacilityModel?> getFacility(String id) async {
    return await _repository.getFacilityById(id);
  }
}
