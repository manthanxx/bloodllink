import 'dart:convert';
import 'package:bloodlink/services/firestore_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class QRService {
  final FirestoreService _firestoreService;
  final Uuid _uuid = const Uuid();

  QRService(this._firestoreService);

  Future<Map<String, dynamic>> generateVerificationToken({
    required String requestId,
    required String requesterUid,
    required String purpose,
    Duration expiry = const Duration(minutes: 15),
  }) async {
    final token = _uuid.v4();
    final nonce = _uuid.v4();
    final expiresAt = DateTime.now().add(expiry);

    final tokenData = {
      'token': token,
      'requestId': requestId,
      'requesterUid': requesterUid,
      'purpose': purpose,
      'nonce': nonce,
      'expiresAt': Timestamp.fromDate(expiresAt),
      'createdAt': FieldValue.serverTimestamp(),
      'usedAt': null,
      'usedBy': null,
    };

    await _firestoreService.setData(
      path: 'verification_tokens/$token',
      data: tokenData,
    );

    // Return the data that will be encoded in the QR code
    return {
      't': token,
      'r': requestId,
      'p': purpose,
      'e': expiresAt.millisecondsSinceEpoch,
      'n': nonce,
    };
  }

  String encodeQRData(Map<String, dynamic> data) {
    return jsonEncode(data);
  }
}
