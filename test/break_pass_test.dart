import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:no_doom/core/database/app_database.dart';

void main() {
  group('Single Break Pass & 1-per-day Pause', () {
    test('starter balance is 0 and single pass unlocks only target app', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureInitialized();

      expect(await db.getBreakPassBalance(), 0);

      final t0 = DateTime(2026, 11, 29, 10, 0);
      await db.purchaseAndUnlockSinglePass(
        packageName: 'com.instagram.android',
        durationMinutes: 10,
        pricePaise: 500,
        now: t0,
      );

      // Only Instagram is unlocked; YouTube remains locked.
      final igUnlock = await db.getActiveUnlockForApp(
        'com.instagram.android',
        now: t0.add(const Duration(minutes: 5)),
      );
      final ytUnlock = await db.getActiveUnlockForApp(
        'com.google.android.youtube',
        now: t0.add(const Duration(minutes: 5)),
      );
      expect(igUnlock, isNotNull);
      expect(igUnlock!.pricePaise, 500);
      expect(ytUnlock, isNull);

      // After 10 minutes, Instagram unlock expires.
      final expired = await db.getActiveUnlockForApp(
        'com.instagram.android',
        now: t0.add(const Duration(minutes: 11)),
      );
      expect(expired, isNull);
    });

    test('activateDailyPause allows once per day and resumeFocusLock clears it', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureInitialized();

      final t0 = DateTime(2026, 11, 29, 12, 0);
      final first = await db.activateDailyPause(dateKey: '2026-11-29', now: t0);
      expect(first, isTrue);

      final settings = await db.getSettings();
      expect(settings.focusLockPaused, isTrue);
      expect(settings.lastPauseDateKey, '2026-11-29');
      expect(
        settings.pausedUntilEpochMs,
        t0.add(const Duration(minutes: 15)).millisecondsSinceEpoch,
      );

      await db.resumeFocusLock();
      final resumed = await db.getSettings();
      expect(resumed.focusLockPaused, isFalse);
      expect(resumed.pausedUntilEpochMs, 0);

      // Cannot pause a second time on the same day.
      final second = await db.activateDailyPause(dateKey: '2026-11-29', now: t0);
      expect(second, isFalse);

      // Next day works again.
      final nextDay = await db.activateDailyPause(dateKey: '2026-11-30', now: t0);
      expect(nextDay, isTrue);
    });

    test('getSpendSummary computes per-app unlock counts and actual INR spend', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureInitialized();

      final t0 = DateTime(2026, 11, 29, 9, 0);
      await db.purchaseAndUnlockSinglePass(
        packageName: 'com.instagram.android',
        durationMinutes: 5,
        pricePaise: 250,
        now: t0,
      );
      await db.purchaseAndUnlockSinglePass(
        packageName: 'com.instagram.android',
        durationMinutes: 25,
        pricePaise: 1250,
        now: t0.add(const Duration(hours: 1)),
      );
      await db.purchaseAndUnlockSinglePass(
        packageName: 'com.google.android.youtube',
        durationMinutes: 60,
        pricePaise: 3000,
        now: t0.add(const Duration(hours: 2)),
      );

      final summary = await db.getSpendSummary(
        since: DateTime(2026, 11, 29, 0, 0),
      );
      expect(summary.totalUnlocks, 3);
      expect(summary.estimatedSpendInr, 45); // (250 + 1250 + 3000) / 100 = 45
      expect(summary.countsByPackage['com.instagram.android'], 2);
      expect(summary.countsByPackage['com.google.android.youtube'], 1);
    });

    test('getSpendSummary does not charge ₹ for free earned Quest Bonus unlocks', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureInitialized();

      await db.updateSettings(
        const AppSettingsCompanion(bonusFocusMinutes: Value(10)),
      );
      final ok = await db.consumeBonusFocusMinutes(
        packageName: 'com.android.chrome',
        minutes: 5,
        now: DateTime(2026, 11, 30, 9, 0),
      );
      expect(ok, isTrue);

      final summary = await db.getSpendSummary(
        since: DateTime(2026, 11, 30, 0, 0),
      );
      expect(summary.totalUnlocks, 1);
      expect(summary.estimatedSpendInr, 0);
    });
  });
}
