import 'package:bloodlink/services/firestore_service.dart';

class BloodInventoryRepository {
  final FirestoreService _firestoreService;

  BloodInventoryRepository(this._firestoreService);

  Stream<List<Map<String, dynamic>>> watchInventory(String bloodBankId) {
    return _firestoreService.collectionStream(
      path: 'blood_inventory',
      queryBuilder: (query) => query
          .where('bloodBankId', isEqualTo: bloodBankId),
    ).map((snapshot) => snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList());
  }
}
