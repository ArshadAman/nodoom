import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:no_doom/core/database/app_database.dart';

void main() {
  test('Export and import backup JSON preserves all rewards and settings',
      () async {
    final sourceDb = AppDatabase(NativeDatabase.memory());
    await sourceDb.getSettings();
    await sourceDb.updateSettings(
      const AppSettingsCompanion(
        streakDays: Value(42),
        bestStreakDays: Value(60),
        bonusFocusMinutes: Value(150),
        urgesResistedTotal: Value(88),
        pomodoroSessionsCompleted: Value(12),
        weeklyClaimedMask: Value(5),
        lastCelebratedLifeStage: Value(3),
        sleepStartHour: Value(22),
        sleepStartMinute: Value(30),
      ),
    );
    await sourceDb.into(sourceDb.breakPassLedger).insert(
          const BreakPassLedgerCompanion(
            delta: Value(4),
            reason: Value('test_reward'),
          ),
        );
    await sourceDb.upsertRestrictedApp(
      const RestrictedAppsCompanion(
        packageName: Value('com.instagram.android'),
        appName: Value('Instagram'),
        dailyLimitMinutes: Value(30),
      ),
    );

    final backupJson = await sourceDb.exportProgressBackupJson();
    await sourceDb.close();

    // Fresh DB simulates uninstall + reinstall
    final restoredDb = AppDatabase(NativeDatabase.memory());
    await restoredDb.getSettings();
    final ok = await restoredDb.importProgressBackupJson(backupJson);
    expect(ok, isTrue);

    final settings = await restoredDb.getSettings();
    expect(settings.streakDays, 42);
    expect(settings.bestStreakDays, 60);
    expect(settings.bonusFocusMinutes, 150);
    expect(settings.urgesResistedTotal, 88);
    expect(settings.pomodoroSessionsCompleted, 12);
    expect(settings.weeklyClaimedMask, 5);
    expect(settings.lastCelebratedLifeStage, 3);
    expect(settings.sleepStartHour, 22);
    expect(settings.sleepStartMinute, 30);

    final balance = await restoredDb.getBreakPassBalance();
    expect(balance, 4);

    final apps = await restoredDb.watchRestrictedApps().first;
    expect(apps.length, 1);
    expect(apps.first.packageName, 'com.instagram.android');
    expect(apps.first.dailyLimitMinutes, 30);

    await restoredDb.close();
  });
}
