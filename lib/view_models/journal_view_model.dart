import 'dart:async';

import 'package:flutter/material.dart';
import '../models/journal_entry.dart';
import '../services/journal_service.dart';

class JournalViewModel extends ChangeNotifier {
  final JournalService _service;
  String? _uid;
  StreamSubscription<List<JournalEntry>>? _sub;
  final List<JournalEntry> _entries = [];

  JournalViewModel(this._service);

  void updateUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _entries.clear();
    if (_uid != null) {
      _sub = _service.streamJournals(_uid!).listen((list) {
        _entries
          ..clear()
          ..addAll(list);
        notifyListeners();
      });
    } else {
      notifyListeners();
    }
  }

  List<JournalEntry> get entries => List.unmodifiable(_entries);
  List<JournalEntry> get pinned => _entries.where((e) => e.pinned).toList();
  List<JournalEntry> get others => _entries.where((e) => !e.pinned).toList();

  Future<void> addEntry(JournalEntry entry) async {
    if (_uid == null) throw Exception('No user logged in');
    await _service.addJournal(_uid!, entry);
  }

  Future<void> updateEntry(JournalEntry entry) async {
    if (_uid == null) throw Exception('No user logged in');
    if (entry.id == null) throw Exception('Entry must have id to update');
    await _service.updateJournal(_uid!, entry.id!, entry);
  }

  Future<void> deleteEntry(String id) async {
    if (_uid == null) throw Exception('No user logged in');
    await _service.deleteJournal(_uid!, id);
  }

  Future<void> togglePin(JournalEntry entry) async {
    if (_uid == null) throw Exception('No user logged in');
    if (entry.id == null) throw Exception('Entry must have id');
    final updated = entry.copyWith(pinned: !entry.pinned);
    await _service.updateJournal(_uid!, entry.id!, updated);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
