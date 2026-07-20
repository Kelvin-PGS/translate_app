/// Utility functions for date comparison logic used in streak calculations.
class AppDateUtils {
  AppDateUtils._();

  /// Returns today's date as an ISO 8601 date string (YYYY-MM-DD).
  static String todayIso() {
    final now = DateTime.now();
    return _toDateString(now);
  }

  /// Parses an ISO 8601 date string to a [DateTime] (date-only, no time).
  static DateTime parseDate(String isoDate) {
    final parts = isoDate.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Converts a [DateTime] to a date-only ISO string (YYYY-MM-DD).
  static String _toDateString(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Returns the difference in days between [a] and [b].
  /// Positive if [a] is after [b].
  static int daysBetween(DateTime a, DateTime b) {
    final dateA = DateTime(a.year, a.month, a.day);
    final dateB = DateTime(b.year, b.month, b.day);
    return dateA.difference(dateB).inDays;
  }

  /// Returns [true] if [isoDate] represents today's date.
  static bool isToday(String isoDate) {
    return isoDate == todayIso();
  }

  /// Returns [true] if [isoDate] represents yesterday's date.
  static bool isYesterday(String isoDate) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return isoDate == _toDateString(yesterday);
  }

  /// Formats streak count for display. E.g., "🔥 5 Days"
  static String formatStreak(int count) {
    if (count == 0) return '🌱 New Start';
    if (count == 1) return '🔥 1 Day';
    return '🔥 $count Days';
  }

  /// Formats XP for display. E.g., "1,250 XP"
  static String formatXp(int xp) {
    if (xp >= 1000) {
      return '${(xp / 1000).toStringAsFixed(1)}K XP';
    }
    return '$xp XP';
  }
}
