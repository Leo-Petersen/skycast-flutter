import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  // Gets the current anonymous user's UID
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  // Shortcut to the user's saved_locations collection
  CollectionReference get _ref =>
      _db.collection('users').doc(_uid).collection('saved_locations');

  Future<void> saveLocation(Map<String, dynamic> weather) async {
    await _ref.doc(weather['city']).set({
      'city': weather['city'],
      'country': weather['country'],
      'latitude': weather['latitude'],
      'longitude': weather['longitude'],
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeLocation(String city) async {
    await _ref.doc(city).delete();
  }

  Future<bool> isLocationSaved(String city) async {
    final doc = await _ref.doc(city).get();
    return doc.exists;
  }

  // Stream so the saved list updates in real time
  Stream<List<Map<String, dynamic>>> getSavedLocations() {
    return _ref.orderBy('savedAt', descending: true).snapshots().map(
      (snap) => snap.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList(),
    );
  }
}