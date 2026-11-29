import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:no_doom/core/database/app_database.dart';
import 'package:no_doom/core/utils/date_utils.dart';

void main() {
  group('Local midnight reset', () {
    test('date keys roll over cleanly at local midnight', () {
      final beforeMidnight = DateTime(2026, 11, 29, 23, 59, 59);
      final atMidnight = DateTime(2026, 11, 30, 0, 0, 0);

      expect(FocusDateUtils.toDateKey(beforeMidnight), '2026-11-29');
      expect(FocusDateUtils.toDateKey(atMidnight), '2026-11-30');
      expect(
        FocusDateUtils.nextLocalMidnight(beforeMidnight),
        DateTime(2026, 11, 30, 0, 0, 0),
      );
    });

    test('usage records isolate by dateKey across midnight without losing history',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureInitialized();

      const pkg = 'com.instagram.android';
      await db.addUsageMinutes(
        dateKey: '2026-11-29',
        packageName: pkg,
        deltaMinutes: 60,
        limitMinutes: 60,
      );
      await db.addUsageMinutes(
        dateKey: '2026-11-30',
        packageName: pkg,
        deltaMinutes: 15,
        limitMinutes: 60,
      );

      final day1 = await db.getUsageForDateRange(['2026-11-29']);
      final day2 = await db.getUsageForDateRange(['2026-11-30']);

      expect(day1.single.usedMinutes, 60);
      expect(day2.single.usedMinutes, 15);
    });
  });
}
