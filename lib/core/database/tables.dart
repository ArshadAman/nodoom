import 'package:drift/drift.dart';

class RestrictedApps extends Table {
  TextColumn get packageName => text()();
  TextColumn get appName => text()();
  BlobColumn get iconBytes => blob().nullable()();
  IntColumn get dailyLimitMinutes => integer().withDefault(const Constant(45))();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {packageName};
}

class DailyUsageRecords extends Table {
  TextColumn get dateKey => text()();
  TextColumn get packageName => text()();
  IntColumn get usedMinutes => integer().withDefault(const Constant(0))();
  IntColumn get limitMinutes => integer().withDefault(const Constant(45))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {dateKey, packageName};
}

class BreakPassUnlocks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get packageName => text()();
  DateTimeColumn get unlockedAt => dateTime()();
  DateTimeColumn get expiresAt => dateTime()();
  IntColumn get durationMinutes => integer()();
  IntColumn get pricePaise => integer().withDefault(const Constant(0))();
}

class BreakPassLedger extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get delta => integer()();
  TextColumn get reason => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class AppSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();
  IntColumn get breakPassDurationMinutes =>
      integer().withDefault(const Constant(15))();
  BoolColumn get focusLockPaused =>
      boolean().withDefault(const Constant(false))();
  IntColumn get themeModeIndex =>
      integer().withDefault(const Constant(0))(); // 0=system, 1=light, 2=dark
  BoolColumn get simUsageAccessGranted =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get simAccessibilityGranted =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get notificationsEnabled =>
      boolean().withDefault(const Constant(true))();
  IntColumn get eveningRecapHour =>
      integer().withDefault(const Constant(20))();
  IntColumn get eveningRecapMinute =>
      integer().withDefault(const Constant(30))();
  BoolColumn get statusBarPetEnabled =>
      boolean().withDefault(const Constant(true))();
  TextColumn get lastCuredDateKey => text().nullable()();
  IntColumn get curedAtMinutes =>
      integer().withDefault(const Constant(0))();
  IntColumn get sleepStartHour => integer().withDefault(const Constant(23))();
  IntColumn get sleepStartMinute => integer().withDefault(const Constant(0))();
  IntColumn get sleepEndHour => integer().withDefault(const Constant(7))();
  IntColumn get sleepEndMinute => integer().withDefault(const Constant(0))();
  IntColumn get lateNightPenaltyMinutes =>
      integer().withDefault(const Constant(0))();
  TextColumn get lateNightDateKey => text().nullable()();
  BoolColumn get simLateNight =>
      boolean().withDefault(const Constant(false))();
  IntColumn get pausedUntilEpochMs =>
      integer().withDefault(const Constant(0))();
  TextColumn get lastPauseDateKey => text().nullable()();
  IntColumn get streakDays => integer().withDefault(const Constant(0))();
  TextColumn get lastRewardedDateKey => text().nullable()();
  IntColumn get bonusFocusMinutes => integer().withDefault(const Constant(0))();
  IntColumn get diedAtEpochMs => integer().withDefault(const Constant(0))();
  BoolColumn get familyLost => boolean().withDefault(const Constant(false))();
  TextColumn get enforcementOffsetsJson =>
      text().withDefault(const Constant('{}'))();
  TextColumn get enforcementOffsetsDateKey => text().nullable()();
  BoolColumn get notificationGraceEnabled =>
      boolean().withDefault(const Constant(true))();
  IntColumn get urgesResistedTotal => integer().withDefault(const Constant(0))();
  IntColumn get urgesResistedToday => integer().withDefault(const Constant(0))();
  TextColumn get urgesResistedDateKey => text().nullable()();
  TextColumn get weeklyQuestWeekKey => text().nullable()();
  IntColumn get weeklyUrgesResisted => integer().withDefault(const Constant(0))();
  IntColumn get weeklyCleanDays => integer().withDefault(const Constant(0))();
  IntColumn get weeklySleepNights => integer().withDefault(const Constant(0))();
  IntColumn get weeklyClaimedMask => integer().withDefault(const Constant(0))();
  IntColumn get lastCelebratedLifeStage => integer().withDefault(const Constant(0))();
  IntColumn get bestStreakDays => integer().withDefault(const Constant(0))();
  IntColumn get selectedBiomeIndex => integer().withDefault(const Constant(-1))();
  IntColumn get pomodoroEndsAtEpochMs => integer().withDefault(const Constant(0))();
  IntColumn get pomodoroDurationMinutes => integer().withDefault(const Constant(25))();
  IntColumn get pomodoroSessionsCompleted => integer().withDefault(const Constant(0))();
  BoolColumn get soundEffectsEnabled => boolean().withDefault(const Constant(true))();
  TextColumn get pomodoroSoundscape => text().withDefault(const Constant('rain'))();
  IntColumn get pomodoroBreakEndsAtEpochMs =>
      integer().withDefault(const Constant(0))();
  IntColumn get urgePointsProgress => integer().withDefault(const Constant(0))();
  IntColumn get lastUrgeRecordedAtEpochMs =>
      integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
