import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../platform/focus_platform_gateway.dart';
import '../utils/date_utils.dart';

/// Ephemeral in-memory preview toggle for Sim Late Night (never persisted to DB).
final simLateNightPreviewNotifier = ValueNotifier<bool>(false);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final focusGatewayProvider = Provider<FocusPlatformGateway>((ref) {
  return AndroidFocusGateway();
});

final installedAppsProvider = FutureProvider<List<InstalledAppInfo>>((ref) async {
  final gateway = ref.watch(focusGatewayProvider);
  return gateway.getInstalledLaunchableApps();
});

final settingsStreamProvider = StreamProvider<AppSetting>((ref) async* {
  final db = ref.watch(appDatabaseProvider);
  await db.ensureInitialized();
  yield* db.watchSettings();
});

final restrictedAppsStreamProvider =
    StreamProvider<List<RestrictedApp>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.watchRestrictedApps();
});

final todayDateKeyProvider = Provider<String>((ref) {
  return FocusDateUtils.toDateKey(DateTime.now());
});

final todayUsageStreamProvider =
    StreamProvider<List<DailyUsageRecord>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final dateKey = ref.watch(todayDateKeyProvider);
  return db.watchUsageForDate(dateKey);
});

final breakPassBalanceStreamProvider = StreamProvider<int>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.watchBreakPassBalance();
});

final activeUnlocksStreamProvider =
    StreamProvider<List<BreakPassUnlock>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.watchAllUnlocks();
});
