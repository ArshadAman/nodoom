/// Local-midnight date key utilities for daily usage tracking and resets.
abstract final class FocusDateUtils {
  /// Returns a local-calendar date key formatted as `YYYY-MM-DD`.
  static String toDateKey(DateTime dt) {
    final local = dt.isUtc ? dt.toLocal() : dt;
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Returns the DateTime representing local midnight at the start of [dt]'s day.
  static DateTime startOfLocalDay(DateTime dt) {
    final local = dt.isUtc ? dt.toLocal() : dt;
    return DateTime(local.year, local.month, local.day);
  }

  /// Returns the DateTime representing the next local midnight after [dt].
  static DateTime nextLocalMidnight(DateTime dt) {
    final start = startOfLocalDay(dt);
    return DateTime(start.year, start.month, start.day + 1);
  }

  /// Returns an ISO-week key formatted as `YYYY-Www` (Monday-start).
  static String isoWeekKey(DateTime dt) {
    final local = dt.isUtc ? dt.toLocal() : dt;
    final dayOfYear = local.difference(DateTime(local.year, 1, 1)).inDays + 1;
    final weekNum = ((dayOfYear - local.weekday + 10) / 7).floor();
    if (weekNum < 1) {
      return '${local.year - 1}-W52';
    }
    return '${local.year}-W${weekNum.toString().padLeft(2, '0')}';
  }

  /// Returns the last [days] local date keys ending with [anchor] (inclusive), oldest first.
  static List<String> trailingDateKeys(DateTime anchor, {int days = 7}) {
    final start = startOfLocalDay(anchor);
    return List.generate(days, (i) {
      final offset = days - 1 - i;
      return toDateKey(DateTime(start.year, start.month, start.day - offset));
    });
  }

  /// Formats minutes into a concise human string like `45m` or `1h 15m`.
  static String formatMinutes(int minutes) {
    if (minutes <= 0) return '0m';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }
}
