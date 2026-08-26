import '../../models/delivery_model.dart';

abstract class DeliveryRepository {
  Future<List<DeliveryModel>> getDeliveryRequests();
  Stream<List<DeliveryModel>> getDeliveryRequestsStream();
  Future<DeliveryModel?> getActiveDelivery(String partnerId);
  Stream<DeliveryModel?> getActiveDeliveryStream(String partnerId);
  Future<List<DeliveryModel>> getDeliveryHistory(String partnerId);
  Future<void> updateDeliveryStatus(String deliveryId, DeliveryStatus status);
  Future<DeliveryModel?> getDeliveryDetails(String deliveryId);
  Future<void> acceptDelivery(String deliveryId, String partnerId);
  Future<void> verifyPickup(String deliveryId, String partnerId, String token);
  Future<void> verifyDelivery(String deliveryId, String partnerId, String token);
}
