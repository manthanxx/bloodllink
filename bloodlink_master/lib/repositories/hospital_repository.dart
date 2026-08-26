import 'package:bloodlink/core/constants/app_constants.dart';
import 'package:bloodlink/models/blood_bank_model.dart';
import 'package:bloodlink/models/hospital_model.dart';
import 'package:bloodlink/services/firestore_service.dart';

class HospitalRepository {
  final FirestoreService _firestoreService;

  HospitalRepository(this._firestoreService);

  Future<List<HospitalModel>> getHospitals() async {
    final snapshot = await _firestoreService.collectionStream(
      path: AppConstants.hospitalsCollection,
    ).first;
    return snapshot.docs
        .map((doc) => HospitalModel.fromFirestore(doc))
        .toList();
  }

  Future<List<BloodBankModel>> getBloodBanks() async {
    final snapshot = await _firestoreService.collectionStream(
      path: AppConstants.bloodBanksCollection,
    ).first;
    return snapshot.docs
        .map((doc) => BloodBankModel.fromFirestore(doc))
        .toList();
  }

  Stream<List<HospitalModel>> watchHospitals() {
    return _firestoreService.collectionStream(
      path: AppConstants.hospitalsCollection,
    ).map((snapshot) => snapshot.docs
        .map((doc) => HospitalModel.fromFirestore(doc))
        .toList());
  }

  Stream<List<BloodBankModel>> watchBloodBanks() {
    return _firestoreService.collectionStream(
      path: AppConstants.bloodBanksCollection,
    ).map((snapshot) => snapshot.docs
        .map((doc) => BloodBankModel.fromFirestore(doc))
        .toList());
  }
}
