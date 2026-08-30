import 'package:cloud_firestore/cloud_firestore.dart';

/// Thin, typed-ish wrapper around [FirebaseFirestore].
///
/// Repositories use this for the live-data path; while
/// `AppConstants.useMockBackend` is true the repositories never call it, but it
/// is written against the real API so switching over is a one-line change per
/// repository.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore}) : _injected = firestore;

  // Resolved lazily so `FirebaseFirestore.instance` is never touched while
  // running on the mock backend (it throws without a configured Firebase app).
  final FirebaseFirestore? _injected;
  FirebaseFirestore get _db => _injected ?? FirebaseFirestore.instance;

  FirebaseFirestore get raw => _db;

  CollectionReference<Map<String, dynamic>> col(String path) =>
      _db.collection(path);

  DocumentReference<Map<String, dynamic>> doc(String path) => _db.doc(path);

  Future<Map<String, dynamic>?> getDoc(String path) async {
    final snap = await _db.doc(path).get();
    if (!snap.exists) return null;
    return {...?snap.data(), 'id': snap.id};
  }

  Future<List<Map<String, dynamic>>> getList(
    String collection, {
    Query<Map<String, dynamic>> Function(Query<Map<String, dynamic>> q)? query,
  }) async {
    Query<Map<String, dynamic>> q = _db.collection(collection);
    if (query != null) q = query(q);
    final snap = await q.get();
    return snap.docs.map((d) => {...d.data(), 'id': d.id}).toList();
  }

  Stream<Map<String, dynamic>?> streamDoc(String path) {
    return _db.doc(path).snapshots().map((snap) {
      if (!snap.exists) return null;
      return {...?snap.data(), 'id': snap.id};
    });
  }

  Stream<List<Map<String, dynamic>>> streamList(
    String collection, {
    Query<Map<String, dynamic>> Function(Query<Map<String, dynamic>> q)? query,
  }) {
    Query<Map<String, dynamic>> q = _db.collection(collection);
    if (query != null) q = query(q);
    return q.snapshots().map(
          (snap) => snap.docs.map((d) => {...d.data(), 'id': d.id}).toList(),
        );
  }

  Future<void> setDoc(String path, Map<String, dynamic> data,
          {bool merge = true}) =>
      _db.doc(path).set(data, SetOptions(merge: merge));

  Future<String> addDoc(String collection, Map<String, dynamic> data) async {
    final ref = await _db.collection(collection).add(data);
    return ref.id;
  }

  Future<void> updateDoc(String path, Map<String, dynamic> data) =>
      _db.doc(path).update(data);

  Future<void> deleteDoc(String path) => _db.doc(path).delete();

  String newId(String collection) => _db.collection(collection).doc().id;

  FieldValue get serverTime => FieldValue.serverTimestamp();
}
