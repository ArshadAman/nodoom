/// Sleep-schedule & device-timing utilities for automatic Dark Mode
/// and late-night 2x Pookie health drain.
abstract final class SleepScheduleUtils {
  /// Returns true if [now]'s local time falls within `[startHour:startMinute, endHour:endMinute)`.
  /// Supports overnight windows (e.g. 23:00 -> 07:00) as well as same-day windows.
  static bool isWithinTimeWindow(
    DateTime now, {
    required int startHour,
    required int startMinute,
    required int endHour,
    required int endMinute,
  }) {
    final local = now.isUtc ? now.toLocal() : now;
    final currentMin = local.hour * 60 + local.minute;
    final startMin = startHour * 60 + startMinute;
    final endMin = endHour * 60 + endMinute;

    if (startMin == endMin) return false;
    if (startMin < endMin) {
      return currentMin >= startMin && currentMin < endMin;
    }
    // Overnight wrap (e.g., 23:00 to 07:00)
    return currentMin >= startMin || currentMin < endMin;
  }

  /// Automatic Dark Mode: active during 19:00–07:00 OR during the user's Sleep–Wake window.
  static bool shouldUseDarkMode(
    DateTime now, {
    required int sleepStartHour,
    required int sleepStartMinute,
    required int sleepEndHour,
    required int sleepEndMinute,
    bool simLateNight = false,
  }) {
    if (simLateNight) return true;
    final inEveningWindow = isWithinTimeWindow(
      now,
      startHour: 19,
      startMinute: 0,
      endHour: 7,
      endMinute: 0,
    );
    final inSleepWindow = isWithinTimeWindow(
      now,
      startHour: sleepStartHour,
      startMinute: sleepStartMinute,
      endHour: sleepEndHour,
      endMinute: sleepEndMinute,
    );
    return inEveningWindow || inSleepWindow;
  }

  static String formatTime(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mStr = minute.toString().padLeft(2, '0');
    return '$h12:$mStr $period';
  }
}
