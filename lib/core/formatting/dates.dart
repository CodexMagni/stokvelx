import 'package:intl/intl.dart';

/// Date helpers. All times are shown in South African Standard Time as
/// returned by the backend (already local to the device in mock mode).
abstract final class SxDates {
  static String time(DateTime d) => DateFormat('HH:mm').format(d);
  static String dayMonth(DateTime d) => DateFormat('d MMM').format(d);
  static String dayMonthYear(DateTime d) => DateFormat('d MMM y').format(d);
  static String longDate(DateTime d) => DateFormat('EEEE, d MMMM y').format(d);
  static String monthYear(DateTime d) => DateFormat('MMM y').format(d);
  static String monthShortUpper(DateTime d) => DateFormat('MMM').format(d).toUpperCase();
  static String dayNumber(DateTime d) => DateFormat('dd').format(d);
  static String receiptTime(DateTime d) => DateFormat('d MMM y · HH:mm:ss').format(d);

  static String hms(Duration d) {
    final s = d.isNegative ? Duration.zero : d;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(s.inHours)}:${two(s.inMinutes % 60)}:${two(s.inSeconds % 60)}';
  }

  static bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
}
