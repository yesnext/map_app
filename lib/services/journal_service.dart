import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/journal_entry.dart';

class JournalService {
  final FirebaseFirestore _firestore;

  JournalService({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _userJournalsRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('journals');
  }

  Stream<List<JournalEntry>> streamJournals(String uid) {
    return _userJournalsRef(uid).orderBy('createdAt', descending: true).snapshots().map(
          (snap) => snap.docs.map((d) {
            final data = Map<String, dynamic>.from(d.data());
            data['id'] = d.id;
            return JournalEntry.fromMap(data);
          }).toList(),
        );
  }

  Stream<List<JournalEntry>> streamPublicJournals(String uid) {
    return _userJournalsRef(uid)
        .where('isPublic', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs.map((d) {
            final data = Map<String, dynamic>.from(d.data());
            data['id'] = d.id;
            return JournalEntry.fromMap(data);
          }).toList(),
        );
  }

  Future<String> addJournal(String uid, JournalEntry entry) async {
    final toInsert = entry.copyWith(createdAt: DateTime.now()).toMap();
    final ref = await _userJournalsRef(uid).add(toInsert);
    return ref.id;
  }

  Future<void> updateJournal(String uid, String id, JournalEntry entry) async {
    await _userJournalsRef(uid).doc(id).set(entry.toMap());
  }

  Future<void> deleteJournal(String uid, String id) async {
    await _userJournalsRef(uid).doc(id).delete();
  }
}
