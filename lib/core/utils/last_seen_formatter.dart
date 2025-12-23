import 'package:intl/intl.dart';

/// Utility class for formatting "last seen" timestamps
class LastSeenFormatter {
  /// Format a DateTime to a human-readable "last seen" string
  /// Examples:
  /// - "last seen just now" (< 1 minute)
  /// - "last seen 5 minutes ago"
  /// - "last seen 2 hours ago"
  /// - "last seen today at 3:45 PM"
  /// - "last seen yesterday at 10:30 AM"
  /// - "last seen on Jan 15 at 2:15 PM"
  static String format(DateTime lastSeen) {
    final now = DateTime.now();
    final difference = now.difference(lastSeen);

    // Less than 1 minute
    if (difference.inSeconds < 60) {
      return 'last seen just now';
    }

    // Less than 1 hour
    if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return 'last seen $minutes ${minutes == 1 ? 'minute' : 'minutes'} ago';
    }

    // Less than 24 hours
    if (difference.inHours < 24) {
      final hours = difference.inHours;
      return 'last seen $hours ${hours == 1 ? 'hour' : 'hours'} ago';
    }

    // Today (but more than 24 hours ago due to day change)
    if (_isToday(lastSeen, now)) {
      final time = DateFormat('h:mm a').format(lastSeen);
      return 'last seen today at $time';
    }

    // Yesterday
    if (_isYesterday(lastSeen, now)) {
      final time = DateFormat('h:mm a').format(lastSeen);
      return 'last seen yesterday at $time';
    }

    // Within the last week
    if (difference.inDays < 7) {
      final day = DateFormat('EEEE').format(lastSeen); // Monday, Tuesday, etc.
      final time = DateFormat('h:mm a').format(lastSeen);
      return 'last seen on $day at $time';
    }

    // More than a week ago
    final date = DateFormat('MMM d').format(lastSeen); // Jan 15
    final time = DateFormat('h:mm a').format(lastSeen);
    return 'last seen on $date at $time';
  }

  /// Short format for compact displays
  /// Examples:
  /// - "just now"
  /// - "5m ago"
  /// - "2h ago"
  /// - "today 3:45 PM"
  /// - "yesterday"
  /// - "Jan 15"
  static String formatShort(DateTime lastSeen) {
    final now = DateTime.now();
    final difference = now.difference(lastSeen);

    // Less than 1 minute
    if (difference.inSeconds < 60) {
      return 'just now';
    }

    // Less than 1 hour
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    }

    // Less than 24 hours
    if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    }

    // Today
    if (_isToday(lastSeen, now)) {
      return 'today ${DateFormat('h:mm a').format(lastSeen)}';
    }

    // Yesterday
    if (_isYesterday(lastSeen, now)) {
      return 'yesterday';
    }

    // Within the last week
    if (difference.inDays < 7) {
      return DateFormat('EEEE').format(lastSeen); // Monday, Tuesday, etc.
    }

    // More than a week ago
    return DateFormat('MMM d').format(lastSeen); // Jan 15
  }

  static bool _isToday(DateTime date, DateTime now) {
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  static bool _isYesterday(DateTime date, DateTime now) {
    final yesterday = now.subtract(const Duration(days: 1));
    return date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day;
  }
}
