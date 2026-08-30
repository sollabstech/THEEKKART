import 'package:intl/intl.dart';

/// Display formatting helpers (currency, dates, phone, etc.).
class Formatters {
  Formatters._();

  static final NumberFormat _rupee = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _rupeeDecimal = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  /// `₹1,299` – whole rupees, no paise unless there is a fractional part.
  static String money(num value) {
    final hasPaise = value % 1 != 0;
    return (hasPaise ? _rupeeDecimal : _rupee).format(value);
  }

  static String moneyExact(num value) => _rupeeDecimal.format(value);

  /// `28 Aug 2026`
  static String date(DateTime dt) => DateFormat('d MMM yyyy').format(dt);

  /// `28 Aug 2026, 4:35 PM`
  static String dateTime(DateTime dt) =>
      DateFormat('d MMM yyyy, h:mm a').format(dt);

  /// `4:35 PM`
  static String time(DateTime dt) => DateFormat('h:mm a').format(dt);

  /// Relative-ish label used in lists: Today / Yesterday / date.
  static String friendlyDate(DateTime dt) {
    final now = DateTime.now();
    final d = DateTime(dt.year, dt.month, dt.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return 'Today, ${time(dt)}';
    if (diff == 1) return 'Yesterday, ${time(dt)}';
    if (diff < 7) return DateFormat('EEEE, h:mm a').format(dt);
    return dateTime(dt);
  }

  /// `+91 98765 43210`
  static String phone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) {
      return '+91 ${digits.substring(0, 5)} ${digits.substring(5)}';
    }
    if (digits.length == 12 && digits.startsWith('91')) {
      final n = digits.substring(2);
      return '+91 ${n.substring(0, 5)} ${n.substring(5)}';
    }
    return raw;
  }

  static String itemCount(int n) => n == 1 ? '1 item' : '$n items';

  /// Turns `out_for_delivery` into `Out For Delivery`.
  static String titleCase(String value) {
    return value
        .replaceAll('_', ' ')
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
