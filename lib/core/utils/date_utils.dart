// lib/core/utils/date_utils.dart
import 'package:intl/intl.dart';

class DateUtils {
  static String formatDate(DateTime date, {String format = 'yyyy/MM/dd'}) {
    final formatter = DateFormat(format, 'ar_SA');
    return formatter.format(date);
  }

  static DateTime? parseDate(String dateString, {String format = 'yyyy/MM/dd'}) {
    try {
      final formatter = DateFormat(format, 'ar_SA');
      return formatter.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && date1.month == date2.month && date1.day == date2.day;
  }

  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }

  static List<DateTime> getDaysInRange(DateTime start, DateTime end) {
    final days = <DateTime>[];
    var current = start;
    
    while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
      days.add(current);
      current = current.add(const Duration(days: 1));
    }
    
    return days;
  }

  static String getDayName(DateTime date) {
    final formatter = DateFormat('EEEE', 'ar_SA');
    return formatter.format(date);
  }

  static String getMonthName(DateTime date) {
    final formatter = DateFormat('MMMM', 'ar_SA');
    return formatter.format(date);
  }
}