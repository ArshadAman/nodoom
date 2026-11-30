import 'dart:async';
import 'dart:math' as math;
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/pip_mascot.dart';
import '../../shared/widgets/progress_ring.dart';
import '../../shared/widgets/tactile_button.dart';

class PomodoroScreen extends ConsumerStatefulWidget {
  const PomodoroScreen({super.key, this.autostartMinutes});

  final int? autostartMinutes;

  @override
  ConsumerState<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends ConsumerState<PomodoroScreen>
    with SingleTickerProviderStateMixin {
  static const List<int> _durations = [15, 25, 50];

  int _selectedMinutes = 25;
  Timer? _tickTimer;
  late final AnimationController _sceneController;
  bool _isBreakMode = false;
  int _breakEndsAtMs = 0;
  bool _justCompleted = false;
  bool _completing = false;
  bool _autostartHandled = false;

  @override
  void initState() {
    super.initState();
    _sceneController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      _checkCompletion();
      setState(() {});
    });

    if (widget.autostartMinutes != null &&
        _durations.contains(widget.autostartMinutes)) {
      _selectedMinutes = widget.autostartMinutes!;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => _handleAutostart());
  }

  Future<void> _handleAutostart() async {
    if (_autostartHandled || !mounted) return;
    _autostartHandled = true;
    final mins = widget.autostartMinutes;
    if (mins == null || mins <= 0) return;
    final db = ref.read(appDatabaseProvider);
    final settings = await db.getSettings();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (settings.pomodoroEndsAtEpochMs > nowMs) return;

    final endMs = await db.startPomodoroSession(durationMinutes: mins);
    final sound = settings.pomodoroSoundscape;
    if (sound != 'off') {
      await ref.read(focusGatewayProvider).startAmbientSound(sound);
    }
    await _syncNativeRules(endMs);
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _sceneController.dispose();
    ref.read(focusGatewayProvider).stopAmbientSound();
    super.dispose();
  }

  Future<void> _syncNativeRules(int pomodoroEndsAtMs) async {
    final db = ref.read(appDatabaseProvider);
    final gateway = ref.read(focusGatewayProvider);
    final dateKey = ref.read(todayDateKeyProvider);
    final apps = await db.getRestrictedApps();
    final settings = await db.getSettings();
    final limits = {for (final a in apps) a.packageName: a.dailyLimitMinutes};
    final names = {for (final a in apps) a.packageName: a.appName};
    final offsets = db.parseEnforcementOffsets(settings, dateKey);

    await gateway.syncFocusRules(
      limits: limits,
      names: names,
      paused: settings.focusLockPaused,
      pausedUntilMs: settings.pausedUntilEpochMs,
      offsets: offsets,
      offsetsDateKey: dateKey,
      notificationGraceEnabled: settings.notificationGraceEnabled,
      pomodoroEndsAtMs: pomodoroEndsAtMs,
      pomodoroBreakEndsAtMs: settings.pomodoroBreakEndsAtEpochMs,
    );
  }

  Future<void> _checkCompletion() async {
    if (_completing) return;
    final settings = ref.read(settingsStreamProvider).value;
    if (settings == null) return;
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    if (settings.pomodoroEndsAtEpochMs > 0 &&
        nowMs >= settings.pomodoroEndsAtEpochMs) {
      _completing = true;
      final db = ref.read(appDatabaseProvider);
      final gateway = ref.read(focusGatewayProvider);
      final dateKey = ref.read(todayDateKeyProvider);
      final breakMins = await db.completePomodoroSession(dateKey: dateKey);
      await gateway.stopAmbientSound();
      if (settings.soundEffectsEnabled) {
        await gateway.playCalmSound('chime_complete');
      }
      await _syncNativeRules(0);
      _completing = false;
      if (mounted) {
        HapticFeedback.heavyImpact();
        setState(() => _justCompleted = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Focus complete! ${breakMins}m global break active + 10% Pookie HP',
            ),
          ),
        );
      }
    }

    if (_isBreakMode && _breakEndsAtMs > 0 && nowMs >= _breakEndsAtMs) {
      setState(() {
        _isBreakMode = false;
        _breakEndsAtMs = 0;
      });
    }
  }

  Future<void> _confirmEndEarly(AppDatabase db) async {
    final end = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PipMascot(
              mood: PipMood.crying,
              size: 76,
              interactive: false,
            ),
            const SizedBox(height: 12),
            Text(
              'Leave Pookie studying alone?',
              style: Theme.of(ctx).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Ending early forfeits this session\'s +10% HP & break reward.',
              style: Theme.of(ctx).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Focusing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'End Session',
              style: TextStyle(color: ctx.colors.terracotta),
            ),
          ),
        ],
      ),
    );
    if (end != true) return;
    await ref.read(focusGatewayProvider).stopAmbientSound();
    await db.cancelPomodoroSession();
    await _syncNativeRules(0);
  }

  String _formatMmSs(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final db = ref.read(appDatabaseProvider);
    final settings = ref.watch(settingsStreamProvider).value;
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    final endsAtMs = settings?.pomodoroEndsAtEpochMs ?? 0;
    final isFocusActive = endsAtMs > nowMs;
    final focusDurMin = isFocusActive
        ? (settings?.pomodoroDurationMinutes ?? 25)
        : _selectedMinutes;
    final soundscape = settings?.pomodoroSoundscape ?? 'rain';

    final int remainingSec;
    final int totalSec;
    if (isFocusActive) {
      remainingSec = ((endsAtMs - nowMs) / 1000).ceil().clamp(0, 3600);
      totalSec = focusDurMin * 60;
    } else if (_isBreakMode && _breakEndsAtMs > nowMs) {
      remainingSec = ((_breakEndsAtMs - nowMs) / 1000).ceil().clamp(0, 300);
      totalSec = 5 * 60;
    } else {
      remainingSec = _selectedMinutes * 60;
      totalSec = _selectedMinutes * 60;
    }

    final progress =
        totalSec > 0 ? (remainingSec / totalSec).clamp(0.0, 1.0) : 0.0;

    final PipMood mood;
    final String heading;
    final String subheading;
    final globalBreakEndsAtMs = settings?.pomodoroBreakEndsAtEpochMs ?? 0;
    final globalBreakActive = !isFocusActive && globalBreakEndsAtMs > nowMs;
    final globalBreakRemSec =
        globalBreakActive ? ((globalBreakEndsAtMs - nowMs) / 1000).ceil() : 0;

    if (isFocusActive) {
      mood = PipMood.thinking;
      heading = 'Studying together';
      subheading = 'Restricted apps stay locked until 00:00';
    } else if (globalBreakActive) {
      mood = PipMood.cheering;
      heading = 'Break Unlocked!';
      final mm = (globalBreakRemSec ~/ 60).toString().padLeft(2, '0');
      final ss = (globalBreakRemSec % 60).toString().padLeft(2, '0');
      subheading = '$mm:$ss left across all limited apps (use it or lose it)';
    } else if (_isBreakMode && _breakEndsAtMs > nowMs) {
      mood = PipMood.resting;
      heading = '5-min break';
      subheading = 'Stretch, hydrate, and rest your eyes';
    } else if (_justCompleted) {
      mood = PipMood.cheering;
      heading = 'Session complete!';
      subheading = '+10% Pookie HP earned';
    } else {
      mood = PipMood.calm;
      heading = 'Focus Sanctuary';
      subheading = 'Complete a session to unlock an immediate app break + heal Pookie';
    }

    Widget buildControls({required bool compact}) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isFocusActive && !_isBreakMode) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final mins in _durations)
                  ChoiceChip(
                    label: Text(
                      '$mins min · ${AppDatabase.pomodoroBreakMinutesForDuration(mins)}m break',
                    ),
                    selected: _selectedMinutes == mins,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _selectedMinutes = mins;
                        _justCompleted = false;
                      });
                    },
                  ),
              ],
            ),
            SizedBox(height: compact ? 10 : 14),
            TactileButton(
              label: 'Start $_selectedMinutes min Focus',
              icon: Icons.play_arrow_rounded,
              onPressed: () async {
                HapticFeedback.mediumImpact();
                setState(() => _justCompleted = false);
                final endMs = await db.startPomodoroSession(
                  durationMinutes: _selectedMinutes,
                );
                if (soundscape != 'off') {
                  await ref
                      .read(focusGatewayProvider)
                      .startAmbientSound(soundscape);
                }
                await _syncNativeRules(endMs);
              },
            ),
            if (_justCompleted) ...[
              const SizedBox(height: 8),
              TactileButton(
                label: 'Take 5 min Break',
                variant: TactileButtonVariant.secondary,
                icon: Icons.coffee_outlined,
                onPressed: () {
                  setState(() {
                    _isBreakMode = true;
                    _justCompleted = false;
                    _breakEndsAtMs = DateTime.now()
                        .add(const Duration(minutes: 5))
                        .millisecondsSinceEpoch;
                  });
                },
              ),
            ],
          ] else if (isFocusActive) ...[
            TactileButton(
              label: 'End Early',
              variant: TactileButtonVariant.secondary,
              icon: Icons.stop_rounded,
              onPressed: () => _confirmEndEarly(db),
            ),
          ] else ...[
            TactileButton(
              label: 'Skip Break',
              variant: TactileButtonVariant.secondary,
              icon: Icons.skip_next_rounded,
              onPressed: () {
                setState(() {
                  _isBreakMode = false;
                  _breakEndsAtMs = 0;
                });
              },
            ),
          ],
          SizedBox(height: compact ? 10 : 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (final entry in [
                (id: 'off', label: 'Silent'),
                (id: 'rain', label: 'Rain'),
                (id: 'campfire', label: 'Campfire'),
                (id: 'wind', label: 'Wind'),
              ])
                ChoiceChip(
                  label: Text(entry.label),
                  selected: soundscape == entry.id,
                  onSelected: (_) async {
                    HapticFeedback.selectionClick();
                    await db.updateSettings(
                      AppSettingsCompanion(
                        pomodoroSoundscape: Value(entry.id),
                      ),
                    );
                    if (isFocusActive) {
                      if (entry.id == 'off') {
                        await ref.read(focusGatewayProvider).stopAmbientSound();
                      } else {
                        await ref
                            .read(focusGatewayProvider)
                            .startAmbientSound(entry.id);
                      }
                    }
                  },
                ),
            ],
          ),
        ],
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return PopScope(
      canPop: !isFocusActive,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        await _confirmEndEarly(db);
        if (!mounted) return;
        final latest = await db.getSettings();
        if (latest.pomodoroEndsAtEpochMs == 0 && mounted) {
          nav.pop();
        }
      },
      child: Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        ),
        title: const Text('Focus Sanctuary'),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _sceneController,
              builder: (context, _) => CustomPaint(
                painter: _FocusSanctuaryPainter(
                  progress: _sceneController.value,
                  soundscape: soundscape,
                  isFocusActive: isFocusActive,
                  isBreakMode: _isBreakMode,
                  colors: c,
                  isDark: Theme.of(context).brightness == Brightness.dark,
                ),
              ),
            ),
          ),
          SafeArea(
            child: OrientationBuilder(
              builder: (context, orientation) {
                if (orientation == Orientation.landscape) {
                  // Dedicated Desk StandBy Clock layout
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              PipMascot(
                                mood: mood,
                                size: 128,
                                interactive: false,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                heading,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                subheading,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 6,
                          child: Center(
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _formatMmSs(remainingSec),
                                    style: AppTypography.metric(
                                      context,
                                      size: 56,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    width: 260,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(99),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 6,
                                        backgroundColor: c.surfaceElevated,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          _isBreakMode ? c.terracotta : c.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  buildControls(compact: true),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Portrait Focus Sanctuary layout
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      ProgressRing(
                        progress: progress,
                        size: 236,
                        strokeWidth: 11,
                        activeColor: _isBreakMode ? c.terracotta : c.primary,
                        trackColor: c.surface.withValues(alpha: 0.45),
                        center: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PipMascot(
                              mood: mood,
                              size: 98,
                              interactive: false,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _formatMmSs(remainingSec),
                              style: AppTypography.metric(
                                context,
                                size: 34,
                                color: c.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        heading,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subheading,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      buildControls(compact: false),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
    );
  }
}

class _FocusSanctuaryPainter extends CustomPainter {
  const _FocusSanctuaryPainter({
    required this.progress,
    required this.soundscape,
    required this.isFocusActive,
    required this.isBreakMode,
    required this.colors,
    required this.isDark,
  });

  final double progress;
  final String soundscape;
  final bool isFocusActive;
  final bool isBreakMode;
  final NoDoomColors colors;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final topColor = isBreakMode
        ? colors.terracottaSoft
        : soundscape == 'campfire'
            ? (isDark ? const Color(0xFF261710) : const Color(0xFFFDF2E9))
            : soundscape == 'rain'
                ? (isDark ? const Color(0xFF0E1B24) : const Color(0xFFEAF4F8))
                : colors.primarySoft;

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topColor, colors.background],
        ).createShader(Offset.zero & size),
    );

    // Soft radial study-lamp glow behind Pookie (never a hard-edged circle)
    final isLandscape = w > h;
    final glowPulse = math.sin(progress * math.pi * 2) * 8.0;
    final lampCenter = isLandscape
        ? Offset(w * 0.23, h * 0.48)
        : Offset(w * 0.50, h * 0.29);
    final lampRadius = (isLandscape ? h * 0.42 : w * 0.44) + glowPulse;
    final lampColor = isBreakMode ? colors.terracotta : colors.amber;
    canvas.drawCircle(
      lampCenter,
      lampRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            lampColor.withValues(alpha: isFocusActive ? 0.22 : 0.12),
            lampColor.withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(center: lampCenter, radius: lampRadius),
        ),
    );

    if (soundscape == 'rain') {
      final rainPaint = Paint()
        ..color = (isDark ? Colors.white : colors.primary).withValues(alpha: 0.18)
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 22; i++) {
        final t = (progress * 2.5 + i * 0.13) % 1.0;
        final rx = w * ((i * 17) % 97) / 97.0;
        final ry = t * h;
        canvas.drawLine(Offset(rx, ry), Offset(rx - 4, ry + 16), rainPaint);
      }
    } else if (soundscape == 'campfire') {
      for (var i = 0; i < 12; i++) {
        final t = (progress * 1.8 + i * 0.19) % 1.0;
        final ex = w * (0.25 + ((i * 11) % 50) / 100.0) +
            math.sin(t * math.pi * 4) * 10;
        final ey = h * (0.78 - t * 0.52);
        final alpha = math.sin(t * math.pi).clamp(0.0, 1.0);
        canvas.drawCircle(
          Offset(ex, ey),
          2.6,
          Paint()..color = const Color(0xFFF59E0B).withValues(alpha: alpha * 0.65),
        );
      }
    } else {
      for (var i = 0; i < 10; i++) {
        final t = (progress + i * 0.21) % 1.0;
        final fx = w * t;
        final fy = h * (0.25 + ((i * 13) % 45) / 100.0) +
            math.sin(t * math.pi * 4) * 14;
        canvas.drawCircle(
          Offset(fx, fy),
          2.4,
          Paint()..color = colors.primary.withValues(alpha: 0.25),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FocusSanctuaryPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.soundscape != soundscape ||
        oldDelegate.isFocusActive != isFocusActive ||
        oldDelegate.isBreakMode != isBreakMode ||
        oldDelegate.colors != colors;
  }
}
