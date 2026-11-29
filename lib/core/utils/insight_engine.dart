/// Deterministic, rule-based weekly report insight generator.
///
/// Never uses AI, never shames the user, and always stays supportive.
abstract final class InsightEngine {
  static String generateWeeklyInsight({
    required int totalMinutesSaved,
    required int breakPassesUsed,
    required int activeDaysWithinLimit,
    required String? topAppName,
    required int topAppAvgMinutes,
  }) {
    if (totalMinutesSaved <= 0 && breakPassesUsed == 0) {
      return 'Your first week is a fresh canvas. Pick one or two distracting apps and let Focus Lock gently hold the boundary.';
    }

    if (activeDaysWithinLimit >= 5 && breakPassesUsed <= 2) {
      return 'You stayed within your daily limits on $activeDaysWithinLimit days this week and saved ${totalMinutesSaved}m. Small, steady boundaries are building real momentum.';
    }

    if (breakPassesUsed >= 5 && topAppName != null) {
      return 'You leaned on Break Passes $breakPassesUsed times this week, mostly around $topAppName (avg ${topAppAvgMinutes}m/day). Consider nudging that limit up by 10–15 minutes so it feels sustainable.';
    }

    if (topAppName != null && totalMinutesSaved >= 60) {
      final hours = (totalMinutesSaved / 60).toStringAsFixed(1);
      return 'You reclaimed about ${hours}h from endless scrolling this week. Even when you took a Break Pass, you kept your essential messages and daily rhythm intact.';
    }

    return 'You saved ${totalMinutesSaved}m of focus time this week. Every time you pause before scrolling, you strengthen your attention.';
  }

  /// Computes a 0–100 Focus Score from today's usage vs daily limits.
  static int computeFocusScore({
    required int totalLimitMinutes,
    required int totalUsedMinutes,
    required int restrictedAppCount,
  }) {
    if (restrictedAppCount == 0 || totalLimitMinutes <= 0) return 100;
    final ratio = totalUsedMinutes / totalLimitMinutes;
    if (ratio <= 0.25) return 100;
    if (ratio >= 1.2) return 45;
    final raw = (100 - ((ratio - 0.25) * 58)).round();
    return raw.clamp(45, 100);
  }
}
