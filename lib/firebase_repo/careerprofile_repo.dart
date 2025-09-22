import 'package:cloud_firestore/cloud_firestore.dart';

class CareerProfileRepository {
  final FirebaseFirestore _firestore;
  CareerProfileRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('career')
        .doc('profile');
  }

  Future<void> upsert({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    await _doc(uid).set(
      {
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<Map<String, dynamic>?> fetch(String uid) async {
    final snap = await _doc(uid).get();
    return snap.data();
  }
}
