import 'package:flutter_test/flutter_test.dart';
import 'package:no_doom/core/utils/sleep_schedule.dart';

void main() {
  group('SleepScheduleUtils & auto dark mode', () {
    test('detects overnight sleep window accurately', () {
      expect(
        SleepScheduleUtils.isWithinTimeWindow(
          DateTime(2026, 11, 29, 23, 30),
          startHour: 23,
          startMinute: 0,
          endHour: 7,
          endMinute: 0,
        ),
        isTrue,
      );
      expect(
        SleepScheduleUtils.isWithinTimeWindow(
          DateTime(2026, 11, 30, 6, 45),
          startHour: 23,
          startMinute: 0,
          endHour: 7,
          endMinute: 0,
        ),
        isTrue,
      );
      expect(
        SleepScheduleUtils.isWithinTimeWindow(
          DateTime(2026, 11, 30, 14, 0),
          startHour: 23,
          startMinute: 0,
          endHour: 7,
          endMinute: 0,
        ),
        isFalse,
      );
    });

    test('shouldUseDarkMode activates in evening (19:00-07:00) or simLateNight',
        () {
      expect(
        SleepScheduleUtils.shouldUseDarkMode(
          DateTime(2026, 11, 29, 20, 0),
          sleepStartHour: 23,
          sleepStartMinute: 0,
          sleepEndHour: 7,
          sleepEndMinute: 0,
        ),
        isTrue,
      );
      expect(
        SleepScheduleUtils.shouldUseDarkMode(
          DateTime(2026, 11, 29, 11, 0),
          sleepStartHour: 23,
          sleepStartMinute: 0,
          sleepEndHour: 7,
          sleepEndMinute: 0,
        ),
        isFalse,
      );
      expect(
        SleepScheduleUtils.shouldUseDarkMode(
          DateTime(2026, 11, 29, 11, 0),
          sleepStartHour: 23,
          sleepStartMinute: 0,
          sleepEndHour: 7,
          sleepEndMinute: 0,
          simLateNight: true,
        ),
        isTrue,
      );
    });
  });
}
