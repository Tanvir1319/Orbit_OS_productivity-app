import 'package:intl/intl.dart';

/// Standardized date and time formatting utilities.
abstract final class DateFormatters {
  static String fullDayDate(DateTime date) =>
      DateFormat('EEEE, d MMMM yyyy').format(date);

  static String shortMonthDay(DateTime date) =>
      DateFormat('MMM d').format(date);

  static String mediumDate(DateTime date) =>
      DateFormat('MMM d, yyyy').format(date);

  static String monthYear(DateTime date) => DateFormat('MMMM yyyy').format(date);

  static String shortMonthYear(DateTime date) =>
      DateFormat('MMM yyyy').format(date);

  static String dayMonth(DateTime date) => DateFormat('d MMM').format(date);

  static String weekdayName(DateTime date) => DateFormat('EEEE').format(date);

  static String dateTimeShort(DateTime date) =>
      DateFormat('MMM d, yyyy, hh:mm a').format(date);

  static String weekRange(DateTime anchor) {
    final start = startOfWeek(anchor);
    final end = start.add(const Duration(days: 6));
    return '${dayMonth(start)} – ${dayMonth(end)} ${end.year}';
  }

  /// Weeks run from Friday to Thursday (7 days).
  static DateTime startOfWeek(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    final daysSinceFriday = (normalized.weekday - DateTime.friday + 7) % 7;
    return normalized.subtract(Duration(days: daysSinceFriday));
  }

  static DateTime startOfMonth(DateTime date) =>
      DateTime(date.year, date.month, 1);

  static DateTime endOfMonth(DateTime date) =>
      DateTime(date.year, date.month + 1, 0);

  static String exactMonthRange(DateTime date) {
    final start = startOfMonth(date);
    final end = endOfMonth(date);
    return '${dayMonth(start)} – ${dayMonth(end)} ${end.year}';
  }

  static String exactQuarterRange(DateTime date) {
    final q = ((date.month - 1) ~/ 3) + 1;
    final startMonth = ((q - 1) * 3) + 1;
    final start = DateTime(date.year, startMonth, 1);
    final end = DateTime(date.year, startMonth + 3, 0);
    return 'Q$q ${date.year} (${dayMonth(start)} – ${dayMonth(end)})';
  }

  static String exactHalfYearRange(DateTime date) {
    final isH1 = date.month <= 6;
    final start = DateTime(date.year, isH1 ? 1 : 7, 1);
    final end = DateTime(date.year, isH1 ? 7 : 13, 0);
    return '${isH1 ? 'H1' : 'H2'} ${date.year} (${dayMonth(start)} – ${dayMonth(end)})';
  }

  static String exactYearRange(DateTime date) {
    return '1 Jan – 31 Dec ${date.year}';
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
