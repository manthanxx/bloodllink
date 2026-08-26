import '../../core/utils/app_utils.dart';
import '../../models/delivery_model.dart';
import '../../models/location_model.dart';
import '../interfaces/delivery_repository.dart';

class MockDeliveryRepositoryImpl implements DeliveryRepository {
  final List<DeliveryModel> _mockRequests = [
    DeliveryModel(
      id: "REQ-001",
      bloodRequestId: "BR-001",
      hospitalId: "H-001",
      bloodBankId: "BB-001",
      bloodGroup: "O+",
      component: "Whole Blood",
      quantity: "2 Units",
      priority: DeliveryPriority.urgent,
      pickupLocation: LocationModel(
        name: "City Care Blood Bank",
        address: "45, Marine Drive, Mumbai",
        latitude: 18.9438,
        longitude: 72.8223,
      ),
      destinationLocation: LocationModel(
        name: "Sunrise Hospital",
        address: "12, Worli Naka, Mumbai",
        latitude: 19.0176,
        longitude: 72.8177,
      ),
      distance: "4.2 km",
      estimatedTime: "12 min",
      status: DeliveryStatus.requested,
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    DeliveryModel(
      id: "REQ-002",
      bloodRequestId: "BR-002",
      hospitalId: "H-002",
      bloodBankId: "BB-002",
      bloodGroup: "A-",
      component: "Platelets",
      quantity: "1 Unit",
      priority: DeliveryPriority.emergency,
      pickupLocation: LocationModel(
        name: "Red Cross Blood Center",
        address: "78, Churchgate, Mumbai",
        latitude: 18.9322,
        longitude: 72.8264,
      ),
      destinationLocation: LocationModel(
        name: "St. Jude Hospital",
        address: "56, Byculla, Mumbai",
        latitude: 18.9750,
        longitude: 72.8333,
      ),
      distance: "6.5 km",
      estimatedTime: "20 min",
      status: DeliveryStatus.requested,
      createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
    ),
  ];

  DeliveryModel? _activeDelivery;

  @override
  Future<List<DeliveryModel>> getDeliveryRequests() async {
    await AppUtils.mockDelay();
    return _mockRequests;
  }

  @override
  Stream<List<DeliveryModel>> getDeliveryRequestsStream() {
    return Stream.value(_mockRequests);
  }

  @override
  Future<DeliveryModel?> getActiveDelivery(String partnerId) async {
    await AppUtils.mockDelay();
    return _activeDelivery;
  }

  @override
  Stream<DeliveryModel?> getActiveDeliveryStream(String partnerId) {
    return Stream.value(_activeDelivery);
  }

  @override
  Future<List<DeliveryModel>> getDeliveryHistory(String partnerId) async {
    await AppUtils.mockDelay();
    return [
      DeliveryModel(
        id: "HIST-001",
        bloodRequestId: "BR-X",
        hospitalId: "H-X",
        bloodBankId: "BB-X",
        bloodGroup: "B+",
        component: "Plasma",
        quantity: "3 Units",
        priority: DeliveryPriority.normal,
        pickupLocation: LocationModel(
          name: "Global Blood Bank",
          address: "Andheri East, Mumbai",
          latitude: 19.1136,
          longitude: 72.8697,
        ),
        destinationLocation: LocationModel(
          name: "Metro Hospital",
          address: "Bandra West, Mumbai",
          latitude: 19.0596,
          longitude: 72.8295,
        ),
        distance: "8.0 km",
        estimatedTime: "25 min",
        status: DeliveryStatus.delivered,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        deliveredAt: DateTime.now().subtract(const Duration(days: 1, hours: 1)),
      ),
    ];
  }

  @override
  Future<void> updateDeliveryStatus(String deliveryId, DeliveryStatus status) async {
    await AppUtils.mockDelay();
    
    if (_activeDelivery?.id == deliveryId) {
      final currentStatus = _activeDelivery!.status;
      
      // Basic flow validation
      bool isValid = false;
      switch (status) {
        case DeliveryStatus.arrivingAtPickup:
          isValid = currentStatus == DeliveryStatus.accepted;
          break;
        case DeliveryStatus.atPickup:
          isValid = currentStatus == DeliveryStatus.arrivingAtPickup || currentStatus == DeliveryStatus.accepted;
          break;
        case DeliveryStatus.collected:
          isValid = currentStatus == DeliveryStatus.atPickup;
          break;
        case DeliveryStatus.outForDelivery:
          isValid = currentStatus == DeliveryStatus.collected;
          break;
        case DeliveryStatus.arrivedAtDestination:
          isValid = currentStatus == DeliveryStatus.outForDelivery;
          break;
        case DeliveryStatus.delivered:
          isValid = currentStatus == DeliveryStatus.arrivedAtDestination || currentStatus == DeliveryStatus.outForDelivery;
          break;
        case DeliveryStatus.cancelled:
          isValid = currentStatus != DeliveryStatus.delivered;
          break;
        default:
          isValid = true;
      }
      
      if (isValid) {
        _activeDelivery = _activeDelivery?.copyWith(
          status: status,
          pickedUpAt: status == DeliveryStatus.collected ? DateTime.now() : _activeDelivery?.pickedUpAt,
          deliveredAt: status == DeliveryStatus.delivered ? DateTime.now() : _activeDelivery?.deliveredAt,
        );
      }
    } else {
      final index = _mockRequests.indexWhere((r) => r.id == deliveryId);
      if (index != -1) {
        if (status == DeliveryStatus.accepted) {
          _activeDelivery = _mockRequests[index].copyWith(
            status: status, 
            acceptedAt: DateTime.now()
          );
          _mockRequests.removeAt(index);
        } else {
          _mockRequests[index] = _mockRequests[index].copyWith(status: status);
        }
      }
    }
  }

  @override
  Future<DeliveryModel?> getDeliveryDetails(String deliveryId) async {
    await AppUtils.mockDelay();
    if (_activeDelivery?.id == deliveryId) return _activeDelivery;
    
    try {
      return _mockRequests.firstWhere((r) => r.id == deliveryId);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> acceptDelivery(String deliveryId, String partnerId) async {
    await updateDeliveryStatus(deliveryId, DeliveryStatus.accepted);
  }

  @override
  Future<void> verifyPickup(String deliveryId, String partnerId, String token) async {
    await updateDeliveryStatus(deliveryId, DeliveryStatus.collected);
  }

  @override
  Future<void> verifyDelivery(String deliveryId, String partnerId, String token) async {
    await updateDeliveryStatus(deliveryId, DeliveryStatus.delivered);
  }
}
