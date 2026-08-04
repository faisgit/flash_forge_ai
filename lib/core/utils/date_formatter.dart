import 'package:intl/intl.dart';

/// Centralized date formatting so "created 2 days ago" style text
/// and export filenames are consistent everywhere they're used.
class DateFormatter {
  DateFormatter._();

  /// e.g. "Jul 27, 2026" — used on deck list / deck cards.
  static String shortDate(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }

  /// e.g. "Jul 27, 2026 · 2:32 PM" — used in settings / export history.
  static String dateWithTime(DateTime date) {
    return DateFormat('MMM d, yyyy · h:mm a').format(date);
  }

  /// e.g. "2026-07-27_143210" — used to build Dropbox export filenames
  /// so files never collide and sort chronologically.
  static String exportTimestamp(DateTime date) {
    return DateFormat('yyyy-MM-dd_HHmmss').format(date);
  }

  /// Relative time for recent decks, e.g. "2 hours ago", "Yesterday".
  /// Falls back to shortDate() for anything older than a week.
  static String relative(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';

    return shortDate(date);
  }
}