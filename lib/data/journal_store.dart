import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:lumeno/data/journal_models.dart';
import 'package:lumeno/data/models.dart';
import 'package:lumeno/data/moods.dart';
import 'package:lumeno/services/media_service.dart';

class JournalStore extends ChangeNotifier {
  JournalStore(this.uid) {
    _moodSub = _moodCol.snapshots().listen((snap) {
      _moods.clear();
      for (final d in snap.docs) {
        _moods[d.id] = ((d.data()['moods'] as List?) ?? []).cast<String>().toSet();
      }
      _moodsLoaded = true;
      notifyListeners();
    }, onError: (Object e) => debugPrint('moods: $e'));

    _entrySub = _journalCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snap) {
      _entries = snap.docs.map((d) => JournalEntry.fromJson(d.id, d.data())).toList();
      _entriesLoaded = true;
      notifyListeners();
    }, onError: (Object e) => debugPrint('journal: $e'));
  }

  final String uid;
  StreamSubscription? _moodSub, _entrySub;
  final Map<String, Set<String>> _moods = {};
  List<JournalEntry> _entries = [];
  bool _moodsLoaded = false, _entriesLoaded = false;

  bool get loaded => _moodsLoaded && _entriesLoaded;
  List<JournalEntry> get entries => _entries;

  DocumentReference<Map<String, dynamic>> get _userDoc =>
      FirebaseFirestore.instance.collection('users').doc(uid);
  CollectionReference<Map<String, dynamic>> get _moodCol =>
      _userDoc.collection('moodDays');
  CollectionReference<Map<String, dynamic>> get _journalCol =>
      _userDoc.collection('journal');

  Set<String> moodsFor(DateTime d) => {...?_moods[keyOf(d)]};

  void toggleMood(DateTime d, String moodId) {
    final set = moodsFor(d);
    set.contains(moodId) ? set.remove(moodId) : set.add(moodId);
    final ref = _moodCol.doc(keyOf(d));
    if (set.isEmpty) {
      ref.delete();
    } else {
      ref.set({'moods': set.toList(), 'updatedAt': FieldValue.serverTimestamp()});
    }
  }

  int lowDaysInLast(int days) {
    var count = 0;
    final t = today();
    for (var i = 0; i < days; i++) {
      final m = _moods[keyOf(t.subtract(Duration(days: i)))];
      if (m != null && m.any((id) => moodById(id)?.group == MoodGroup.low)) count++;
    }
    return count;
  }

  String newId() => _journalCol.doc().id;

  void saveEntry(JournalEntry e) => _journalCol.doc(e.id).set(e.toJson());

  Future<void> deleteEntry(JournalEntry e) async {
    for (final a in e.attachments) {
      await MediaService.delete(a.file);
    }
    _journalCol.doc(e.id).delete();
  }

  @override
  void dispose() {
    _moodSub?.cancel();
    _entrySub?.cancel();
    super.dispose();
  }
}