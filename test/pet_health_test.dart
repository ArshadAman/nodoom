import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:no_doom/core/database/app_database.dart';
import 'package:no_doom/core/utils/pet_health.dart';

void main() {
  group('Pip Pet Health & Cure System', () {
    test('vitality and stage progress from healthy to dead across 0h-8h', () {
      expect(
        PetHealthCalculator.computeStage(30, curedToday: false),
        PetStage.healthy,
      );
      expect(
        PetHealthCalculator.computeVitalityPercent(0, curedToday: false),
        100,
      );

      expect(
        PetHealthCalculator.computeStage(150, curedToday: false),
        PetStage.wilting,
      );
      expect(
        PetHealthCalculator.computeStage(360, curedToday: false),
        PetStage.dying,
      );
      expect(
        PetHealthCalculator.computeStage(480, curedToday: false),
        PetStage.dead,
      );
      expect(
        PetHealthCalculator.computeAge(30, curedToday: false),
        PetAge.baby,
      );
      expect(
        PetHealthCalculator.computeAge(150, curedToday: false),
        PetAge.adult,
      );
      expect(
        PetHealthCalculator.computeAge(360, curedToday: false),
        PetAge.elder,
      );
      expect(
        PetHealthCalculator.computeAge(480, curedToday: false),
        PetAge.dead,
      );
      expect(
        PetHealthCalculator.computeVitalityPercent(480, curedToday: false),
        0,
      );
    });

    test('curePipWithDirectPack revives Pip for today and resets next day',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureInitialized();

      await db.curePipWithDirectPack(
        dateKey: '2026-11-29',
        currentTotalMinutes: 480,
        priceInr: 29,
      );
      final settings = await db.getSettings();
      expect(settings.lastCuredDateKey, '2026-11-29');
      expect(settings.curedAtMinutes, 480);

      // Immediately after cure at 480m: effective usage is 0m -> healthy Baby
      expect(
        PetHealthCalculator.computeStage(
          480,
          curedToday: settings.lastCuredDateKey == '2026-11-29',
          curedAtMinutes: settings.curedAtMinutes,
        ),
        PetStage.healthy,
      );

      // If user keeps scrolling +120m (total 600m), Pip ages to Adult (wilting)
      expect(
        PetHealthCalculator.computeStage(
          600,
          curedToday: settings.lastCuredDateKey == '2026-11-29',
          curedAtMinutes: settings.curedAtMinutes,
        ),
        PetStage.wilting,
      );

      // Next day (midnight rollover): lastCuredDateKey != new dateKey
      expect(
        PetHealthCalculator.computeStage(
          0,
          curedToday: settings.lastCuredDateKey == '2026-11-30',
        ),
        PetStage.healthy,
      );
    });

    test('Cure resets 60% usage & Revive resets 100% usage while keeping full reports',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureInitialized();

      await db.upsertRestrictedApp(
        RestrictedAppsCompanion.insert(
          packageName: 'com.instagram.android',
          appName: 'Instagram',
          dailyLimitMinutes: const Value(45),
        ),
      );
      await db.addUsageMinutes(
        dateKey: '2026-11-29',
        packageName: 'com.instagram.android',
        deltaMinutes: 100,
        limitMinutes: 45,
      );

      // Cure (₹10) -> 60% of 100m = 60m offset; report still has 100m
      await db.curePipWithDirectPack(
        dateKey: '2026-11-29',
        currentTotalMinutes: 100,
        priceInr: 10,
      );
      var settings = await db.getSettings();
      expect(
        db.parseEnforcementOffsets(settings, '2026-11-29')['com.instagram.android'],
        60,
      );
      var reportRecords = await db.getUsageForDateRange(['2026-11-29']);
      expect(reportRecords.first.usedMinutes, 100);

      // Revive (₹29) -> 100% of 100m = 100m offset; report still has 100m
      await db.curePipWithDirectPack(
        dateKey: '2026-11-29',
        currentTotalMinutes: 100,
        priceInr: 29,
      );
      settings = await db.getSettings();
      expect(
        db.parseEnforcementOffsets(settings, '2026-11-29')['com.instagram.android'],
        100,
      );
      reportRecords = await db.getUsageForDateRange(['2026-11-29']);
      expect(reportRecords.first.usedMinutes, 100);
    });

    test('3-hour death window across midnight wipes family & streak if not revived',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureInitialized();

      await db.upsertRestrictedApp(
        RestrictedAppsCompanion.insert(
          packageName: 'com.instagram.android',
          appName: 'Instagram',
          dailyLimitMinutes: const Value(45),
        ),
      );
      // Earn 1 clean day streak & 5 bonus minutes
      await db.addUsageMinutes(
        dateKey: '2026-11-28',
        packageName: 'com.instagram.android',
        deltaMinutes: 30,
        limitMinutes: 45,
      );
      final earned = await db.evaluateDailyStreakRewardIfNeeded(
        now: DateTime(2026, 11, 29, 9, 0),
      );
      expect(earned, 5);
      expect((await db.getSettings()).streakDays, 1);
      expect((await db.getSettings()).bonusFocusMinutes, 5);

      // Pookie dies at 11:30 PM
      final deathTime = DateTime(2026, 11, 29, 23, 30);
      await db.markPipDiedIfNeeded(deathTime);

      // At 12:15 AM (after midnight, 45m elapsed): still within 3h window -> NOT lost yet
      expect(
        await db.checkAndApplyFamilyLossIfExpired(DateTime(2026, 11, 30, 0, 15)),
        isFalse,
      );
      expect((await db.getSettings()).familyLost, isFalse);

      // At 2:31 AM (3h 1m elapsed): expired -> family & streak wiped!
      expect(
        await db.checkAndApplyFamilyLossIfExpired(DateTime(2026, 11, 30, 2, 31)),
        isTrue,
      );
      final afterLoss = await db.getSettings();
      expect(afterLoss.familyLost, isTrue);
      expect(afterLoss.streakDays, 0);
      expect(afterLoss.bonusFocusMinutes, 0);
    });

    test('brand-new Day-0 install does not award fake Day-1 streak or bonus', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureInitialized();

      final now = DateTime.now();
      await db.upsertRestrictedApp(
        RestrictedAppsCompanion.insert(
          packageName: 'com.android.chrome',
          appName: 'Chrome',
          dailyLimitMinutes: const Value(45),
        ),
      );

      final earned = await db.evaluateDailyStreakRewardIfNeeded(now: now);
      expect(earned, 0);
      final s = await db.getSettings();
      expect(s.streakDays, 0);
      expect(s.bonusFocusMinutes, 0);
    });
  });
}
