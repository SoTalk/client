import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../constants/app_constants.dart';

/// Date and time formatting utilities
class DateFormatter {
  DateFormatter._();

  /// Format date for chat messages
  /// Shows time if today, "Yesterday" if yesterday, else date
  static String formatChatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) {
      return DateFormat(AppConstants.chatTimeFormat).format(date);
    } else if (messageDate == yesterday) {
      return 'Yesterday';
    } else if (now.year == date.year) {
      return DateFormat('MMM d').format(date);
    } else {
      return DateFormat(AppConstants.chatDateFormat).format(date);
    }
  }

  /// Format time for messages (HH:mm)
  static String formatTime(DateTime date) {
    return DateFormat(AppConstants.chatTimeFormat).format(date);
  }

  /// Format date (yyyy-MM-dd)
  static String formatDate(DateTime date) {
    return DateFormat(AppConstants.dateFormat).format(date);
  }

  /// Format date and time
  static String formatDateTime(DateTime date) {
    return DateFormat(AppConstants.dateTimeFormat).format(date);
  }

  /// Format as relative time (e.g., "2 minutes ago")
  static String formatRelative(DateTime date) {
    return timeago.format(date, locale: 'en');
  }

  /// Format for conversation list
  /// Shows time if today, "Yesterday" if yesterday, else date
  static String formatConversationDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) {
      return DateFormat('HH:mm').format(date);
    } else if (messageDate == yesterday) {
      return 'Yesterday';
    } else if (now.year == date.year) {
      return DateFormat('MMM d').format(date);
    } else {
      return DateFormat('MMM d, yyyy').format(date);
    }
  }

  /// Check if two dates are on the same day
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  /// Check if date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return isSameDay(date, now);
  }

  /// Check if date is yesterday
  static bool isYesterday(DateTime date) {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    return isSameDay(date, yesterday);
  }

  /// Get day difference between two dates
  static int daysBetween(DateTime from, DateTime to) {
    from = DateTime(from.year, from.month, from.day);
    to = DateTime(to.year, to.month, to.day);
    return (to.difference(from).inHours / 24).round();
  }
}
