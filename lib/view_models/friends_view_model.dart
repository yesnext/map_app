import 'dart:async';

import 'package:flutter/material.dart';
import '../models/friend.dart';
import '../models/user_profile.dart';
import '../services/friends_service.dart';
import '../services/user_service.dart';

class FriendWithProfile {
  final Friend friend;
  final UserProfile? profile;
  const FriendWithProfile({required this.friend, this.profile});
}

class FriendsViewModel extends ChangeNotifier {
  final FriendsService _service;
  final UserService _userService;
  String? _uid;
  StreamSubscription<List<Friend>>? _sub;
  StreamSubscription<List<Friend>>? _incomingSub;
  final List<FriendWithProfile> _friends = [];

  FriendsViewModel(this._service, this._userService);

  void updateUser(String? uid) {
    if (_uid == uid) return;
    _uid = uid;
    _sub?.cancel();
    _friends.clear();
    if (_uid != null) {
      _sub = _service.streamFriends(_uid!).listen((list) async {
        // fetch profiles for all friend uids
        try {
          final entries = await Future.wait(list.map((f) async {
            final profile = await _userService.getUserById(f.friendUid);
            return FriendWithProfile(friend: f, profile: profile);
          }));
          // merge with existing friendRequests entries
          final map = {for (var e in _friends) e.friend.friendUid: e};
          for (var e in entries) {
            map[e.friend.friendUid] = e;
          }
          _friends
            ..clear()
            ..addAll(map.values);
          debugPrint('FriendsViewModel: notifying listeners with ${_friends.length} friends');
          notifyListeners();
        } catch (e) {
          // ignore: avoid_print
          print('FriendsViewModel: error processing friends list: $e');
        }
      }, onError: (e) {
        // ignore: avoid_print
        print('FriendsViewModel: streamFriends error: $e');
      });
      _incomingSub = _service.streamIncomingRequests(_uid!).listen((list) async {
        try {
          final entries = await Future.wait(list.map((f) async {
            final profile = await _userService.getUserById(f.friendUid);
            return FriendWithProfile(friend: f, profile: profile);
          }));
          final map = {for (var e in _friends) e.friend.friendUid: e};
          for (var e in entries) {
            final existing = map[e.friend.friendUid];
            // prefer 'accepted' over 'pending', otherwise keep pending/incoming
            if (existing == null || existing.friend.status != 'accepted') {
              map[e.friend.friendUid] = e;
            }
          }
          _friends
            ..clear()
            ..addAll(map.values);
          notifyListeners();
        } catch (e) {
          // ignore: avoid_print
          print('FriendsViewModel: error processing incoming requests: $e');
        }
      }, onError: (e) {
        // ignore: avoid_print
        print('FriendsViewModel: streamIncomingRequests error: $e');
      });
    } else {
      notifyListeners();
    }
  }

  List<FriendWithProfile> get friends => List.unmodifiable(_friends);

  Future<void> sendRequest(String toUid) async {
    if (_uid == null) throw Exception('Not signed in');
    await _service.sendRequest(_uid!, toUid);
  }

  Future<void> acceptRequest(String fromUid) async {
    if (_uid == null) throw Exception('Not signed in');
    await _service.acceptRequest(_uid!, fromUid);
  }

  Future<void> declineRequest(String fromUid) async {
    if (_uid == null) throw Exception('Not signed in');
    await _service.declineRequest(_uid!, fromUid);
  }

  Future<void> cancelRequest(String toUid) async {
    if (_uid == null) throw Exception('Not signed in');
    await _service.cancelRequest(_uid!, toUid);
  }

  Future<void> removeFriend(String friendUid) async {
    if (_uid == null) throw Exception('Not signed in');
    await _service.removeFriend(_uid!, friendUid);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _incomingSub?.cancel();
    super.dispose();
  }
}
