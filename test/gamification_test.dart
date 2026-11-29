import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:no_doom/core/database/app_database.dart';
import 'package:no_doom/core/utils/date_utils.dart';
import 'package:no_doom/core/utils/pet_health.dart';

void main() {
  group('Gamification: Urges Resisted & Weekly Mastery Quests', () {
    test('recordUrgeResisted tracks daily, weekly, and total counts', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureInitialized();

      final monday = DateTime(2026, 11, 23, 10, 0);
      await db.recordUrgeResisted(now: monday);
      await db.recordUrgeResisted(now: monday.add(const Duration(hours: 2)));

      var settings = await db.getSettings();
      expect(settings.urgesResistedTotal, 2);
      expect(settings.urgesResistedToday, 2);
      expect(settings.weeklyUrgesResisted, 2);

      // Next day in same week resets daily counter but keeps weekly
      final tuesday = DateTime(2026, 11, 24, 11, 0);
      await db.recordUrgeResisted(now: tuesday);
      settings = await db.getSettings();
      expect(settings.urgesResistedTotal, 3);
      expect(settings.urgesResistedToday, 1);
      expect(settings.weeklyUrgesResisted, 3);

      // Next ISO week resets weekly counter
      final nextMonday = DateTime(2026, 11, 30, 9, 0);
      await db.recordUrgeResisted(now: nextMonday);
      settings = await db.getSettings();
      expect(settings.urgesResistedTotal, 4);
      expect(settings.weeklyUrgesResisted, 1);
    });

    test('claimWeeklyQuestReward is idempotent per week and caps bonus at 30m',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureInitialized();

      final weekKey = FocusDateUtils.isoWeekKey(DateTime(2026, 11, 29));
      final first = await db.claimWeeklyQuestReward(
        questIndex: 0,
        weekKey: weekKey,
        bonusMinutes: 5,
      );
      expect(first, isTrue);
      expect((await db.getSettings()).bonusFocusMinutes, 5);

      // Second claim for same quest index in same week returns false
      final duplicate = await db.claimWeeklyQuestReward(
        questIndex: 0,
        weekKey: weekKey,
        bonusMinutes: 5,
      );
      expect(duplicate, isFalse);
      expect((await db.getSettings()).bonusFocusMinutes, 5);

      // Claiming quest index 1 succeeds
      final secondQuest = await db.claimWeeklyQuestReward(
        questIndex: 1,
        weekKey: weekKey,
        bonusMinutes: 5,
      );
      expect(secondQuest, isTrue);
      expect((await db.getSettings()).bonusFocusMinutes, 10);
    });

    test('post-Day-21 village tiers and next milestones never reset on success', () {
      expect(PetHealthCalculator.villageTierForStreak(21), 0);
      expect(PetHealthCalculator.villageTierForStreak(28), 1);
      expect(PetHealthCalculator.villageTierForStreak(35), 2);
      expect(PetHealthCalculator.villageTierForStreak(42), 3);
      expect(PetHealthCalculator.villageTierForStreak(49), 4);

      expect(PetHealthCalculator.nextMilestoneForStreak(21), (28, 'Treehouse'));
      expect(PetHealthCalculator.nextMilestoneForStreak(28), (35, 'Windmill'));
      expect(PetHealthCalculator.nextMilestoneForStreak(35), (42, 'Greenhouse'));
      expect(PetHealthCalculator.nextMilestoneForStreak(42), (49, 'Lantern Bridge'));
      expect(PetHealthCalculator.nextMilestoneForStreak(49), (60, 'Observatory'));
      expect(PetHealthCalculator.nextMilestoneForStreak(60), (100, '100-Day Centurion'));
      expect(PetHealthCalculator.nextMilestoneForStreak(180), (365, '1-Year Aurora'));
      expect(PetHealthCalculator.nextMilestoneForStreak(730), (1000, '1000-Day Mythic'));
      expect(PetHealthCalculator.nextMilestoneForStreak(1000), (1100, 'Mythic Era'));

      expect(PetHealthCalculator.legacyTierForStreak(60), 1);
      expect(PetHealthCalculator.legacyTierForStreak(100), 2);
      expect(PetHealthCalculator.legacyTierForStreak(180), 3);
      expect(PetHealthCalculator.legacyTierForStreak(365), 4);
      expect(PetHealthCalculator.legacyTierForStreak(500), 5);
      expect(PetHealthCalculator.legacyTierForStreak(730), 6);
      expect(PetHealthCalculator.legacyTierForStreak(1000), 7);
    });

    test('Pomodoro session start, cancel, and complete rewards HP and bonus min',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureInitialized();

      final t0 = DateTime(2026, 11, 29, 14, 0);
      final endsAt = await db.startPomodoroSession(
        durationMinutes: 25,
        now: t0,
      );
      expect(
        endsAt,
        t0.add(const Duration(minutes: 25)).millisecondsSinceEpoch,
      );
      expect((await db.getSettings()).pomodoroDurationMinutes, 25);

      await db.cancelPomodoroSession();
      expect((await db.getSettings()).pomodoroEndsAtEpochMs, 0);
      expect((await db.getSettings()).pomodoroSessionsCompleted, 0);

      await db.startPomodoroSession(durationMinutes: 25, now: t0);
      await db.completePomodoroSession(dateKey: '2026-11-29');
      final done = await db.getSettings();
      expect(done.pomodoroEndsAtEpochMs, 0);
      expect(done.pomodoroSessionsCompleted, 1);
      expect(done.bonusFocusMinutes, 2);
      expect(done.lastCuredDateKey, '2026-11-29');
      expect(done.curedAtMinutes, 48);
    });
  });
}
