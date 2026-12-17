DateTime dayOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);
DateTime today() => dayOnly(DateTime.now());
int daysBetween(DateTime a, DateTime b) =>
    dayOnly(b).difference(dayOnly(a)).inDays;

String keyOf(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseKey(String k) {
  final p = k.split('-').map(int.parse).toList();
  return DateTime.utc(p[0], p[1], p[2]);
}

const monthsShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];
const monthsLong = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
];
const weekdaysLong = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
];

String fmt(DateTime d) => '${monthsShort[d.month - 1]} ${d.day}';
String fmtLong(DateTime d) =>
    '${weekdaysLong[d.weekday - 1]}, ${monthsLong[d.month - 1]} ${d.day}';


enum FlowLevel { light, medium, heavy }

enum DayType { none, period, predicted, fertile, ovulation }

const allSymptoms = [
  'Cramps', 'Headache', 'Bloating', 'Acne', 'Fatigue', 'Tender breasts',
  'Back pain', 'Nausea', 'Cravings', 'Insomnia', 'Spotting',
];

class DayLog {
  DayLog({this.period = false, this.flow, Set<String>? symptoms, this.note = ''})
      : symptoms = symptoms ?? {};

  bool period;
  FlowLevel? flow;
  Set<String> symptoms;
  String note;

  bool get isEmpty => !period && symptoms.isEmpty && note.trim().isEmpty;

  Map<String, dynamic> toJson() => {
        'period': period,
        'flow': flow?.name,
        'symptoms': symptoms.toList(),
        'note': note,
      };

  factory DayLog.fromJson(Map<String, dynamic> j) => DayLog(
        period: j['period'] as bool? ?? false,
        flow: j['flow'] == null ? null : FlowLevel.values.byName(j['flow'] as String),
        symptoms: ((j['symptoms'] as List?) ?? []).cast<String>().toSet(),
        note: j['note'] as String? ?? '',
      );

  DayLog copy() =>
      DayLog(period: period, flow: flow, symptoms: {...symptoms}, note: note);
}

class Period {
  const Period(this.start, this.end);
  final DateTime start;
  final DateTime end;
  int get length => daysBetween(start, end) + 1;
  bool contains(DateTime d) => !d.isBefore(start) && !d.isAfter(end);
}