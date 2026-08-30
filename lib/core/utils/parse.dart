/// Defensive parsing helpers for turning loosely-typed maps (Firestore docs,
/// JSON, sample data) into strongly-typed model fields.
class Parse {
  Parse._();

  static String str(dynamic v, [String fallback = '']) =>
      v == null ? fallback : v.toString();

  static String? strOrNull(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  static int integer(dynamic v, [int fallback = 0]) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse('$v') ?? fallback;
  }

  static double decimal(dynamic v, [double fallback = 0]) {
    if (v is double) return v;
    if (v is num) return v.toDouble();
    return double.tryParse('$v') ?? fallback;
  }

  static bool boolean(dynamic v, [bool fallback = false]) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = '$v'.toLowerCase();
    if (s == 'true' || s == 'yes' || s == '1') return true;
    if (s == 'false' || s == 'no' || s == '0') return false;
    return fallback;
  }

  static List<String> stringList(dynamic v) {
    if (v is Iterable) return v.map((e) => e.toString()).toList();
    return const [];
  }

  static List<Map<String, dynamic>> mapList(dynamic v) {
    if (v is Iterable) {
      return v
          .whereType<Map>()
          .map((e) => e.map((k, val) => MapEntry(k.toString(), val)))
          .toList();
    }
    return const [];
  }

  /// Handles Firestore `Timestamp` (via duck-typed `toDate()`), ISO strings,
  /// and epoch millis without importing `cloud_firestore` here.
  static DateTime dateTime(dynamic v) {
    if (v == null) return DateTime.now();
    if (v is DateTime) return v;
    if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
    if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
    try {
      final d = (v as dynamic).toDate();
      if (d is DateTime) return d;
    } catch (_) {}
    return DateTime.now();
  }

  static DateTime? dateTimeOrNull(dynamic v) {
    if (v == null) return null;
    return dateTime(v);
  }
}
