import 'package:bloodlink/core/constants/app_constants.dart';
import 'package:bloodlink/models/user_model.dart';
import 'package:bloodlink/services/firestore_service.dart';

class UserRepository {
  final FirestoreService _firestoreService;

  UserRepository(this._firestoreService);

  Future<void> createUser(UserModel user) async {
    await _firestoreService.setData(
      path: '${AppConstants.usersCollection}/${user.uid}',
      data: user.toFirestore(),
    );
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _firestoreService.getDocument(
      path: '${AppConstants.usersCollection}/$uid',
    );
    if (doc.exists) {
      return UserModel.fromFirestore(doc);
    }
    return null;
  }

  Stream<UserModel?> watchUser(String uid) {
    return _firestoreService.documentStream(
      path: '${AppConstants.usersCollection}/$uid',
    ).map((doc) {
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    });
  }

  Future<void> updateUser(UserModel user) async {
    await _firestoreService.updateData(
      path: '${AppConstants.usersCollection}/${user.uid}',
      data: user.toFirestore(),
    );
  }
}
