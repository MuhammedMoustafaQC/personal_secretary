import 'package:intl/intl.dart';

/// Extension methods for DateTime formatting and manipulation.
///
/// Provides commonly used date/time operations throughout the app.
extension DateTimeExtensions on DateTime {
  /// Format date as "yyyy-MM-dd" (e.g., "2025-12-11")
  String toDateString() {
    return DateFormat('yyyy-MM-dd').format(this);
  }

  /// Format date as "dd/MM/yyyy" (e.g., "11/12/2025")
  String toFormattedDate() {
    return DateFormat('dd/MM/yyyy').format(this);
  }

  /// Format date as "dd MMM yyyy" (e.g., "11 Dec 2025")
  String toShortDate() {
    return DateFormat('dd MMM yyyy').format(this);
  }

  /// Format date as "dd MMMM yyyy" (e.g., "11 December 2025")
  String toLongDate() {
    return DateFormat('dd MMMM yyyy').format(this);
  }

  /// Format time as "HH:mm" (e.g., "14:30")
  String toTimeString() {
    return DateFormat('HH:mm').format(this);
  }

  /// Format as full date and time "dd/MM/yyyy HH:mm"
  String toFullDateTime() {
    return DateFormat('dd/MM/yyyy HH:mm').format(this);
  }

  /// Format for Arabic locale "yyyy/MM/dd"
  String toArabicDate() {
    return DateFormat('yyyy/MM/dd').format(this);
  }

  /// Get start of day (00:00:00)
  DateTime get startOfDay {
    return DateTime(year, month, day);
  }

  /// Get end of day (23:59:59)
  DateTime get endOfDay {
    return DateTime(year, month, day, 23, 59, 59, 999);
  }

  /// Get start of month
  DateTime get startOfMonth {
    return DateTime(year, month, 1);
  }

  /// Get end of month
  DateTime get endOfMonth {
    return DateTime(year, month + 1, 0, 23, 59, 59, 999);
  }

  /// Check if date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Check if date is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Check if date is tomorrow
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year &&
        month == tomorrow.month &&
        day == tomorrow.day;
  }

  /// Check if date is in the past
  bool get isPast {
    return isBefore(DateTime.now());
  }

  /// Check if date is in the future
  bool get isFuture {
    return isAfter(DateTime.now());
  }

  /// Get relative time description (e.g., "Today", "Yesterday", "2 days ago")
  String toRelativeTime() {
    if (isToday) return 'Today';
    if (isYesterday) return 'Yesterday';
    if (isTomorrow) return 'Tomorrow';

    final now = DateTime.now();
    final difference = now.difference(this);

    if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return weeks == 1 ? '1 week ago' : '$weeks weeks ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return months == 1 ? '1 month ago' : '$months months ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return years == 1 ? '1 year ago' : '$years years ago';
    }
  }

  /// Calculate days between this date and another date
  int daysBetween(DateTime other) {
    final from = DateTime(year, month, day);
    final to = DateTime(other.year, other.month, other.day);
    return (to.difference(from).inHours / 24).round();
  }

  /// Add months (handles edge cases properly)
  DateTime addMonths(int months) {
    int newYear = year;
    int newMonth = month + months;

    while (newMonth > 12) {
      newMonth -= 12;
      newYear++;
    }
    while (newMonth < 1) {
      newMonth += 12;
      newYear--;
    }

    // Handle day overflow (e.g., Jan 31 + 1 month = Feb 28/29)
    int newDay = day;
    final daysInNewMonth = DateTime(newYear, newMonth + 1, 0).day;
    if (newDay > daysInNewMonth) {
      newDay = daysInNewMonth;
    }

    return DateTime(newYear, newMonth, newDay, hour, minute, second);
  }
}
