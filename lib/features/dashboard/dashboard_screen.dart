import 'package:material_ui/material_ui.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' show Value;
import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/motion_tokens.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/insight_engine.dart';
import '../../core/utils/pet_health.dart';
import '../../core/utils/sleep_schedule.dart';
import '../../shared/widgets/app_icon_avatar.dart';
import '../../shared/widgets/backup_restore_dialog.dart';
import '../../shared/widgets/double_bezel_card.dart';
import '../../shared/widgets/no_doom_wordmark.dart';
import '../../shared/widgets/pip_mascot.dart';
import '../../shared/widgets/pookie_world.dart';
import '../../shared/widgets/progress_ring.dart';
import '../../shared/widgets/tactile_button.dart';
import '../gamification/quests_life_sheet.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  PipMood? _reactionMood;
  Timer? _reactionTimer;
  Timer? _idleMoodTimer;
  Timer? _nativeSyncTimer;
  int _idleStep = 0;

  bool _requestedNotifOnMount = false;
  bool _nativePermissionsMissing = false;
  bool _demoSimEnabled = false;
  final Map<String, int> _simAddedMinutesByPkg = {};
  Timer? _previewTimer;
  int _previewSecondsLeft = 0;
  PookieLifeStage? _previewLifeStage;
  PetStage? _previewHealthStage;
  int? _previewVillageTier;
  int? _previewLegacyTier;
  PookieBiome? _previewBiome;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _idleMoodTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted) {
        setState(() => _idleStep = (_idleStep + 1) % 5);
      }
    });
    _nativeSyncTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _syncNativeState();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!_requestedNotifOnMount && mounted) {
        _requestedNotifOnMount = true;
        await ref.read(focusGatewayProvider).requestNotificationPermission();
        await _syncNativeState();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncNativeState();
    }
  }

  Future<void> _syncNativeState() async {
    if (!mounted) return;
    final gateway = ref.read(focusGatewayProvider);
    final db = ref.read(appDatabaseProvider);
    final dateKey = ref.read(todayDateKeyProvider);

    final usageOk = await gateway.hasUsageAccess();
    final accOk = await gateway.isAccessibilityEnabled();
    final apps = await db.getRestrictedApps();
    var settings = await db.getSettings();

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (settings.focusLockPaused &&
        settings.pausedUntilEpochMs > 0 &&
        nowMs >= settings.pausedUntilEpochMs) {
      await db.resumeFocusLock();
      settings = await db.getSettings();
    }

    final effectivePaused = settings.focusLockPaused &&
        (settings.pausedUntilEpochMs <= 0 || nowMs < settings.pausedUntilEpochMs);

    final limits = {for (final a in apps) a.packageName: a.dailyLimitMinutes};
    final names = {for (final a in apps) a.packageName: a.appName};
    final offsets = db.parseEnforcementOffsets(settings, dateKey);

    final preRecords = await db.getUsageForDateRange([dateKey]);
    final preUsed = preRecords.fold<int>(0, (s, r) => s + r.usedMinutes);
    final prePenalty = settings.lateNightDateKey == dateKey
        ? settings.lateNightPenaltyMinutes
        : 0;
    final preCured = settings.lastCuredDateKey == dateKey;
    final preCuredAt = preCured ? settings.curedAtMinutes : 0;
    final preStage = PetHealthCalculator.computeStage(
      preUsed + prePenalty,
      curedToday: preCured,
      curedAtMinutes: preCuredAt,
    );

    await gateway.syncFocusRules(
      limits: limits,
      names: names,
      paused: effectivePaused,
      pausedUntilMs: effectivePaused ? settings.pausedUntilEpochMs : 0,
      offsets: offsets,
      offsetsDateKey: dateKey,
      notificationGraceEnabled: settings.notificationGraceEnabled,
      isPipDead: preStage == PetStage.dead,
      pomodoroEndsAtMs: settings.pomodoroEndsAtEpochMs,
      pomodoroBreakEndsAtMs: settings.pomodoroBreakEndsAtEpochMs,
    );

    await db.checkAndApplyFamilyLossIfExpired(DateTime.now());
    await db.evaluateDailyStreakRewardIfNeeded(now: DateTime.now());

    // Trigger one-time Life Milestone Celebration if streak unlocked a new chapter
    final latestSettings = await db.getSettings();
    final currentChapter =
        PetHealthCalculator.lifeStageForStreak(latestSettings.streakDays);
    if (currentChapter.index > latestSettings.lastCelebratedLifeStage &&
        mounted) {
      await db.updateSettings(
        AppSettingsCompanion(
          lastCelebratedLifeStage: Value(currentChapter.index),
        ),
      );
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PipMascot(
                    mood: PipMood.cheering,
                    size: 88,
                    interactive: false,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'New Chapter Unlocked!',
                    style: Theme.of(ctx).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    PetHealthCalculator.lifeStageLabel(currentChapter),
                    style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                          color: ctx.colors.primary,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Celebrate'),
                ),
              ],
            ),
          );
        });
      }
    }

    if (usageOk && accOk && apps.isNotEmpty && !effectivePaused) {
      final running = await gateway.isMonitoringRunning();
      if (!running) {
        await gateway.startFocusMonitoring();
      }
    }

    if (usageOk && apps.isNotEmpty) {
      final existingRecords = await db.getUsageForDateRange([dateKey]);
      final existingMap = {
        for (final r in existingRecords) r.packageName: r.usedMinutes,
      };
      for (final app in apps) {
        final nativeMins = await gateway.getTodayUsage(app.packageName);
        final prev = existingMap[app.packageName] ?? 0;
        if (nativeMins > prev) {
          await db.addUsageMinutes(
            dateKey: dateKey,
            packageName: app.packageName,
            deltaMinutes: nativeMins - prev,
            limitMinutes: app.dailyLimitMinutes,
          );
        }
      }
    }

    final updatedRecords = await db.getUsageForDateRange([dateKey]);
    final totalUsedToday =
        updatedRecords.fold<int>(0, (s, r) => s + r.usedMinutes);
    final penaltyToday = settings.lateNightDateKey == dateKey
        ? settings.lateNightPenaltyMinutes
        : 0;
    final curedToday = settings.lastCuredDateKey == dateKey;
    final curedAt = curedToday ? settings.curedAtMinutes : 0;
    final liveStage = PetHealthCalculator.computeStage(
      totalUsedToday + penaltyToday,
      curedToday: curedToday,
      curedAtMinutes: curedAt,
    );
    if (liveStage == PetStage.dead) {
      await db.markPipDiedIfNeeded(DateTime.now());
    }

    if (mounted) {
      setState(() => _nativePermissionsMissing = !usageOk || !accOk);
    }
  }

  void _triggerReaction(PipMood mood) {
    _reactionTimer?.cancel();
    setState(() => _reactionMood = mood);
    _reactionTimer = Timer(const Duration(milliseconds: 3500), () {
      if (mounted) setState(() => _reactionMood = null);
    });
  }

  void _startPreviewSandbox() {
    _previewTimer?.cancel();
    setState(() => _previewSecondsLeft = 25);
    _previewTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_previewSecondsLeft <= 1) {
        _clearAllPreviews();
      } else {
        setState(() => _previewSecondsLeft -= 1);
      }
    });
  }

  bool get _isInPreviewSandbox =>
      _previewSecondsLeft > 0 ||
      _demoSimEnabled ||
      _simAddedMinutesByPkg.isNotEmpty ||
      simLateNightPreviewNotifier.value ||
      _previewLifeStage != null ||
      _previewHealthStage != null ||
      _previewVillageTier != null ||
      _previewLegacyTier != null ||
      _previewBiome != null;

  void _clearAllPreviews() {
    _previewTimer?.cancel();
    _previewTimer = null;
    simLateNightPreviewNotifier.value = false;
    if (!mounted) return;
    setState(() {
      _previewSecondsLeft = 0;
      _demoSimEnabled = false;
      _simAddedMinutesByPkg.clear();
      _previewLifeStage = null;
      _previewHealthStage = null;
      _previewVillageTier = null;
      _previewLegacyTier = null;
      _previewBiome = null;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _reactionTimer?.cancel();
    _idleMoodTimer?.cancel();
    _nativeSyncTimer?.cancel();
    _previewTimer?.cancel();
    simLateNightPreviewNotifier.value = false;
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final db = ref.read(appDatabaseProvider);
    final dateKey = ref.watch(todayDateKeyProvider);

    final settingsAsync = ref.watch(settingsStreamProvider);
    final appsAsync = ref.watch(restrictedAppsStreamProvider);
    final usageAsync = ref.watch(todayUsageStreamProvider);
    final unlocksAsync = ref.watch(activeUnlocksStreamProvider);

    final settings = settingsAsync.value;
    final apps = appsAsync.value ?? const <RestrictedApp>[];
    final usageList = usageAsync.value ?? const <DailyUsageRecord>[];
    final unlocks = unlocksAsync.value ?? const <BreakPassUnlock>[];

    final usageMap = {
      for (final u in usageList)
        u.packageName: u.usedMinutes + (_simAddedMinutesByPkg[u.packageName] ?? 0),
    };
    for (final entry in _simAddedMinutesByPkg.entries) {
      usageMap.putIfAbsent(entry.key, () => entry.value);
    }
    final now = DateTime.now();
    final activeUnlockMap = <String, BreakPassUnlock>{};
    for (final unlock in unlocks) {
      if (unlock.expiresAt.isAfter(now)) {
        final prev = activeUnlockMap[unlock.packageName];
        if (prev == null || unlock.expiresAt.isAfter(prev.expiresAt)) {
          activeUnlockMap[unlock.packageName] = unlock;
        }
      }
    }

    final totalLimit = apps.fold<int>(0, (s, a) => s + a.dailyLimitMinutes);
    final totalUsed =
        apps.fold<int>(0, (s, a) => s + (usageMap[a.packageName] ?? 0));
    final minutesSaved = (totalLimit - totalUsed).clamp(0, 1440);
    final focusScore = InsightEngine.computeFocusScore(
      totalLimitMinutes: totalLimit,
      totalUsedMinutes: totalUsed,
      restrictedAppCount: apps.length,
    );

    final permissionsMissing = _nativePermissionsMissing;
    final rawPaused = settings?.focusLockPaused ?? false;
    final pausedUntilMs = settings?.pausedUntilEpochMs ?? 0;
    final nowMs = now.millisecondsSinceEpoch;
    final isPaused = rawPaused && (pausedUntilMs <= 0 || nowMs < pausedUntilMs);
    final pauseUsedToday = settings?.lastPauseDateKey == dateKey;

    final startOfToday = FocusDateUtils.startOfLocalDay(now);
    final todayUnlocks =
        unlocks.where((u) => !u.unlockedAt.isBefore(startOfToday)).toList();
    final todaySpendPaise = todayUnlocks.fold<int>(
      0,
      (sum, u) => sum + (u.pricePaise > 0 ? u.pricePaise : 0),
    );
    final todaySpendInr = (todaySpendPaise / 100).round();

    final isSleepTime = simLateNightPreviewNotifier.value ||
        SleepScheduleUtils.isWithinTimeWindow(
          now,
          startHour: settings?.sleepStartHour ?? 23,
          startMinute: settings?.sleepStartMinute ?? 0,
          endHour: settings?.sleepEndHour ?? 7,
          endMinute: settings?.sleepEndMinute ?? 0,
        );
    final penaltyToday = settings?.lateNightDateKey == dateKey
        ? (settings?.lateNightPenaltyMinutes ?? 0)
        : 0;
    final healthUsedMinutes = totalUsed + penaltyToday;

    final curedToday = settings?.lastCuredDateKey == dateKey;
    final curedAtMinutes = curedToday ? (settings?.curedAtMinutes ?? 0) : 0;
    final livePetStage = PetHealthCalculator.computeStage(
      healthUsedMinutes,
      curedToday: curedToday,
      curedAtMinutes: curedAtMinutes,
    );
    final petStage = _previewHealthStage ?? livePetStage;
    final petAge = _previewHealthStage == PetStage.dead
        ? PetAge.dead
        : (_previewHealthStage == PetStage.wilting ||
                _previewHealthStage == PetStage.dying)
            ? PetAge.adult
            : PetHealthCalculator.computeAge(
                healthUsedMinutes,
                curedToday: curedToday,
                curedAtMinutes: curedAtMinutes,
              );
    final streakDays = settings?.streakDays ?? 0;
    final bonusMinutes = settings?.bonusFocusMinutes ?? 0;
    final familyLost = settings?.familyLost ?? false;
    final lifeStage =
        _previewLifeStage ?? PetHealthCalculator.lifeStageForStreak(streakDays);
    final villageTier =
        _previewVillageTier ?? PetHealthCalculator.villageTierForStreak(streakDays);
    final legacyTier =
        _previewLegacyTier ?? PetHealthCalculator.legacyTierForStreak(streakDays);
    final savedBiomeIdx = settings?.selectedBiomeIndex ?? -1;
    final biome = _previewBiome ??
        (savedBiomeIdx >= 0 && savedBiomeIdx < PookieBiome.values.length
            ? PookieBiome.values[savedBiomeIdx]
            : PetHealthCalculator.biomeForStreak(streakDays));
    final diedAtMs = settings?.diedAtEpochMs ?? 0;
    final reviveRemainingMs = diedAtMs > 0
        ? (diedAtMs +
                PetHealthCalculator.reviveWindow.inMilliseconds -
                nowMs)
            .clamp(0, PetHealthCalculator.reviveWindow.inMilliseconds)
        : 0;
    final liveVitality = PetHealthCalculator.computeVitalityPercent(
      healthUsedMinutes,
      curedToday: curedToday,
      curedAtMinutes: curedAtMinutes,
    );
    final vitality = switch (_previewHealthStage) {
      PetStage.wilting => 35,
      PetStage.dying => 15,
      PetStage.dead => 0,
      _ => liveVitality,
    };

    // Automatic mood & emotional dialogue based on Pet Health stage
    final List<PipMood> idlePool;
    final List<String> speechPool;
    if (petStage == PetStage.dead) {
      idlePool = const [PipMood.dead];
      speechPool = const [
        '...I couldn’t hold on anymore. Wait for midnight or revive me.',
      ];
    } else if (isPaused) {
      idlePool = const [PipMood.resting];
      speechPool = const ['Taking a quiet nap while Focus Lock is paused.'];
    } else {
      switch (petStage) {
        case PetStage.dying:
          idlePool = const [PipMood.dying, PipMood.crying];
          speechPool = const [
            'Please... don’t hurt me anymore. I’m fading fast.',
            'My chest feels so heavy... just close the feed, please.',
            'I’m begging you, put the phone down before I faint.',
          ];
        case PetStage.wilting:
          idlePool = const [PipMood.crying, PipMood.wilted];
          speechPool = const [
            'My leaves are starting to ache... please stop scrolling.',
            'Every extra minute hurts a little more...',
            'I’m trying to stay strong for you. Take a break?',
          ];
        case PetStage.cured:
        case PetStage.healthy:
          idlePool = const [
            PipMood.excited,
            PipMood.dancing,
            PipMood.laughing,
            PipMood.cheering,
            PipMood.winking,
          ];
          speechPool = [
            Theme.of(context).brightness == Brightness.dark
                ? 'Chasing that glowing firefly! Wait for me!'
                : 'Chasing that dragonfly! Wait for me!',
            'Ringa ringa roses~ Spin with me!',
            'Wheee—oops! Haha, I tumbled!',
            'Boing! Boing! Meadow hops!',
            'Hey friend! You’re doing awesome today!',
          ];
        case PetStage.dead:
          idlePool = const [PipMood.dead];
          speechPool = const [
            '...I couldn’t hold on anymore. Wait for midnight or revive me.',
          ];
      }
    }
    final autoMood = idlePool[_idleStep % idlePool.length];
    final speechText = speechPool[_idleStep % speechPool.length];
    final playAction =
        PookiePlayAction.values[_idleStep % PookiePlayAction.values.length];
    final pipMood =
        petStage == PetStage.dead ? PipMood.dead : (_reactionMood ?? autoMood);

    // Sync Android Home Screen Widget & Status Bar Companion cleanly after build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final gateway = ref.read(focusGatewayProvider);
      final stageLabel = PetHealthCalculator.stageLabel(petStage);
      final usedLabel = FocusDateUtils.formatMinutes(totalUsed);
      final savedLabel = FocusDateUtils.formatMinutes(minutesSaved);
      final spendLabel =
          '${todayUnlocks.length} Break ${todayUnlocks.length == 1 ? 'Pass' : 'Passes'} · ₹$todaySpendInr';

      gateway.updateHomeWidget(
        focusScore: focusScore,
        vitality: vitality,
        savedLine: petStage == PetStage.dead
            ? 'Pookie fainted (8h+) · Tap to revive'
            : 'Pookie $vitality% HP ($stageLabel) · $savedLabel saved',
        spendLine: '$spendLabel today',
      );

      if (settings?.statusBarPetEnabled ?? true) {
        final statusTitle = petStage == PetStage.dead
            ? 'Pookie fainted · 0% HP'
            : 'Pookie · $vitality% HP ($stageLabel)';
        gateway.updateStatusBarPet(
          title: statusTitle,
          body: '$usedLabel used · ₹$todaySpendInr spent',
          vitality: vitality,
          stage: petStage.name,
        );
      } else {
        gateway.hideStatusBarPet();
      }
    });

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            pinned: true,
            stretch: true,
            expandedHeight: 332,
            backgroundColor: c.background,
            surfaceTintColor: Colors.transparent,
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness:
                  isDark ? Brightness.light : Brightness.dark,
            ),
            title: NoDoomWordmark(
              mood: pipMood,
              fontSize: 20,
              isActive: !isPaused,
            ),
            actions: [
              IconButton(
                tooltip: 'Tutorial',
                icon: const Icon(Icons.help_outline_rounded),
                onPressed: () => context.push('/tutorial?fromDashboard=true'),
              ),
              IconButton(
                tooltip: 'Weekly report',
                icon: const Icon(Icons.bar_chart_rounded),
                onPressed: () => context.push('/weekly-report'),
              ),
              IconButton(
                tooltip: 'Privacy & controls',
                icon: const Icon(Icons.shield_outlined),
                onPressed: () => context.push('/privacy'),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              stretchModes: const [StretchMode.zoomBackground],
              background: PookieWorld(
                scrollController: _scrollController,
                mood: pipMood,
                age: petAge,
                stage: petStage,
                playAction: playAction,
                isActive: !isPaused,
                vitality: vitality,
                lifeStage: lifeStage,
                familyLost: familyLost,
                villageTier: villageTier,
                legacyTier: legacyTier,
                biome: biome,
                speechBubble: speechText,
                statusLabel: petStage == PetStage.dead
                    ? (reviveRemainingMs > 0
                        ? 'Fainted · ${(reviveRemainingMs / 60000).ceil()}m left to save family'
                        : 'Pookie fainted · Tap to Revive')
                    : '${PetHealthCalculator.lifeStageLabel(lifeStage)} · $streakDays🔥 · ${bonusMinutes}m bonus',
                onTap: () {
                  if (petStage == PetStage.dead) {
                    _showRevivePipSheet(
                      context,
                      ref,
                      dateKey: dateKey,
                      totalUsedMinutes: healthUsedMinutes,
                    );
                    return;
                  }
                  _triggerReaction(PipMood.cheering);
                  if (settings?.soundEffectsEnabled ?? true) {
                    ref.read(focusGatewayProvider).playCalmSound('pookie_chirp');
                  }
                  _showPipInsightsSheet(
                    context,
                    ref,
                    apps: apps,
                    unlocks: unlocks,
                    focusScore: focusScore,
                    minutesSaved: minutesSaved,
                    todayUnlockCount: todayUnlocks.length,
                    todaySpendInr: todaySpendInr,
                    notificationsEnabled:
                        settings?.notificationsEnabled ?? true,
                    statusBarPetEnabled:
                        settings?.statusBarPetEnabled ?? true,
                  );
                },
              ),
            ),
          ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (_previewSecondsLeft > 0) ...[
                    DoubleBezelCard(
                      innerColor: c.primarySoft,
                      onTap: _clearAllPreviews,
                      child: Row(
                        children: [
                          Icon(Icons.science_outlined,
                              size: 18, color: c.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Preview · ${_previewSecondsLeft}s left',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(color: c.primary),
                            ),
                          ),
                          Text(
                            'Tap to Exit',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(color: c.primary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (petStage == PetStage.wilting ||
                      petStage == PetStage.dying) ...[
                    DoubleBezelCard(
                      innerColor: c.terracottaSoft,
                      onTap: () async {
                        if (_isInPreviewSandbox) {
                          _clearAllPreviews();
                          _triggerReaction(PipMood.cheering);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Simulated cure applied — no real money charged.',
                              ),
                            ),
                          );
                          return;
                        }
                        await db.curePipWithDirectPack(
                          dateKey: dateKey,
                          currentTotalMinutes: healthUsedMinutes,
                          priceInr: 10,
                        );
                        if (mounted) {
                          setState(() {
                            _previewHealthStage = null;
                            _previewLifeStage = null;
                          });
                        }
                        await _syncNativeState();
                        _triggerReaction(PipMood.cheering);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Pookie cured · +60% time'),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          const PipMascot(
                            mood: PipMood.wilted,
                            size: 44,
                            interactive: false,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pookie needs care',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(color: c.terracotta),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _isInPreviewSandbox
                                      ? 'Preview mode · No money charged'
                                      : 'Family worried · +60% time',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: c.terracotta,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _isInPreviewSandbox
                                  ? 'Sim Cure · Free'
                                  : 'Cure ₹10',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (petStage == PetStage.dead) ...[
                    DoubleBezelCard(
                      innerColor: c.surfaceElevated,
                      onTap: () => _showRevivePipSheet(
                        context,
                        ref,
                        dateKey: dateKey,
                        totalUsedMinutes: healthUsedMinutes,
                      ),
                      child: Row(
                        children: [
                          const PipMascot(
                            mood: PipMood.dead,
                            size: 46,
                            interactive: false,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pookie fainted',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _isInPreviewSandbox
                                      ? 'Preview mode · No money charged'
                                      : (reviveRemainingMs > 0
                                          ? '${(reviveRemainingMs / 60000).ceil()}m left to save family'
                                          : 'Apps locked until revived'),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: c.terracotta,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _isInPreviewSandbox
                                  ? 'Sim Revive · Free'
                                  : 'Revive ₹29',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  if (permissionsMissing) ...[
                    DoubleBezelCard(
                      innerColor: c.terracottaSoft,
                      onTap: () =>
                          context.push('/permissions?fromDashboard=true'),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              color: c.terracotta, size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Focus Lock needs permission',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(color: c.terracotta),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Tap to restore Usage Access or Accessibility so limits stay active.',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded,
                              color: c.terracotta),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  // Clean Focus Score & Minutes Saved card below Pookie's World
                  AnimatedBuilder(
                    animation: _scrollController,
                    builder: (context, child) {
                      final offset = _scrollController.hasClients
                          ? _scrollController.offset.clamp(0.0, 140.0)
                          : 0.0;
                      final scale = 1.0 - (offset / 140.0) * 0.03;
                      final opacity = 1.0 - (offset / 140.0) * 0.12;
                      return Transform.scale(
                        scale: scale,
                        child: Opacity(opacity: opacity, child: child),
                      );
                    },
                    child: DoubleBezelCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              ProgressRing(
                                progress: focusScore / 100,
                                size: 78,
                                strokeWidth: 8,
                                activeColor:
                                    isPaused ? c.amber : c.primaryBright,
                                center: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '$focusScore',
                                      style: AppTypography.metric(
                                        context,
                                        size: 22,
                                      ),
                                    ),
                                    Text(
                                      'SCORE',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(fontSize: 9),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 18),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isPaused ? 'Paused' : 'Focus Score',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${FocusDateUtils.formatMinutes(minutesSaved)} saved · ${FocusDateUtils.formatMinutes(totalUsed)} used',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Divider(color: c.hairline, height: 1),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => context.push('/weekly-report'),
                                  child: Container(
                                    height: 40,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.primarySoft,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.bar_chart_rounded,
                                          size: 17,
                                          color: c.primary,
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            'Weekly Report',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge
                                                ?.copyWith(
                                                  color: c.primary,
                                                  fontSize: 13,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _PauseCountdownPill(
                                  isPaused: isPaused,
                                  pausedUntilMs: pausedUntilMs,
                                  pauseUsedToday: pauseUsedToday,
                                  onExpired: () async {
                                    await db.resumeFocusLock();
                                    await _syncNativeState();
                                  },
                                  onTap: () async {
                                    HapticFeedback.lightImpact();
                                    if (isPaused) {
                                      await db.resumeFocusLock();
                                      await _syncNativeState();
                                      _triggerReaction(PipMood.dancing);
                                      return;
                                    }
                                    if (pauseUsedToday) {
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Daily 15-min Pause already used today. Resets at midnight.',
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                    _triggerReaction(PipMood.crying);
                                    await _showPausePleadingSheet(
                                      context,
                                      db: db,
                                      dateKey: dateKey,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if ((settings?.pomodoroEndsAtEpochMs ?? 0) > nowMs)
                            InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => context.push('/pomodoro'),
                              child: Container(
                                height: 38,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: c.primarySoft,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.timer_rounded,
                                        size: 16, color: c.primary),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Focus Active · ${((settings!.pomodoroEndsAtEpochMs - nowMs) / 60000).ceil()}m left',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(
                                            fontSize: 13,
                                            color: c.primary,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: c.surfaceElevated,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.timer_outlined,
                                    size: 16,
                                    color: c.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Focus',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(color: c.textPrimary),
                                  ),
                                  const Spacer(),
                                  for (final mins in [15, 25, 50]) ...[
                                    InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () => context
                                          .push('/pomodoro?autostart=$mins'),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: c.primarySoft,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          '${mins}m',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(color: c.primary),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: () => context.push('/pomodoro'),
                                    child: Icon(
                                      Icons.open_in_new_rounded,
                                      size: 16,
                                      color: c.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 10),
                          _LifeMilestoneStrip(
                            streakDays: streakDays,
                            bonusMinutes: bonusMinutes,
                            lifeStage: lifeStage,
                            onTap: () => showQuestsLifeSheet(context, ref),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => context.push('/break-passes'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: c.surfaceElevated,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: c.hairline),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.confirmation_number_outlined,
                                    size: 16,
                                    color: c.terracotta,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Break Passes',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(color: c.textPrimary),
                                    ),
                                  ),
                                  Text(
                                    '${ref.watch(breakPassBalanceStreamProvider).value ?? 0} left · Get more ›',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: c.terracotta,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Restricted apps',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            context.push('/select-apps?editing=true'),
                        icon: const Icon(Icons.tune_rounded, size: 18),
                        label: const Text('Edit limits'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  if (apps.isEmpty)
                    DoubleBezelCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const PipMascot(mood: PipMood.calm, size: 84),
                          const SizedBox(height: 12),
                          Text(
                            'No apps restricted yet',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Pick the apps that pull you into endless scrolling. Messages and essential apps stay untouched.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          TactileButton(
                            label: 'Choose apps',
                            onPressed: () =>
                                context.push('/select-apps?editing=true'),
                          ),
                        ],
                      ),
                    )
                  else
                    ...apps.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final app = entry.value;
                      final used = usageMap[app.packageName] ?? 0;
                      final limit = app.dailyLimitMinutes;
                      final ratio = limit > 0 ? used / limit : 0.0;
                      final isOverLimit = used >= limit;
                      final activeUnlock = activeUnlockMap[app.packageName];
                      final unlockRemainingMin = activeUnlock == null
                          ? 0
                          : activeUnlock.expiresAt
                              .difference(now)
                              .inMinutes
                              .clamp(1, 60);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ScrollAwareCard(
                          controller: _scrollController,
                          index: idx,
                          child: DoubleBezelCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  AppIconAvatar(
                                    appName: app.appName,
                                    iconBytes: app.iconBytes,
                                    size: 46,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          app.appName,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        const SizedBox(height: 3),
                                        if (activeUnlock != null)
                                          Text(
                                            'Unlocked · ${unlockRemainingMin}m left',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: c.terracotta,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          )
                                        else
                                          Text(
                                            '${used}m / ${limit}m',
                                            style: AppTypography.metric(
                                              context,
                                              size: 13,
                                              color: c.textSecondary,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  ProgressRing(
                                    progress: ratio,
                                    size: 52,
                                    strokeWidth: 5.5,
                                    center: Text(
                                      '${(ratio * 100).round().clamp(0, 999)}%',
                                      style: AppTypography.metric(
                                        context,
                                        size: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  if (_demoSimEnabled) ...[
                                    Expanded(
                                      child: TactileButton(
                                        label: '+15m',
                                        size: TactileButtonSize.compact,
                                        variant: TactileButtonVariant.secondary,
                                        icon: Icons.add_rounded,
                                        onPressed: () {
                                          setState(() {
                                            _simAddedMinutesByPkg[app.packageName] =
                                                (_simAddedMinutesByPkg[app.packageName] ?? 0) +
                                                    15;
                                          });
                                          _startPreviewSandbox();
                                          _triggerReaction(PipMood.thinking);
                                        },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TactileButton(
                                      label: '+2h',
                                      size: TactileButtonSize.compact,
                                      variant: TactileButtonVariant.secondary,
                                      onPressed: () {
                                        final addedHealth = isSleepTime ? 240 : 120;
                                        setState(() {
                                          _simAddedMinutesByPkg[app.packageName] =
                                              (_simAddedMinutesByPkg[
                                                          app.packageName] ??
                                                      0) +
                                                  120;
                                        });
                                        _startPreviewSandbox();
                                        final effectiveNext =
                                            PetHealthCalculator.effectiveMinutes(
                                          healthUsedMinutes + addedHealth,
                                          curedToday: curedToday,
                                          curedAtMinutes: curedAtMinutes,
                                        );
                                        if (effectiveNext >=
                                            PetHealthCalculator
                                                .deathThresholdMinutes) {
                                          _triggerReaction(PipMood.dead);
                                        } else if (effectiveNext >=
                                            PetHealthCalculator
                                                .dyingThresholdMinutes) {
                                          _triggerReaction(PipMood.dying);
                                        } else if (effectiveNext >=
                                            PetHealthCalculator
                                                .wiltingThresholdMinutes) {
                                          _triggerReaction(PipMood.wilted);
                                        } else {
                                          _triggerReaction(PipMood.calm);
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ],
                                  Expanded(
                                    child: TactileButton(
                                      label: 'Lock',
                                      size: TactileButtonSize.compact,
                                      variant: isOverLimit
                                          ? TactileButtonVariant.terracotta
                                          : TactileButtonVariant.subtle,
                                      icon: isOverLimit
                                          ? Icons.lock_outline_rounded
                                          : Icons.preview_rounded,
                                      onPressed: () => context.push(
                                        '/lock/${Uri.encodeComponent(app.packageName)}',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  if (apps.isNotEmpty && _demoSimEnabled) ...[
                    const SizedBox(height: 4),
                    Center(
                      child: TextButton(
                        onPressed: () {
                          _triggerReaction(PipMood.dancing);
                          _clearAllPreviews();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Simulated preview cleared — back to real progress.',
                              ),
                            ),
                          );
                        },
                        child: Text(
                          'Exit simulated preview (Restore real progress)',
                          style: TextStyle(color: c.textMuted, fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        ),
      );
  }

  Future<void> _showPausePleadingSheet(
    BuildContext context, {
    required AppDatabase db,
    required String dateKey,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final sheetColors = ctx.colors;
        return Container(
          decoration: BoxDecoration(
            color: sheetColors.background,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PipMascot(
                    mood: PipMood.crying,
                    size: 96,
                    interactive: false,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: sheetColors.terracottaSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '"Wait! I want to play with you... don\'t pause me!"',
                      textAlign: TextAlign.center,
                      style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                            color: sheetColors.terracotta,
                          ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Use today\'s 15-min Pause?',
                    textAlign: TextAlign.center,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '1 free 15m pause/day · Pookie naps until resumed.',
                    textAlign: TextAlign.center,
                    style: Theme.of(ctx).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  TactileButton(
                    label: 'Keep Playing with Pookie',
                    variant: TactileButtonVariant.primary,
                    icon: Icons.favorite_rounded,
                    onPressed: () {
                      Navigator.pop(ctx);
                      _triggerReaction(PipMood.cheering);
                    },
                  ),
                  const SizedBox(height: 10),
                  TactileButton(
                    label: 'Pause for 15 min anyway',
                    variant: TactileButtonVariant.secondary,
                    icon: Icons.bedtime_rounded,
                    onPressed: () async {
                      final ok = await db.activateDailyPause(dateKey: dateKey);
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      if (ok) {
                        await _syncNativeState();
                        _triggerReaction(PipMood.resting);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showRevivePipSheet(
    BuildContext context,
    WidgetRef ref, {
    required String dateKey,
    required int totalUsedMinutes,
  }) {
    final c = context.colors;
    final db = ref.read(appDatabaseProvider);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final sheetColors = ctx.colors;
        return Container(
          decoration: BoxDecoration(
            color: sheetColors.background,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PipMascot(
                  mood: PipMood.dead,
                  size: 88,
                  interactive: false,
                ),
                const SizedBox(height: 12),
                Text(
                  _isInPreviewSandbox ? 'Simulate Revive' : 'Revive Pookie',
                  textAlign: TextAlign.center,
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  _isInPreviewSandbox
                      ? 'Preview mode · No real money will be charged'
                      : 'Save Pookie & family within 3h',
                  textAlign: TextAlign.center,
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    Chip(
                      avatar: Icon(Icons.refresh_rounded,
                          size: 16, color: sheetColors.primary),
                      label: const Text('Fresh limit today'),
                    ),
                    Chip(
                      avatar: Icon(Icons.bar_chart_rounded,
                          size: 16, color: sheetColors.textSecondary),
                      label: const Text('Reports unchanged'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                TactileButton(
                  label: _isInPreviewSandbox
                      ? 'Simulate Revive · Free'
                      : 'Revive · ₹29',
                  variant: TactileButtonVariant.terracotta,
                  icon: Icons.healing_rounded,
                  onPressed: () async {
                    if (_isInPreviewSandbox) {
                      _clearAllPreviews();
                      Navigator.pop(ctx);
                      _triggerReaction(PipMood.cheering);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Simulated revive applied — no real money charged.',
                          ),
                        ),
                      );
                      return;
                    }
                    await db.curePipWithDirectPack(
                      dateKey: dateKey,
                      currentTotalMinutes: totalUsedMinutes,
                      priceInr: 29,
                    );
                    if (mounted) {
                      setState(() {
                        _previewHealthStage = null;
                        _previewLifeStage = null;
                      });
                    }
                    await _syncNativeState();
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    _triggerReaction(PipMood.cheering);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Pookie is back & limits refreshed!'),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    'Wait until midnight (Free)',
                    style: TextStyle(color: c.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ),
        );
      },
    );
  }

  void _showPipInsightsSheet(
    BuildContext context,
    WidgetRef ref, {
    required List<RestrictedApp> apps,
    required List<BreakPassUnlock> unlocks,
    required int focusScore,
    required int minutesSaved,
    required int todayUnlockCount,
    required int todaySpendInr,
    required bool notificationsEnabled,
    required bool statusBarPetEnabled,
  }) {
    final db = ref.read(appDatabaseProvider);
    final gateway = ref.read(focusGatewayProvider);

    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    final weekUnlocks =
        unlocks.where((u) => !u.unlockedAt.isBefore(weekAgo)).toList();
    final weekSpendPaise = weekUnlocks.fold<int>(
      0,
      (sum, u) => sum + (u.pricePaise > 0 ? u.pricePaise : 0),
    );
    final weekSpendInr = (weekSpendPaise / 100).round();

    final countsByPkg = <String, int>{};
    final spendPaiseByPkg = <String, int>{};
    for (final u in weekUnlocks) {
      countsByPkg[u.packageName] = (countsByPkg[u.packageName] ?? 0) + 1;
      if (u.pricePaise > 0) {
        spendPaiseByPkg[u.packageName] =
            (spendPaiseByPkg[u.packageName] ?? 0) + u.pricePaise;
      }
    }

    String topPkg = '';
    int topCount = 0;
    countsByPkg.forEach((pkg, cnt) {
      if (cnt > topCount) {
        topCount = cnt;
        topPkg = pkg;
      }
    });
    final topAppName = apps
            .where((a) => a.packageName == topPkg)
            .firstOrNull
            ?.appName ??
        (topPkg.isEmpty ? 'restricted apps' : topPkg);

    bool? optStatusBar;
    bool? optRecap;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.78,
          minChildSize: 0.35,
          maxChildSize: 0.94,
          expand: false,
          builder: (ctx, scrollController) {
            return StatefulBuilder(
              builder: (ctx, setSheetState) {
                final sheetColors = ctx.colors;
                return Container(
                  decoration: BoxDecoration(
                    color: sheetColors.background,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: SafeArea(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: sheetColors.hairline,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        PipMascot(
                          mood: focusScore < 60
                              ? PipMood.wilted
                              : PipMood.cheering,
                          size: 56,
                          interactive: false,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Pookie’s Focus & Spend Check',
                                style: Theme.of(ctx).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Today: $todayUnlockCount ${todayUnlockCount == 1 ? 'unlock' : 'unlocks'} (₹$todaySpendInr) · ${FocusDateUtils.formatMinutes(minutesSaved)} saved',
                                style: Theme.of(ctx).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DoubleBezelCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Last 7 days Break Pass spend',
                            style: Theme.of(ctx).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            weekUnlocks.isEmpty
                                ? 'Zero Break Passes used this week — ₹0 spent on unlocks.'
                                : '${weekUnlocks.length} unlocks (₹$weekSpendInr spent), most often on $topAppName ($topCount×).',
                            style: Theme.of(ctx).textTheme.bodyMedium,
                          ),
                          if (countsByPkg.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            ...countsByPkg.entries.take(3).map((e) {
                              final name = apps
                                      .where((a) => a.packageName == e.key)
                                      .firstOrNull
                                      ?.appName ??
                                  e.key;
                              final appSpendInr =
                                  ((spendPaiseByPkg[e.key] ?? 0) / 100).round();
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(name,
                                        style:
                                            Theme.of(ctx).textTheme.bodyMedium),
                                    Text(
                                      '${e.value}× · ₹$appSpendInr',
                                      style: AppTypography.metric(
                                        ctx,
                                        size: 13,
                                        color: sheetColors.terracotta,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    DoubleBezelCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sleep Timing (2× HP Drain)',
                            style: Theme.of(ctx).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Dark mode turns on automatically in the evening. Scrolling after bedtime drains Pookie 2× faster.',
                            style: Theme.of(ctx).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 10),
                          Consumer(
                            builder: (ctx, sheetRef, _) {
                              final liveSettings =
                                  sheetRef.watch(settingsStreamProvider).value;
                              final sH = liveSettings?.sleepStartHour ?? 23;
                              final sM = liveSettings?.sleepStartMinute ?? 0;
                              final eH = liveSettings?.sleepEndHour ?? 7;
                              final eM = liveSettings?.sleepEndMinute ?? 0;

                              return Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TactileButton(
                                          label:
                                              'Bed: ${SleepScheduleUtils.formatTime(sH, sM)}',
                                          size: TactileButtonSize.compact,
                                          variant:
                                              TactileButtonVariant.secondary,
                                          onPressed: () async {
                                            final picked = await showTimePicker(
                                              context: ctx,
                                              initialTime: TimeOfDay(
                                                hour: sH,
                                                minute: sM,
                                              ),
                                            );
                                            if (picked != null) {
                                              await db.updateSettings(
                                                AppSettingsCompanion(
                                                  sleepStartHour:
                                                      Value(picked.hour),
                                                  sleepStartMinute:
                                                      Value(picked.minute),
                                                ),
                                              );
                                            }
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: TactileButton(
                                          label:
                                              'Wake: ${SleepScheduleUtils.formatTime(eH, eM)}',
                                          size: TactileButtonSize.compact,
                                          variant:
                                              TactileButtonVariant.secondary,
                                          onPressed: () async {
                                            final picked = await showTimePicker(
                                              context: ctx,
                                              initialTime: TimeOfDay(
                                                hour: eH,
                                                minute: eM,
                                              ),
                                            );
                                            if (picked != null) {
                                              await db.updateSettings(
                                                AppSettingsCompanion(
                                                  sleepEndHour:
                                                      Value(picked.hour),
                                                  sleepEndMinute:
                                                      Value(picked.minute),
                                                ),
                                              );
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  SwitchListTile.adaptive(
                                    contentPadding: EdgeInsets.zero,
                                    title: const Text('Calm Sounds & Chimes'),
                                    value: liveSettings?.soundEffectsEnabled ?? true,
                                    onChanged: (val) async {
                                      await db.updateSettings(
                                        AppSettingsCompanion(
                                          soundEffectsEnabled: Value(val),
                                        ),
                                      );
                                    },
                                  ),
                                  SwitchListTile.adaptive(
                                    contentPadding: EdgeInsets.zero,
                                    title: const Text(
                                      'Sim Late Night (25s Preview)',
                                    ),
                                    value: simLateNightPreviewNotifier.value,
                                    onChanged: (val) {
                                      simLateNightPreviewNotifier.value = val;
                                      if (val) {
                                        _startPreviewSandbox();
                                      } else {
                                        _clearAllPreviews();
                                      }
                                      setSheetState(() {});
                                    },
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Life Stage & Family Emotion Preview',
                                    style: Theme.of(ctx).textTheme.labelMedium,
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      ChoiceChip(
                                        label: const Text('Live'),
                                        selected: _previewLifeStage == null &&
                                            _previewHealthStage == null &&
                                            _previewVillageTier == null &&
                                            _previewLegacyTier == null,
                                        onSelected: (_) {
                                          setState(() {
                                            _previewLifeStage = null;
                                            _previewHealthStage = null;
                                            _previewVillageTier = null;
                                            _previewLegacyTier = null;
                                            _previewBiome = null;
                                          });
                                          if (_simAddedMinutesByPkg.isEmpty &&
                                              !simLateNightPreviewNotifier
                                                  .value) {
                                            _clearAllPreviews();
                                          }
                                          setSheetState(() {});
                                        },
                                      ),
                                      for (final stage in PookieLifeStage.values)
                                        ChoiceChip(
                                          label: Text(
                                            PetHealthCalculator.lifeStageLabel(
                                              stage,
                                            ),
                                          ),
                                          selected: _previewLifeStage == stage &&
                                              _previewHealthStage == null &&
                                              _previewVillageTier == null,
                                          onSelected: (_) {
                                            setState(() {
                                              _previewLifeStage = stage;
                                              _previewHealthStage = null;
                                              _previewVillageTier = null;
                                              _previewLegacyTier = null;
                                              _previewBiome = null;
                                            });
                                            _startPreviewSandbox();
                                            setSheetState(() {});
                                          },
                                        ),
                                      for (final item in [
                                        (tier: 1, label: 'Treehouse', biome: PookieBiome.springBlossom),
                                        (tier: 2, label: 'Windmill', biome: PookieBiome.goldenAutumn),
                                        (tier: 3, label: 'Greenhouse', biome: PookieBiome.starryNight),
                                        (tier: 4, label: 'Lantern Bridge', biome: PookieBiome.starryNight),
                                      ])
                                        ChoiceChip(
                                          label: Text(item.label),
                                          selected: _previewVillageTier == item.tier &&
                                              _previewLegacyTier == null &&
                                              _previewHealthStage == null,
                                          onSelected: (_) {
                                            setState(() {
                                              _previewLifeStage =
                                                  PookieLifeStage.children;
                                              _previewVillageTier = item.tier;
                                              _previewLegacyTier = null;
                                              _previewBiome = item.biome;
                                              _previewHealthStage = null;
                                            });
                                            _startPreviewSandbox();
                                            setSheetState(() {});
                                          },
                                        ),
                                      for (final era in [
                                        (legacy: 2, label: 'Day 100', biome: PookieBiome.goldenAutumn),
                                        (legacy: 4, label: 'Day 365', biome: PookieBiome.starryNight),
                                        (legacy: 7, label: 'Day 1000', biome: PookieBiome.starryNight),
                                      ])
                                        ChoiceChip(
                                          label: Text(era.label),
                                          selected:
                                              _previewLegacyTier == era.legacy &&
                                                  _previewHealthStage == null,
                                          onSelected: (_) {
                                            setState(() {
                                              _previewLifeStage =
                                                  PookieLifeStage.children;
                                              _previewVillageTier = 4;
                                              _previewLegacyTier = era.legacy;
                                              _previewBiome = era.biome;
                                              _previewHealthStage = null;
                                            });
                                            _startPreviewSandbox();
                                            setSheetState(() {});
                                          },
                                        ),
                                      ChoiceChip(
                                        label: const Text('Family Worried'),
                                        selected: _previewHealthStage ==
                                            PetStage.wilting,
                                        onSelected: (_) {
                                          setState(() {
                                            _previewLifeStage ??=
                                                PookieLifeStage.children;
                                            _previewHealthStage =
                                                PetStage.wilting;
                                          });
                                          _startPreviewSandbox();
                                          setSheetState(() {});
                                        },
                                      ),
                                      ChoiceChip(
                                        label: const Text('Family Crying'),
                                        selected:
                                            _previewHealthStage == PetStage.dead,
                                        onSelected: (_) {
                                          setState(() {
                                            _previewLifeStage ??=
                                                PookieLifeStage.children;
                                            _previewHealthStage = PetStage.dead;
                                          });
                                          _startPreviewSandbox();
                                          setSheetState(() {});
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Consumer(
                      builder: (ctx, sheetRef, _) {
                        final liveSettings =
                            sheetRef.watch(settingsStreamProvider).value;
                        final statusVal = optStatusBar ??
                            liveSettings?.statusBarPetEnabled ??
                            statusBarPetEnabled;
                        final recapVal = optRecap ??
                            liveSettings?.notificationsEnabled ??
                            notificationsEnabled;

                        return Column(
                          children: [
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Show Pookie on Status Bar'),
                              subtitle: const Text(
                                'Live HP bar, age & scroll stats in notification shade',
                              ),
                              value: statusVal,
                              onChanged: (val) async {
                                setSheetState(() => optStatusBar = val);
                                await db.updateSettings(
                                  AppSettingsCompanion(
                                    statusBarPetEnabled: Value(val),
                                  ),
                                );
                                if (val) {
                                  await gateway.requestNotificationPermission();
                                } else {
                                  await gateway.hideStatusBarPet();
                                }
                              },
                            ),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Evening Recap (8:30 PM)'),
                              subtitle: const Text(
                                'Daily summary of your focus & Pookie',
                              ),
                              value: recapVal,
                              onChanged: (val) async {
                                setSheetState(() => optRecap = val);
                                await db.updateSettings(
                                  AppSettingsCompanion(
                                    notificationsEnabled: Value(val),
                                  ),
                                );
                                if (val) {
                                  await gateway.requestNotificationPermission();
                                  await gateway.scheduleEveningRecap(
                                    hour: 20,
                                    minute: 30,
                                  );
                                } else {
                                  await gateway.cancelEveningRecap();
                                }
                              },
                            ),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Demo Sim (+15m / +2h)'),
                              subtitle: const Text(
                                'Show quick time-simulation buttons on app cards',
                              ),
                              value: _demoSimEnabled,
                              onChanged: (val) {
                                setState(() => _demoSimEnabled = val);
                                if (val) {
                                  _startPreviewSandbox();
                                } else {
                                  _clearAllPreviews();
                                }
                                setSheetState(() {});
                              },
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TactileButton(
                            label: 'Spend Alert Preview',
                            size: TactileButtonSize.medium,
                            variant: TactileButtonVariant.terracotta,
                            icon: Icons.notifications_active_outlined,
                            onPressed: () async {
                              final granted =
                                  await gateway.requestNotificationPermission();
                              if (!granted) return;
                              final count =
                                  weekUnlocks.isEmpty ? 2 : weekUnlocks.length;
                              final spend =
                                  weekUnlocks.isEmpty ? 32 : weekSpendInr;
                              await gateway.triggerSpendNotification(
                                title:
                                    'You spent ₹$spend unlocking $topAppName',
                                body:
                                    'That’s $count Break Passes used. Tap to see your Weekly Report & adjust limits.',
                                route: '/weekly-report',
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TactileButton(
                            label: 'Weekly Report',
                            size: TactileButtonSize.medium,
                            variant: TactileButtonVariant.primary,
                            icon: Icons.bar_chart_rounded,
                            onPressed: () {
                              Navigator.pop(ctx);
                              context.push('/weekly-report');
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => copyProgressBackup(ctx, db),
                            icon: const Icon(Icons.save_alt_rounded, size: 16),
                            label: const Text('Copy Backup'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final ok = await showRestoreBackupDialog(ctx, db);
                              if (ok && ctx.mounted) {
                                await _syncNativeState();
                              }
                            },
                            icon: const Icon(Icons.restore_rounded, size: 16),
                            label: const Text('Restore'),
                          ),
                        ),
                      ],
                    ),
                  ],
                    ),
                  ),
                ),
                );
              },
            );
          },
        );
      },
    );
  }
}

/// Subtle, GPU-only scroll-linked entrance & depth effect for Dashboard cards.
class _ScrollAwareCard extends StatelessWidget {
  const _ScrollAwareCard({
    required this.controller,
    required this.index,
    required this.child,
  });

  final ScrollController controller;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MotionTokens.isReduced(context)) return child;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 240 + (index.clamp(0, 4) * 40)),
      curve: MotionTokens.standard,
      builder: (context, mountT, inner) {
        return AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            final scrollOffset =
                controller.hasClients ? controller.offset : 0.0;
            // Subtle per-card parallax/scale response to active scroll
            final cardAnchor = index * 135.0;
            final delta = (scrollOffset - cardAnchor).clamp(-160.0, 220.0);
            final scrollScale =
                delta > 40 ? (1.0 - ((delta - 40) / 180.0) * 0.025) : 1.0;

            return Opacity(
              opacity: mountT,
              child: Transform.translate(
                offset: Offset(0, (1.0 - mountT) * 14),
                child: Transform.scale(
                  scale: scrollScale.clamp(0.97, 1.0),
                  child: inner,
                ),
              ),
            );
          },
        );
      },
      child: child,
    );
  }
}

class _LifeMilestoneStrip extends StatelessWidget {
  const _LifeMilestoneStrip({
    required this.streakDays,
    required this.bonusMinutes,
    required this.lifeStage,
    required this.onTap,
  });

  final int streakDays;
  final int bonusMinutes;
  final PookieLifeStage lifeStage;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (nextTarget, nextLabel) =
        PetHealthCalculator.nextMilestoneForStreak(streakDays);
    final progress = (streakDays / nextTarget).clamp(0.0, 1.0);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: c.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_rounded, size: 15, color: c.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Day $streakDays/$nextTarget → $nextLabel',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: c.textPrimary,
                        ),
                  ),
                ),
                Text(
                  '${bonusMinutes}m bonus · Quests ›',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: c.primary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: c.hairline,
                valueColor: AlwaysStoppedAnimation<Color>(c.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PauseCountdownPill extends StatefulWidget {
  const _PauseCountdownPill({
    required this.isPaused,
    required this.pausedUntilMs,
    required this.pauseUsedToday,
    required this.onExpired,
    required this.onTap,
  });

  final bool isPaused;
  final int pausedUntilMs;
  final bool pauseUsedToday;
  final Future<void> Function() onExpired;
  final VoidCallback onTap;

  @override
  State<_PauseCountdownPill> createState() => _PauseCountdownPillState();
}

class _PauseCountdownPillState extends State<_PauseCountdownPill> {
  Timer? _timer;
  bool _expiredTriggered = false;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant _PauseCountdownPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPaused != widget.isPaused ||
        oldWidget.pausedUntilMs != widget.pausedUntilMs) {
      _expiredTriggered = false;
      _syncTimer();
    }
  }

  void _syncTimer() {
    _timer?.cancel();
    if (widget.isPaused && widget.pausedUntilMs > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        final remainingMs =
            widget.pausedUntilMs - DateTime.now().millisecondsSinceEpoch;
        if (remainingMs <= 0 && !_expiredTriggered) {
          _expiredTriggered = true;
          _timer?.cancel();
          widget.onExpired();
        } else {
          setState(() {});
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatCountdown(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final remSec = widget.isPaused && widget.pausedUntilMs > nowMs
        ? ((widget.pausedUntilMs - nowMs) / 1000).ceil()
        : 0;

    final String label;
    final IconData icon;
    final Color bg;
    final Color fg;

    if (widget.isPaused) {
      label = remSec > 0 ? 'Resume · ${_formatCountdown(remSec)}' : 'Resume';
      icon = Icons.play_arrow_rounded;
      bg = c.terracottaSoft;
      fg = c.terracotta;
    } else if (widget.pauseUsedToday) {
      label = 'Paused 1/1';
      icon = Icons.lock_clock_rounded;
      bg = c.surfaceElevated.withValues(alpha: 0.65);
      fg = c.textMuted;
    } else {
      label = 'Pause · 15m';
      icon = Icons.pause_rounded;
      bg = c.surfaceElevated;
      fg = c.textPrimary;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: widget.onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: fg),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 13,
                      color: fg,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
