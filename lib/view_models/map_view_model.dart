import 'dart:async';

import 'package:flutter/material.dart';
import '../models/journal_entry.dart';
import '../services/journal_service.dart';
import 'friends_view_model.dart';

class MapViewModel extends ChangeNotifier {
  final JournalService _journalService;
  final FriendsViewModel _friendsViewModel;
  String? _uid;

  StreamSubscription<List<JournalEntry>>? _myJournalsSub;
  final Map<String, StreamSubscription<List<JournalEntry>>> _friendsSubs = {};

  final List<JournalEntry> _myJournals = [];
  final Map<String, List<JournalEntry>> _friendsJournals = {};

  MapViewModel(this._journalService, this._friendsViewModel) {
    _friendsViewModel.addListener(_onFriendsChanged);
  }

  void updateUser(String? uid) {
    debugPrint('MapViewModel.updateUser: uid=$uid');
    if (_uid == uid) return;
    _uid = uid;
    _cleanup();
    if (_uid != null) {
      _subscribeToMyJournals();
      _subscribeToFriendsJournals();
    } else {
      notifyListeners();
    }
  }

  void _cleanup() {
    _myJournalsSub?.cancel();
    for (var sub in _friendsSubs.values) {
      sub.cancel();
    }
    _friendsSubs.clear();
    _myJournals.clear();
    _friendsJournals.clear();
  }

  void _subscribeToMyJournals() {
    _myJournalsSub = _journalService.streamJournals(_uid!).listen((list) {
      _myJournals
        ..clear()
        ..addAll(list);
      notifyListeners();
    });
  }

  void _onFriendsChanged() {
    if (_uid == null) return;
    debugPrint('MapViewModel._onFriendsChanged called');
    _subscribeToFriendsJournals();
  }

  void _subscribeToFriendsJournals() {
    final friends = _friendsViewModel.friends;
    debugPrint('MapViewModel._subscribeToFriendsJournals: friends count=${friends.length}');
    final friendUids = friends.where((f) => f.friend.status == 'accepted').map((f) => f.friend.friendUid).toSet();
    
    // Remove subscriptions for removed friends
    _friendsSubs.keys.where((uid) => !friendUids.contains(uid)).toList().forEach((uid) {
      _friendsSubs[uid]?.cancel();
      _friendsSubs.remove(uid);
      _friendsJournals.remove(uid);
    });

    // Add subscriptions for new friends
    for (final uid in friendUids) {
      if (!_friendsSubs.containsKey(uid)) {
        _friendsSubs[uid] = _journalService.streamPublicJournals(uid).listen((list) {
          _friendsJournals[uid] = list;
          notifyListeners();
        }, onError: (e) {
          debugPrint('MapViewModel: error streaming journals for friend $uid: $e');
        });
      }
    }
  }

  List<JournalEntry> get myJournals => List.unmodifiable(_myJournals);
  
  Map<String, List<JournalEntry>> get friendsJournals => Map.unmodifiable(_friendsJournals);

  List<JournalEntry> get allJournals {
    final all = <JournalEntry>[..._myJournals];
    for (final list in _friendsJournals.values) {
      all.addAll(list);
    }
    return all;
  }

  String getJournalOwnerName(JournalEntry entry) {
    if (_myJournals.contains(entry)) {
      return 'Me';
    }
    for (final entryEntry in _friendsJournals.entries) {
      if (entryEntry.value.contains(entry)) {
        final friendUid = entryEntry.key;
        final friend = _friendsViewModel.friends.firstWhere(
          (f) => f.friend.friendUid == friendUid, 
          orElse: () => throw Exception('Friend not found'),
        );
        return friend.profile?.name ?? friend.profile?.email ?? 'Unknown Friend';
      }
    }
    return 'Unknown';
  }

  @override
  void dispose() {
    _friendsViewModel.removeListener(_onFriendsChanged);
    _cleanup();
    super.dispose();
  }
}
