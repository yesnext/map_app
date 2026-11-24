import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_profile.dart';

class UserService {
  final FirebaseFirestore _firestore;

  UserService({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> createUserProfile(UserProfile profile) async {
    // debug
    // ignore: avoid_print
    print('UserService.createUserProfile: creating profile for ${profile.uid} (${profile.email})');
    try {
      await _firestore.collection('users').doc(profile.uid).set(profile.toMap());
      // ignore: avoid_print
      print('UserService.createUserProfile: created profile for ${profile.uid}');
    } catch (e) {
      // ignore: avoid_print
      print('UserService.createUserProfile: error creating profile for ${profile.uid}: $e');
      rethrow;
    }
  }

  Future<UserProfile?> getUserById(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserProfile.fromMap(doc.data()!);
  }

  Future<UserProfile?> findByEmail(String email) async {
    final emailLc = email.trim().toLowerCase();
    // debug
    // ignore: avoid_print
    print('UserService.findByEmail: searching for email=$emailLc');
    final q = await _firestore.collection('users').where('email', isEqualTo: emailLc).limit(1).get();
    // debug: print result size
    // ignore: avoid_print
    print('UserService.findByEmail: query returned ${q.docs.length} documents');
    if (q.docs.isEmpty) return null;
    return UserProfile.fromMap(q.docs.first.data());
  }

  Stream<UserProfile?> streamUser(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((s) => s.exists ? UserProfile.fromMap(s.data()!) : null);
  }

  Future<List<UserProfile>> listUsers({int limit = 50}) async {
    final q = await _firestore.collection('users').limit(limit).get();
    // ignore: avoid_print
    print('UserService.listUsers: found ${q.docs.length} users');
    return q.docs.map((d) => UserProfile.fromMap(d.data())).toList();
  }

  Future<void> updateLocation(String uid, double lat, double lng) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'lastLatitude': lat,
        'lastLongitude': lng,
      });
    } catch (e) {
      // ignore: avoid_print
      print('UserService.updateLocation: error updating location for $uid: $e');
    }
  }



  Future<void> updateProfile(String uid, {String? name, String? email, String? avatarUrl}) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (email != null) data['email'] = email;
    if (avatarUrl != null) data['avatarUrl'] = avatarUrl;

    if (data.isNotEmpty) {
      try {
        await _firestore.collection('users').doc(uid).update(data);
        // ignore: avoid_print
        print('UserService.updateProfile: updated profile for $uid');
      } catch (e) {
        // ignore: avoid_print
        print('UserService.updateProfile: error updating profile for $uid: $e');
        rethrow;
      }
    }
  }
}
