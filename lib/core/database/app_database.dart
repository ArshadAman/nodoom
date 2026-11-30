import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables.dart';
import '../utils/date_utils.dart';
import '../utils/pet_health.dart';

part 'app_database.g.dart';

class BreakPassSpendSummary {
  const BreakPassSpendSummary({
    required this.totalUnlocks,
    required this.estimatedSpendInr,
    required this.countsByPackage,
  });

  final int totalUnlocks;
  final int estimatedSpendInr;
  final Map<String, int> countsByPackage;
}

class UrgeRecordResult {
  const UrgeRecordResult({
    required this.awarded,
    required this.urgesToday,
    required this.urgeProgress,
    this.earnedFreePass = false,
    this.reason,
  });

  final bool awarded;
  final int urgesToday;
  final int urgeProgress;
  final bool earnedFreePass;
  final String? reason; // 'daily_cap' | 'cooldown'
}

@DriftDatabase(
  tables: [
    RestrictedApps,
    DailyUsageRecords,
    BreakPassUnlocks,
    BreakPassLedger,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'no_doom_db'));

  @override
  int get schemaVersion => 14;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (migrator, from, to) async {
          if (from < 2) {
            await migrator.addColumn(appSettings, appSettings.notificationsEnabled);
            await migrator.addColumn(appSettings, appSettings.eveningRecapHour);
            await migrator.addColumn(appSettings, appSettings.eveningRecapMinute);
          }
          if (from < 3) {
            await migrator.addColumn(appSettings, appSettings.lastCuredDateKey);
          }
          if (from < 4) {
            await migrator.addColumn(appSettings, appSettings.statusBarPetEnabled);
          }
          if (from < 5) {
            await migrator.addColumn(appSettings, appSettings.curedAtMinutes);
          }
          if (from < 6) {
            await migrator.addColumn(appSettings, appSettings.sleepStartHour);
            await migrator.addColumn(appSettings, appSettings.sleepStartMinute);
            await migrator.addColumn(appSettings, appSettings.sleepEndHour);
            await migrator.addColumn(appSettings, appSettings.sleepEndMinute);
            await migrator.addColumn(
              appSettings,
              appSettings.lateNightPenaltyMinutes,
            );
            await migrator.addColumn(appSettings, appSettings.lateNightDateKey);
            await migrator.addColumn(appSettings, appSettings.simLateNight);
          }
          if (from < 7) {
            await migrator.addColumn(appSettings, appSettings.pausedUntilEpochMs);
            await migrator.addColumn(appSettings, appSettings.lastPauseDateKey);
            await migrator.addColumn(breakPassUnlocks, breakPassUnlocks.pricePaise);
          }
          if (from < 8) {
            await migrator.addColumn(appSettings, appSettings.streakDays);
            await migrator.addColumn(appSettings, appSettings.lastRewardedDateKey);
            await migrator.addColumn(appSettings, appSettings.bonusFocusMinutes);
            await migrator.addColumn(appSettings, appSettings.diedAtEpochMs);
            await migrator.addColumn(appSettings, appSettings.familyLost);
            await migrator.addColumn(appSettings, appSettings.enforcementOffsetsJson);
            await migrator.addColumn(appSettings, appSettings.enforcementOffsetsDateKey);
          }
          if (from < 9) {
            await migrator.addColumn(
              appSettings,
              appSettings.notificationGraceEnabled,
            );
          }
          if (from < 10) {
            await migrator.addColumn(appSettings, appSettings.urgesResistedTotal);
            await migrator.addColumn(appSettings, appSettings.urgesResistedToday);
            await migrator.addColumn(appSettings, appSettings.urgesResistedDateKey);
            await migrator.addColumn(appSettings, appSettings.weeklyQuestWeekKey);
            await migrator.addColumn(appSettings, appSettings.weeklyUrgesResisted);
            await migrator.addColumn(appSettings, appSettings.weeklyCleanDays);
            await migrator.addColumn(appSettings, appSettings.weeklySleepNights);
            await migrator.addColumn(appSettings, appSettings.weeklyClaimedMask);
            await migrator.addColumn(appSettings, appSettings.lastCelebratedLifeStage);
          }
          if (from < 11) {
            await migrator.addColumn(appSettings, appSettings.bestStreakDays);
            await migrator.addColumn(appSettings, appSettings.selectedBiomeIndex);
          }
          if (from < 12) {
            await migrator.addColumn(appSettings, appSettings.pomodoroEndsAtEpochMs);
            await migrator.addColumn(appSettings, appSettings.pomodoroDurationMinutes);
            await migrator.addColumn(appSettings, appSettings.pomodoroSessionsCompleted);
          }
          if (from < 13) {
            await migrator.addColumn(appSettings, appSettings.soundEffectsEnabled);
            await migrator.addColumn(appSettings, appSettings.pomodoroSoundscape);
          }
          if (from < 14) {
            await migrator.addColumn(
              appSettings,
              appSettings.pomodoroBreakEndsAtEpochMs,
            );
            await migrator.addColumn(appSettings, appSettings.urgePointsProgress);
            await migrator.addColumn(
              appSettings,
              appSettings.lastUrgeRecordedAtEpochMs,
            );
          }
        },
      );

  /// Ensures singleton settings row exists (0 starter passes; 1 daily 15m pause is the free grace).
  Future<void> ensureInitialized() async {
    final existing = await (select(appSettings)
          ..where((t) => t.id.equals(1)))
        .getSingleOrNull();
    if (existing == null) {
      await into(appSettings).insert(
        const AppSettingsCompanion(id: Value(1)),
      );
    }
  }

  Stream<AppSetting> watchSettings() {
    return (select(appSettings)..where((t) => t.id.equals(1)))
        .watchSingle();
  }

  Future<AppSetting> getSettings() async {
    await ensureInitialized();
    return (select(appSettings)..where((t) => t.id.equals(1))).getSingle();
  }

  Future<void> updateSettings(AppSettingsCompanion companion) async {
    await (update(appSettings)..where((t) => t.id.equals(1))).write(companion);
  }

  Stream<List<RestrictedApp>> watchRestrictedApps() {
    return (select(restrictedApps)
          ..orderBy([(t) => OrderingTerm.asc(t.appName)]))
        .watch();
  }

  Future<List<RestrictedApp>> getRestrictedApps() {
    return (select(restrictedApps)
          ..orderBy([(t) => OrderingTerm.asc(t.appName)]))
        .get();
  }

  Future<void> upsertRestrictedApp(RestrictedAppsCompanion entry) async {
    await into(restrictedApps).insertOnConflictUpdate(entry);
  }

  Future<void> removeRestrictedApp(String packageName) async {
    await (delete(restrictedApps)
          ..where((t) => t.packageName.equals(packageName)))
        .go();
  }

  Stream<List<DailyUsageRecord>> watchUsageForDate(String dateKey) {
    return (select(dailyUsageRecords)
          ..where((t) => t.dateKey.equals(dateKey)))
        .watch();
  }

  Future<List<DailyUsageRecord>> getUsageForDateRange(List<String> dateKeys) {
    return (select(dailyUsageRecords)
          ..where((t) => t.dateKey.isIn(dateKeys)))
        .get();
  }

  /// Ensures a row exists for [dateKey] + [packageName] and increments usage.
  Future<void> addUsageMinutes({
    required String dateKey,
    required String packageName,
    required int deltaMinutes,
    required int limitMinutes,
  }) async {
    final existing = await (select(dailyUsageRecords)
          ..where((t) =>
              t.dateKey.equals(dateKey) & t.packageName.equals(packageName)))
        .getSingleOrNull();

    final nextMinutes = ((existing?.usedMinutes ?? 0) + deltaMinutes).clamp(0, 1440);
    await into(dailyUsageRecords).insertOnConflictUpdate(
      DailyUsageRecordsCompanion(
        dateKey: Value(dateKey),
        packageName: Value(packageName),
        usedMinutes: Value(nextMinutes),
        limitMinutes: Value(limitMinutes),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Resets today's simulated usage to 0 and clears today's cure & penalty baselines.
  Future<void> resetUsageForDate(String dateKey) async {
    await (delete(dailyUsageRecords)..where((t) => t.dateKey.equals(dateKey)))
        .go();
    await updateSettings(
      const AppSettingsCompanion(
        lastCuredDateKey: Value(null),
        curedAtMinutes: Value(0),
        lateNightPenaltyMinutes: Value(0),
        lateNightDateKey: Value(null),
      ),
    );
  }

  /// Adds extra late-night 2x drain penalty minutes for [dateKey].
  Future<void> addLateNightPenalty({
    required String dateKey,
    required int extraMinutes,
  }) async {
    final s = await getSettings();
    final current = s.lateNightDateKey == dateKey ? s.lateNightPenaltyMinutes : 0;
    await updateSettings(
      AppSettingsCompanion(
        lateNightDateKey: Value(dateKey),
        lateNightPenaltyMinutes: Value((current + extraMinutes).clamp(0, 1440)),
      ),
    );
  }

  /// Computes current Break Pass balance from the immutable ledger.
  Stream<int> watchBreakPassBalance() {
    return select(breakPassLedger).watch().map(
          (rows) => rows.fold<int>(0, (sum, r) => sum + r.delta),
        );
  }

  Future<int> getBreakPassBalance() async {
    final rows = await select(breakPassLedger).get();
    return rows.fold<int>(0, (sum, r) => sum + r.delta);
  }

  Future<void> addBreakPassTokens(int amount, String reason) async {
    await into(breakPassLedger).insert(
      BreakPassLedgerCompanion.insert(delta: amount, reason: reason),
    );
  }

  /// Consumes 1 Break Pass to unlock ONLY [packageName] for [durationMinutes].
  /// Returns false if balance is 0.
  Future<bool> consumeBreakPassForApp({
    required String packageName,
    required int durationMinutes,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();
    return transaction(() async {
      final balance = await getBreakPassBalance();
      if (balance <= 0) return false;

      await into(breakPassLedger).insert(
        BreakPassLedgerCompanion.insert(
          delta: -1,
          reason: 'Break Pass used for $packageName',
        ),
      );

      await into(breakPassUnlocks).insert(
        BreakPassUnlocksCompanion.insert(
          packageName: packageName,
          unlockedAt: currentTime,
          expiresAt: currentTime.add(Duration(minutes: durationMinutes)),
          durationMinutes: durationMinutes,
        ),
      );
      return true;
    });
  }

  /// Purchases and immediately consumes a single-app Break Pass (50 paise/min).
  Future<void> purchaseAndUnlockSinglePass({
    required String packageName,
    required int durationMinutes,
    required int pricePaise,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();
    await transaction(() async {
      await into(breakPassLedger).insert(
        BreakPassLedgerCompanion.insert(
          delta: 0,
          reason:
              'Single Break Pass ($durationMinutes min · ₹${(pricePaise / 100).toStringAsFixed(pricePaise % 100 == 0 ? 0 : 2)}) for $packageName',
        ),
      );

      await into(breakPassUnlocks).insert(
        BreakPassUnlocksCompanion.insert(
          packageName: packageName,
          unlockedAt: currentTime,
          expiresAt: currentTime.add(Duration(minutes: durationMinutes)),
          durationMinutes: durationMinutes,
          pricePaise: Value(pricePaise),
        ),
      );
    });
  }

  /// Activates the 1-time-per-day 15-minute Focus Lock pause.
  /// Returns true if activated, false if today's daily pause was already used.
  Future<bool> activateDailyPause({
    required String dateKey,
    int durationMinutes = 15,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();
    return transaction(() async {
      final settings = await getSettings();
      if (settings.lastPauseDateKey == dateKey) {
        return false;
      }
      final untilMs = currentTime
          .add(Duration(minutes: durationMinutes))
          .millisecondsSinceEpoch;
      await updateSettings(
        AppSettingsCompanion(
          focusLockPaused: const Value(true),
          pausedUntilEpochMs: Value(untilMs),
          lastPauseDateKey: Value(dateKey),
        ),
      );
      return true;
    });
  }

  /// Resumes Focus Lock immediately (either user-triggered early or timer expired).
  Future<void> resumeFocusLock() async {
    await updateSettings(
      const AppSettingsCompanion(
        focusLockPaused: Value(false),
        pausedUntilEpochMs: Value(0),
      ),
    );
  }

  Stream<List<BreakPassUnlock>> watchAllUnlocks() {
    return select(breakPassUnlocks).watch();
  }

  Future<BreakPassUnlock?> getActiveUnlockForApp(
    String packageName, {
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();
    final rows = await (select(breakPassUnlocks)
          ..where((t) =>
              t.packageName.equals(packageName) &
              t.expiresAt.isBiggerThanValue(currentTime))
          ..orderBy([(t) => OrderingTerm.desc(t.expiresAt)])
          ..limit(1))
        .get();
    return rows.isEmpty ? null : rows.first;
  }

  Future<int> getBreakPassesUsedSince(DateTime since) async {
    final rows = await (select(breakPassUnlocks)
          ..where((t) => t.unlockedAt.isBiggerOrEqualValue(since)))
        .get();
    return rows.length;
  }

  /// Computes per-app unlock counts and actual INR spend (50 paise/min) since [since].
  Future<BreakPassSpendSummary> getSpendSummary({
    required DateTime since,
    int fallbackPaisePerMin = 50,
  }) async {
    final rows = await (select(breakPassUnlocks)
          ..where((t) => t.unlockedAt.isBiggerOrEqualValue(since)))
        .get();
    final countsByPackage = <String, int>{};
    var totalPaise = 0;
    for (final r in rows) {
      countsByPackage[r.packageName] =
          (countsByPackage[r.packageName] ?? 0) + 1;
      totalPaise += r.pricePaise > 0 ? r.pricePaise : 0;
    }
    return BreakPassSpendSummary(
      totalUnlocks: rows.length,
      estimatedSpendInr: (totalPaise / 100).round(),
      countsByPackage: countsByPackage,
    );
  }

  /// Parses today's per-package enforcement offsets (0 if stale dateKey).
  Map<String, int> parseEnforcementOffsets(AppSetting settings, String dateKey) {
    if (settings.enforcementOffsetsDateKey != dateKey) return {};
    try {
      final decoded = jsonDecode(settings.enforcementOffsetsJson);
      if (decoded is Map) {
        return decoded.map(
          (k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),
        );
      }
    } catch (_) {}
    return {};
  }

  /// Records death timestamp when Pookie reaches 8h+ (starts 3-hour revive clock, even across midnight).
  Future<void> markPipDiedIfNeeded(DateTime now) async {
    final settings = await getSettings();
    if (settings.diedAtEpochMs > 0) return;
    await updateSettings(
      AppSettingsCompanion(
        diedAtEpochMs: Value(now.millisecondsSinceEpoch),
      ),
    );
  }

  /// Checks if the 3-hour revive window expired; if so, wipes Pookie's family & life assets.
  Future<bool> checkAndApplyFamilyLossIfExpired(DateTime now) async {
    final settings = await getSettings();
    if (settings.diedAtEpochMs <= 0) return false;
    final elapsedMs = now.millisecondsSinceEpoch - settings.diedAtEpochMs;
    if (elapsedMs < PetHealthCalculator.reviveWindow.inMilliseconds) {
      return false;
    }
    await updateSettings(
      const AppSettingsCompanion(
        streakDays: Value(0),
        bonusFocusMinutes: Value(0),
        familyLost: Value(true),
        diedAtEpochMs: Value(0),
      ),
    );
    return true;
  }

  /// Awards +1 streak day and +5 Bonus Focus Minutes (max 30) if yesterday stayed under all limits.
  Future<int> evaluateDailyStreakRewardIfNeeded({required DateTime now}) async {
    final yesterday = now.subtract(const Duration(days: 1));
    final yesterdayKey = FocusDateUtils.toDateKey(yesterday);
    return transaction(() async {
      final settings = await getSettings();
      if (settings.lastRewardedDateKey == yesterdayKey) return 0;
      if (settings.diedAtEpochMs > 0) return 0;

      final apps = await getRestrictedApps();
      if (apps.isEmpty) return 0;

      final records = await getUsageForDateRange([yesterdayKey]);
      final startOfToday = FocusDateUtils.startOfLocalDay(now);
      final hasYesterdayPresence = records.isNotEmpty ||
          apps.any((app) => app.createdAt.isBefore(startOfToday));
      if (!hasYesterdayPresence) {
        await updateSettings(
          AppSettingsCompanion(
            lastRewardedDateKey: Value(yesterdayKey),
          ),
        );
        return 0;
      }

      final usageMap = {for (final r in records) r.packageName: r.usedMinutes};
      final allUnderLimit = apps.every(
        (app) => (usageMap[app.packageName] ?? 0) <= app.dailyLimitMinutes,
      );

      if (!allUnderLimit) {
        await updateSettings(
          AppSettingsCompanion(
            lastRewardedDateKey: Value(yesterdayKey),
            streakDays: const Value(0),
          ),
        );
        return 0;
      }

      final nextStreak = settings.streakDays + 1;
      final nextBest =
          nextStreak > settings.bestStreakDays ? nextStreak : settings.bestStreakDays;
      final nextBonus = (settings.bonusFocusMinutes +
              PetHealthCalculator.bonusMinutesPerCleanDay)
          .clamp(0, PetHealthCalculator.maxBonusMinutesBank);
      final weekKey = FocusDateUtils.isoWeekKey(yesterday);
      final sameWeek = settings.weeklyQuestWeekKey == weekKey;
      final cleanSleep = settings.lateNightDateKey != yesterdayKey ||
          settings.lateNightPenaltyMinutes == 0;

      await updateSettings(
        AppSettingsCompanion(
          streakDays: Value(nextStreak),
          bestStreakDays: Value(nextBest),
          bonusFocusMinutes: Value(nextBonus),
          lastRewardedDateKey: Value(yesterdayKey),
          familyLost: const Value(false),
          weeklyQuestWeekKey: Value(weekKey),
          weeklyUrgesResisted:
              Value(sameWeek ? settings.weeklyUrgesResisted : 0),
          weeklyCleanDays: Value((sameWeek ? settings.weeklyCleanDays : 0) + 1),
          weeklySleepNights: Value(
            (sameWeek ? settings.weeklySleepNights : 0) + (cleanSleep ? 1 : 0),
          ),
          weeklyClaimedMask: Value(sameWeek ? settings.weeklyClaimedMask : 0),
        ),
      );
      return PetHealthCalculator.bonusMinutesPerCleanDay;
    });
  }

  static const int maxUrgesPerDay = 5;
  static const int urgeCooldownMs = 60 * 1000;
  static const int urgePointsPerFreePass = 30;

  /// Records a resisted urge when the user leaves a locked app instead of paying.
  /// Enforces max 5/day and a 60s cooldown; every 30 Urge Points grants 1 Free 10m Break Pass.
  Future<UrgeRecordResult> recordUrgeResisted({DateTime? now}) async {
    final currentTime = now ?? DateTime.now();
    final nowMs = currentTime.millisecondsSinceEpoch;
    final todayKey = FocusDateUtils.toDateKey(currentTime);
    final weekKey = FocusDateUtils.isoWeekKey(currentTime);

    return transaction(() async {
      final settings = await getSettings();
      final sameDay = settings.urgesResistedDateKey == todayKey;
      final todayCount = sameDay ? settings.urgesResistedToday : 0;

      if (todayCount >= maxUrgesPerDay) {
        return UrgeRecordResult(
          awarded: false,
          urgesToday: todayCount,
          urgeProgress: settings.urgePointsProgress,
          reason: 'daily_cap',
        );
      }

      if (settings.lastUrgeRecordedAtEpochMs > 0 &&
          (nowMs - settings.lastUrgeRecordedAtEpochMs) < urgeCooldownMs) {
        return UrgeRecordResult(
          awarded: false,
          urgesToday: todayCount,
          urgeProgress: settings.urgePointsProgress,
          reason: 'cooldown',
        );
      }

      final sameWeek = settings.weeklyQuestWeekKey == weekKey;
      final nextProgressRaw = settings.urgePointsProgress + 1;
      final earnedFreePass = nextProgressRaw >= urgePointsPerFreePass;
      final nextProgress =
          earnedFreePass ? nextProgressRaw - urgePointsPerFreePass : nextProgressRaw;

      await updateSettings(
        AppSettingsCompanion(
          urgesResistedTotal: Value(settings.urgesResistedTotal + 1),
          urgesResistedToday: Value(todayCount + 1),
          urgesResistedDateKey: Value(todayKey),
          weeklyQuestWeekKey: Value(weekKey),
          weeklyUrgesResisted:
              Value((sameWeek ? settings.weeklyUrgesResisted : 0) + 1),
          weeklyCleanDays: Value(sameWeek ? settings.weeklyCleanDays : 0),
          weeklySleepNights: Value(sameWeek ? settings.weeklySleepNights : 0),
          weeklyClaimedMask: Value(sameWeek ? settings.weeklyClaimedMask : 0),
          urgePointsProgress: Value(nextProgress),
          lastUrgeRecordedAtEpochMs: Value(nowMs),
        ),
      );

      if (earnedFreePass) {
        await into(breakPassLedger).insert(
          BreakPassLedgerCompanion.insert(
            delta: 1,
            reason: 'Earned 1 Free 10m Break Pass (30 Urge Points)',
          ),
        );
      }

      return UrgeRecordResult(
        awarded: true,
        urgesToday: todayCount + 1,
        urgeProgress: nextProgress,
        earnedFreePass: earnedFreePass,
      );
    });
  }

  /// Claims a Weekly Mastery Quest reward (+5 Bonus Focus Min, capped at 30).
  Future<bool> claimWeeklyQuestReward({
    required int questIndex,
    required String weekKey,
    int bonusMinutes = 5,
  }) async {
    if (questIndex < 0 || questIndex > 2) return false;
    return transaction(() async {
      final settings = await getSettings();
      final sameWeek = settings.weeklyQuestWeekKey == weekKey;
      final currentMask = sameWeek ? settings.weeklyClaimedMask : 0;
      final bit = 1 << questIndex;
      if ((currentMask & bit) != 0) return false;

      final nextBonus = (settings.bonusFocusMinutes + bonusMinutes)
          .clamp(0, PetHealthCalculator.maxBonusMinutesBank);
      await updateSettings(
        AppSettingsCompanion(
          weeklyQuestWeekKey: Value(weekKey),
          weeklyUrgesResisted:
              Value(sameWeek ? settings.weeklyUrgesResisted : 0),
          weeklyCleanDays: Value(sameWeek ? settings.weeklyCleanDays : 0),
          weeklySleepNights: Value(sameWeek ? settings.weeklySleepNights : 0),
          weeklyClaimedMask: Value(currentMask | bit),
          bonusFocusMinutes: Value(nextBonus),
        ),
      );
      return true;
    });
  }

  /// Starts a Pookie Pomodoro focus session for [durationMinutes].
  Future<int> startPomodoroSession({
    required int durationMinutes,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();
    final endsAtMs = currentTime
        .add(Duration(minutes: durationMinutes))
        .millisecondsSinceEpoch;
    await updateSettings(
      AppSettingsCompanion(
        pomodoroEndsAtEpochMs: Value(endsAtMs),
        pomodoroDurationMinutes: Value(durationMinutes),
      ),
    );
    return endsAtMs;
  }

  /// Ends a Pomodoro session early without penalty or reward.
  Future<void> cancelPomodoroSession() async {
    await updateSettings(
      const AppSettingsCompanion(
        pomodoroEndsAtEpochMs: Value(0),
      ),
    );
  }

  /// Maps Pomodoro duration (15/25/50m) to immediate global break minutes (3/5/10m).
  static int pomodoroBreakMinutesForDuration(int durationMinutes) {
    if (durationMinutes >= 50) return 10;
    if (durationMinutes >= 25) return 5;
    return 3;
  }

  /// Completes a Pomodoro session: immediate global break window (3/5/10m) & +10% Pookie HP heal (48m credit).
  Future<int> completePomodoroSession({
    required String dateKey,
    DateTime? now,
  }) async {
    final currentTime = now ?? DateTime.now();
    return transaction(() async {
      final settings = await getSettings();
      final breakMinutes =
          pomodoroBreakMinutesForDuration(settings.pomodoroDurationMinutes);
      final breakEndsAtMs = currentTime
          .add(Duration(minutes: breakMinutes))
          .millisecondsSinceEpoch;
      final prevCuredAt =
          settings.lastCuredDateKey == dateKey ? settings.curedAtMinutes : 0;
      await updateSettings(
        AppSettingsCompanion(
          pomodoroEndsAtEpochMs: const Value(0),
          pomodoroBreakEndsAtEpochMs: Value(breakEndsAtMs),
          pomodoroSessionsCompleted:
              Value(settings.pomodoroSessionsCompleted + 1),
          lastCuredDateKey: Value(dateKey),
          curedAtMinutes: Value(prevCuredAt + 48),
        ),
      );
      return breakMinutes;
    });
  }

  /// Consumes earned free Bonus Focus Minutes to unlock a locked app without paying.
  Future<bool> consumeBonusFocusMinutes({
    required String packageName,
    required int minutes,
    DateTime? now,
  }) async {
    if (minutes <= 0) return false;
    final currentTime = now ?? DateTime.now();
    return transaction(() async {
      final settings = await getSettings();
      if (settings.bonusFocusMinutes < minutes) return false;

      await updateSettings(
        AppSettingsCompanion(
          bonusFocusMinutes: Value(settings.bonusFocusMinutes - minutes),
        ),
      );
      await into(breakPassLedger).insert(
        BreakPassLedgerCompanion.insert(
          delta: 0,
          reason: 'Used $minutes Bonus Focus Min (earned) for $packageName',
        ),
      );
      await into(breakPassUnlocks).insert(
        BreakPassUnlocksCompanion.insert(
          packageName: packageName,
          unlockedAt: currentTime,
          expiresAt: currentTime.add(Duration(minutes: minutes)),
          durationMinutes: minutes,
          pricePaise: const Value(0),
        ),
      );
      return true;
    });
  }

  /// Cures Pookie early (₹10 Cure Pack -> resets 60% of current app usage)
  /// or revives him within 3h (₹29 Revive Pack -> resets 100% of current app usage).
  /// Reports (DailyUsageRecords) are NOT reset and continue showing full screentime.
  Future<void> curePipWithDirectPack({
    required String dateKey,
    int currentTotalMinutes = 0,
    int priceInr = 29,
  }) async {
    final isCure = priceInr <= 10;
    final resetFraction = isCure ? 0.60 : 1.0;
    final label = isCure ? 'Pookie Cure Pack (₹10 · 60% reset)' : 'Pookie Revive Pack (₹29 · 100% reset)';

    await transaction(() async {
      final records = await getUsageForDateRange([dateKey]);
      final apps = await getRestrictedApps();
      final offsets = <String, int>{};
      for (final app in apps) {
        final used = records
                .where((r) => r.packageName == app.packageName)
                .firstOrNull
                ?.usedMinutes ??
            0;
        if (used > 0) {
          offsets[app.packageName] = (used * resetFraction).round();
        }
      }

      await into(breakPassLedger).insert(
        BreakPassLedgerCompanion.insert(
          delta: 0,
          reason: '$label on $dateKey',
        ),
      );
      await updateSettings(
        AppSettingsCompanion(
          lastCuredDateKey: Value(dateKey),
          curedAtMinutes: Value(currentTotalMinutes),
          diedAtEpochMs: const Value(0),
          familyLost: const Value(false),
          enforcementOffsetsJson: Value(jsonEncode(offsets)),
          enforcementOffsetsDateKey: Value(dateKey),
        ),
      );
    });
  }

  /// Seeds realistic 7-day sample history if the user wants to preview Weekly Report.
  Future<void> seedSampleWeeklyHistoryIfEmpty(
    List<RestrictedApp> apps, {
    DateTime? anchor,
  }) async {
    if (apps.isEmpty) return;
    final keys = FocusDateUtils.trailingDateKeys(anchor ?? DateTime.now(), days: 7);
    final pastKeys = keys.sublist(0, keys.length - 1);
    final existing = await getUsageForDateRange(pastKeys);
    if (existing.isNotEmpty) return;

    for (var dayIdx = 0; dayIdx < pastKeys.length; dayIdx++) {
      final key = pastKeys[dayIdx];
      for (var appIdx = 0; appIdx < apps.length; appIdx++) {
        final app = apps[appIdx];
        final factor = 0.5 + ((dayIdx + appIdx) % 4) * 0.16;
        final used = (app.dailyLimitMinutes * factor).round().clamp(5, app.dailyLimitMinutes + 10);
        await into(dailyUsageRecords).insertOnConflictUpdate(
          DailyUsageRecordsCompanion(
            dateKey: Value(key),
            packageName: Value(app.packageName),
            usedMinutes: Value(used),
            limitMinutes: Value(app.dailyLimitMinutes),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }
    }
  }

  /// Exports rewards, streaks, Pookie world progress, and settings as JSON
  /// so users can preserve everything across app uninstall/reinstall.
  Future<String> exportProgressBackupJson() async {
    final s = await getSettings();
    final balance = await getBreakPassBalance();
    final apps = await select(restrictedApps).get();
    final payload = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'rewards': {
        'streakDays': s.streakDays,
        'bestStreakDays': s.bestStreakDays,
        'bonusFocusMinutes': s.bonusFocusMinutes,
        'urgesResistedTotal': s.urgesResistedTotal,
        'pomodoroSessionsCompleted': s.pomodoroSessionsCompleted,
        'weeklyQuestWeekKey': s.weeklyQuestWeekKey,
        'weeklyUrgesResisted': s.weeklyUrgesResisted,
        'weeklyCleanDays': s.weeklyCleanDays,
        'weeklySleepNights': s.weeklySleepNights,
        'weeklyClaimedMask': s.weeklyClaimedMask,
        'lastCelebratedLifeStage': s.lastCelebratedLifeStage,
        'familyLost': s.familyLost,
        'breakPassBalance': balance,
      },
      'settings': {
        'sleepStartHour': s.sleepStartHour,
        'sleepStartMinute': s.sleepStartMinute,
        'sleepEndHour': s.sleepEndHour,
        'sleepEndMinute': s.sleepEndMinute,
        'notificationGraceEnabled': s.notificationGraceEnabled,
        'soundEffectsEnabled': s.soundEffectsEnabled,
        'pomodoroSoundscape': s.pomodoroSoundscape,
        'pomodoroDurationMinutes': s.pomodoroDurationMinutes,
        'selectedBiomeIndex': s.selectedBiomeIndex,
        'themeModeIndex': s.themeModeIndex,
        'breakPassDurationMinutes': s.breakPassDurationMinutes,
      },
      'restrictedApps': [
        for (final app in apps)
          {
            'packageName': app.packageName,
            'appName': app.appName,
            'dailyLimitMinutes': app.dailyLimitMinutes,
            'isEnabled': app.isEnabled,
          },
      ],
    };
    return jsonEncode(payload);
  }

  /// Restores rewards, streaks, Pookie world progress, and settings from a
  /// previously exported JSON backup. Returns true if valid and restored.
  Future<bool> importProgressBackupJson(String rawJson) async {
    try {
      final decoded = jsonDecode(rawJson.trim());
      if (decoded is! Map<String, dynamic>) return false;
      if (decoded['version'] != 1) return false;
      final rewards = decoded['rewards'];
      final settingsMap = decoded['settings'];
      if (rewards is! Map<String, dynamic> ||
          settingsMap is! Map<String, dynamic>) {
        return false;
      }

      await transaction(() async {
        await updateSettings(
          AppSettingsCompanion(
            streakDays: Value((rewards['streakDays'] as num?)?.toInt() ?? 0),
            bestStreakDays:
                Value((rewards['bestStreakDays'] as num?)?.toInt() ?? 0),
            bonusFocusMinutes:
                Value((rewards['bonusFocusMinutes'] as num?)?.toInt() ?? 0),
            urgesResistedTotal:
                Value((rewards['urgesResistedTotal'] as num?)?.toInt() ?? 0),
            pomodoroSessionsCompleted: Value(
              (rewards['pomodoroSessionsCompleted'] as num?)?.toInt() ?? 0,
            ),
            weeklyQuestWeekKey:
                Value(rewards['weeklyQuestWeekKey'] as String?),
            weeklyUrgesResisted:
                Value((rewards['weeklyUrgesResisted'] as num?)?.toInt() ?? 0),
            weeklyCleanDays:
                Value((rewards['weeklyCleanDays'] as num?)?.toInt() ?? 0),
            weeklySleepNights:
                Value((rewards['weeklySleepNights'] as num?)?.toInt() ?? 0),
            weeklyClaimedMask:
                Value((rewards['weeklyClaimedMask'] as num?)?.toInt() ?? 0),
            lastCelebratedLifeStage: Value(
              (rewards['lastCelebratedLifeStage'] as num?)?.toInt() ?? 0,
            ),
            familyLost: Value(rewards['familyLost'] as bool? ?? false),
            sleepStartHour:
                Value((settingsMap['sleepStartHour'] as num?)?.toInt() ?? 23),
            sleepStartMinute:
                Value((settingsMap['sleepStartMinute'] as num?)?.toInt() ?? 0),
            sleepEndHour:
                Value((settingsMap['sleepEndHour'] as num?)?.toInt() ?? 7),
            sleepEndMinute:
                Value((settingsMap['sleepEndMinute'] as num?)?.toInt() ?? 0),
            notificationGraceEnabled: Value(
              settingsMap['notificationGraceEnabled'] as bool? ?? true,
            ),
            soundEffectsEnabled:
                Value(settingsMap['soundEffectsEnabled'] as bool? ?? true),
            pomodoroSoundscape: Value(
              settingsMap['pomodoroSoundscape'] as String? ?? 'rain',
            ),
            pomodoroDurationMinutes: Value(
              (settingsMap['pomodoroDurationMinutes'] as num?)?.toInt() ?? 25,
            ),
            selectedBiomeIndex:
                Value((settingsMap['selectedBiomeIndex'] as num?)?.toInt() ?? -1),
            themeModeIndex:
                Value((settingsMap['themeModeIndex'] as num?)?.toInt() ?? 0),
            breakPassDurationMinutes: Value(
              (settingsMap['breakPassDurationMinutes'] as num?)?.toInt() ?? 15,
            ),
          ),
        );

        final targetBalance =
            (rewards['breakPassBalance'] as num?)?.toInt() ?? 0;
        final currentBalance = await getBreakPassBalance();
        final delta = targetBalance - currentBalance;
        if (delta != 0) {
          await into(breakPassLedger).insert(
            BreakPassLedgerCompanion(
              delta: Value(delta),
              reason: const Value('backup_restore'),
            ),
          );
        }

        final apps = decoded['restrictedApps'];
        if (apps is List) {
          for (final item in apps) {
            if (item is! Map<String, dynamic>) continue;
            final pkg = item['packageName'] as String?;
            final name = item['appName'] as String?;
            if (pkg == null || pkg.isEmpty || name == null) continue;
            await into(restrictedApps).insertOnConflictUpdate(
              RestrictedAppsCompanion(
                packageName: Value(pkg),
                appName: Value(name),
                dailyLimitMinutes:
                    Value((item['dailyLimitMinutes'] as num?)?.toInt() ?? 45),
                isEnabled: Value(item['isEnabled'] as bool? ?? true),
              ),
            );
          }
        }
      });

      return true;
    } catch (_) {
      return false;
    }
  }
}
