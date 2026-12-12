import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import 'models.dart';

/// All calls to Firebase in one place.
class Api {
  Api._();
  static final db = FirebaseFirestore.instance;
  static final fns = FirebaseFunctions.instanceFor(region: 'asia-south1');

  static Future<Map<String, dynamic>> call(String name, [Map<String, dynamic>? data]) async {
    final res = await fns.httpsCallable(name).call<Object?>(data ?? {});
    final v = res.data;
    return v is Map ? Map<String, dynamic>.from(v) : {};
  }

  // ----- families -----

  static Future<Profile?> profile(String id) async {
    try {
      final d = await db.doc('profiles/$id').get();
      return d.exists ? Profile.fromDoc(d) : null;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return null; // hidden or removed
      rethrow;
    }
  }

  static const pageSize = 25;

  static Future<(List<Profile>, DocumentSnapshot?)> browsePage({
    required String gender,
    DocumentSnapshot? after,
  }) async {
    Query<Map<String, dynamic>> q = db
        .collection('profiles')
        .where('status', isEqualTo: 'active')
        .where('gender', isEqualTo: gender)
        .orderBy('createdAt', descending: true)
        .limit(pageSize);
    if (after != null) q = q.startAfterDocument(after);
    final snap = await q.get();
    final last = snap.docs.length < pageSize ? null : snap.docs.last;
    return (snap.docs.map(Profile.fromDoc).toList(), last);
  }

  static Stream<List<Interest>> interestsReceived(String uid) => db
      .collection('interests')
      .where('toUid', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Interest.fromDoc).toList());

  static Stream<List<Interest>> interestsSent(String uid) => db
      .collection('interests')
      .where('fromUid', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Interest.fromDoc).toList());

  static Future<Map<String, dynamic>> sendInterest(String toProfileId) =>
      call('sendInterest', {'toProfileId': toProfileId});
  static Future<void> respondInterest(String id, bool accept) =>
      call('respondInterest', {'id': id, 'accept': accept});
  static Future<void> cancelInterest(String id) => call('cancelInterest', {'id': id});

  static Future<void> report(String reporterUid, String profileId, String reason, String details) =>
      db.collection('reports').add({
        'reporterUid': reporterUid,
        'profileId': profileId,
        'reason': reason,
        'details': details,
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
      });

  static Future<void> setBlocked(String uid, List<String> ids) =>
      db.doc('users/$uid').update({'blockedProfileIds': ids});

  static Stream<AppConfig> config() =>
      db.doc('config/app').snapshots().map((d) => AppConfig(d.data() ?? {}));

  // ----- Rishta Coordinator -----

  static Stream<List<Profile>> allProfiles() => db
      .collection('profiles')
      .orderBy('createdAt', descending: true)
      .limit(1000)
      .snapshots()
      .map((s) => s.docs.map(Profile.fromDoc).toList());

  static Future<Map<String, dynamic>> privateOf(String profileId) async =>
      (await db.doc('private/$profileId').get()).data() ?? {};

  static Stream<List<Interest>> acceptedInterests() => db
      .collection('interests')
      .where('status', isEqualTo: 'accepted')
      .orderBy('createdAt', descending: true)
      .limit(200)
      .snapshots()
      .map((s) => s.docs.map(Interest.fromDoc).toList());

  static Stream<int> pendingInterestCount() => db
      .collection('interests')
      .where('status', isEqualTo: 'pending')
      .snapshots()
      .map((s) => s.size);

  static Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> openReports() => db
      .collection('reports')
      .where('status', isEqualTo: 'open')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs);
}
