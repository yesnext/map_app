import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/friend.dart';

class FriendsService {
  final FirebaseFirestore _firestore;

  FriendsService({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _friendsRef(String uid) => _firestore.collection('users').doc(uid).collection('friends');
  CollectionReference<Map<String, dynamic>> _friendRequestsRef(String uid) => _firestore.collection('users').doc(uid).collection('friendRequests');

  Stream<List<Friend>> streamFriends(String uid) {
    return _friendsRef(uid).snapshots().map((snap) => snap.docs.map((d) {
          final data = Map<String, dynamic>.from(d.data());
          data['friendUid'] = d.id;
          return Friend.fromMap(data);
        }).toList());
  }

  Future<void> sendRequest(String fromUid, String toUid) async {
    if (fromUid == toUid) {
      throw Exception('Cannot send friend request to yourself');
    }
    // debug
    // ignore: avoid_print
    print('FriendsService.sendRequest from=$fromUid to=$toUid');
    final now = DateTime.now().toIso8601String();
    // create outgoing record under sender's 'friends' collection
    await _friendsRef(fromUid).doc(toUid).set({'status': 'requested', 'since': now});
    // create incoming request under receiver's 'friendRequests' collection
    await _friendRequestsRef(toUid).doc(fromUid).set({'status': 'pending', 'since': now});
  }

  Future<void> acceptRequest(String currentUid, String fromUid) async {
    // debug
    // ignore: avoid_print
    print('FriendsService.acceptRequest current=$currentUid from=$fromUid');
    // create friend record for both and remove friendRequest
    final now = DateTime.now().toIso8601String();
    await _friendsRef(currentUid).doc(fromUid).set({'status': 'accepted', 'since': now});
    await _friendsRef(fromUid).doc(currentUid).set({'status': 'accepted', 'since': now});
    await _friendRequestsRef(currentUid).doc(fromUid).delete();
  }

  Future<void> declineRequest(String currentUid, String fromUid) async {
    // debug
    // ignore: avoid_print
    print('FriendsService.declineRequest current=$currentUid from=$fromUid');
    // if recipient declines a pending request: delete incoming request and outgoing sender's friends record
    await _friendRequestsRef(currentUid).doc(fromUid).delete();
    await _friendsRef(fromUid).doc(currentUid).delete();
  }

  Future<void> removeFriend(String currentUid, String friendUid) async {
    // debug
    // ignore: avoid_print
    print('FriendsService.removeFriend current=$currentUid friend=$friendUid');
    await _friendsRef(currentUid).doc(friendUid).delete();
    await _friendsRef(friendUid).doc(currentUid).delete();
  }

  Future<void> cancelRequest(String currentUid, String toUid) async {
    // debug
    // ignore: avoid_print
    print('FriendsService.cancelRequest current=$currentUid to=$toUid');
    // delete outgoing request and incoming friendRequest
    await _friendsRef(currentUid).doc(toUid).delete();
    await _friendRequestsRef(toUid).doc(currentUid).delete();
  }

  Stream<List<Friend>> streamIncomingRequests(String uid) {
    return _friendRequestsRef(uid).snapshots().map((snap) => snap.docs.map((d) {
          final data = Map<String, dynamic>.from(d.data());
          data['friendUid'] = d.id;
          data['status'] = data['status'] ?? 'pending';
          return Friend.fromMap(data);
        }).toList());
  }
}
