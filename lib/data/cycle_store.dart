import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:lumeno/data/models.dart';
import 'package:lumeno/theme/app_theme.dart';

class CycleStore extends ChangeNotifier {
  CycleStore(this.uid) {
    _logsSub = _logsCol.snapshots().listen((snap) {
      _logs
        ..clear()
        ..addEntries(snap.docs.map((d) => MapEntry(d.id, DayLog.fromJson(d.data()))));
      _logsLoaded = true;
      _recompute();
      notifyListeners();
    }, onError: (Object e) => debugPrint('dayLogs: $e'));

    _profileSub = _userDoc.snapshots().listen((doc) {
      if (!doc.exists && doc.metadata.isFromCache) return;

      final d = doc.data();
      name = d?['name'] as String? ?? '';
      bio = d?['bio'] as String? ?? '';
      final b = d?['birthday'] as String?;
      birthday = b == null ? null : parseKey(b);
      theme = d?['theme'] as String? ?? 'system';
      appThemeMode.value = themeModeFrom(theme);

      final a = d?['avatar'] as String?;
      if (a != _avatarRaw) {
        _avatarRaw = a;
        avatar = a == null ? null : base64Decode(a);
      }

      defaultCycle = (d?['defaultCycle'] as num?)?.toInt() ?? 28;
      defaultPeriod = (d?['defaultPeriod'] as num?)?.toInt() ?? 5;
      gender = d?['gender'] as String?;
      cycleTracking = d?['cycleTracking'] as bool? ?? false;
      onboarded = d?['onboarded'] as bool? ?? false;
      _profileLoaded = true;
      _recompute();
      notifyListeners();
    }, onError: (Object e) => debugPrint('profile: $e'));
  }

  final String uid;
  final Map<String, DayLog> _logs = {};
  StreamSubscription? _logsSub, _profileSub;

  String name = '';
  String bio = '';
  DateTime? birthday;
  String theme = 'system';
  Uint8List? avatar;
  String? _avatarRaw;
  String? get avatarBase64 => _avatarRaw;

  String? gender;
  bool cycleTracking = false;
  bool onboarded = false;
  int defaultCycle = 28;
  int defaultPeriod = 5;

  bool _logsLoaded = false;
  bool _profileLoaded = false;
  bool get loaded => _logsLoaded && _profileLoaded;

  bool get isBirthdayToday {
    final b = birthday;
    final t = today();
    return b != null && b.month == t.month && b.day == t.day;
  }

  List<Period> _periods = [];
  List<int> _cycleLengths = [];
  int _avgCycle = 28;
  int _avgPeriod = 5;

  DocumentReference<Map<String, dynamic>> get _userDoc =>
      FirebaseFirestore.instance.collection('users').doc(uid);
  CollectionReference<Map<String, dynamic>> get _logsCol =>
      _userDoc.collection('dayLogs');

  // ── Reading ──
  List<Period> get periods => _periods;
  List<int> get cycleLengths => _cycleLengths;
  int get avgCycle => _avgCycle;
  int get avgPeriod => _avgPeriod;

  DayLog logFor(DateTime d) => _logs[keyOf(d)]?.copy() ?? DayLog();

  bool hasDetails(DateTime d) {
    final l = _logs[keyOf(d)];
    return l != null && (l.symptoms.isNotEmpty || l.note.trim().isNotEmpty);
  }

  DateTime? get nextPeriodStart => _periods.isEmpty
      ? null
      : _periods.last.start.add(Duration(days: _avgCycle));

  Period? periodOn(DateTime d) {
    for (final p in _periods) {
      if (p.contains(d)) return p;
    }
    return null;
  }

  DayType typeOf(DateTime day) {
    final d = dayOnly(day);
    if (_logs[keyOf(d)]?.period == true) return DayType.period;
    if (_periods.isEmpty) return DayType.none;

    final last = _periods.last;
    if (!d.isAfter(last.end)) return DayType.none;

    for (var k = 0; k <= 6; k++) {
      final start = last.start.add(Duration(days: _avgCycle * k));
      if (k > 0) {
        final end = start.add(Duration(days: _avgPeriod - 1));
        if (!d.isBefore(start) && !d.isAfter(end)) return DayType.predicted;
      }
      final nextStart = last.start.add(Duration(days: _avgCycle * (k + 1)));
      final ovulation = nextStart.subtract(const Duration(days: 14));
      if (d == ovulation) return DayType.ovulation;
      final diff = daysBetween(ovulation, d);
      if (diff >= -5 && diff <= 1) return DayType.fertile;
    }
    return DayType.none;
  }

  void setLog(DateTime d, DayLog log) {
    final ref = _logsCol.doc(keyOf(d));
    if (log.isEmpty) {
      ref.delete();
    } else {
      ref.set(log.toJson());
    }
  }

  void togglePeriod(DateTime d) {
    final log = logFor(d);
    log.period = !log.period;
    if (log.period) log.flow ??= FlowLevel.medium;
    setLog(d, log);
  }

  void setDefaults({int? cycle, int? period}) {
    _userDoc.set({
      if (cycle != null) 'defaultCycle': cycle,
      if (period != null) 'defaultPeriod': period,
    }, SetOptions(merge: true));
  }

  void completeOnboarding({required String gender, required bool cycleTracking}) {
    _userDoc.set({
      'gender': gender,
      'cycleTracking': cycleTracking,
      'onboarded': true,
    }, SetOptions(merge: true));
  }

  void setCycleTracking(bool on) =>
      _userDoc.set({'cycleTracking': on}, SetOptions(merge: true));

  void updateProfile({
    required String name,
    required String bio,
    required DateTime? birthday,
    required String theme,
    required String? avatarBase64,
  }) {
    _userDoc.set({
      'name': name,
      'bio': bio,
      'birthday': birthday == null ? FieldValue.delete() : keyOf(birthday),
      'theme': theme,
      'avatar': avatarBase64 ?? FieldValue.delete(),
    }, SetOptions(merge: true));
  }

  void _recompute() {
    final days = _logs.entries
        .where((e) => e.value.period)
        .map((e) => parseKey(e.key))
        .toList()
      ..sort();

    final result = <Period>[];
    for (final d in days) {
      if (result.isNotEmpty && daysBetween(result.last.end, d) <= 2) {
        result[result.length - 1] = Period(result.last.start, d);
      } else {
        result.add(Period(d, d));
      }
    }
    _periods = result;

    final lengths = <int>[];
    for (var i = 1; i < result.length; i++) {
      final len = daysBetween(result[i - 1].start, result[i].start);
      if (len >= 15 && len <= 60) lengths.add(len);
    }
    _cycleLengths = lengths;
    _avgCycle = lengths.isEmpty ? defaultCycle : _avg(lengths);

    final done = result
        .where((p) => p.end.isBefore(today()))
        .map((p) => p.length)
        .toList();
    _avgPeriod = done.isEmpty ? defaultPeriod : _avg(done);
  }

  int _avg(List<int> xs) {
    final r = xs.length > 6 ? xs.sublist(xs.length - 6) : xs;
    return (r.reduce((a, b) => a + b) / r.length).round();
  }

  @override
  void dispose() {
    _logsSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}