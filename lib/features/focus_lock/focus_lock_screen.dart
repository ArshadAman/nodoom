import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/app_icon_avatar.dart';
import '../../shared/widgets/pip_mascot.dart';
import '../../shared/widgets/staggered_entrance.dart';
import '../../shared/widgets/tactile_button.dart';

class SinglePassOption {
  const SinglePassOption({
    required this.minutes,
    required this.durationLabel,
  });

  final int minutes;
  final String durationLabel;

  int get pricePaise => minutes * 50;

  String get priceLabel {
    final rupees = pricePaise / 100;
    return pricePaise % 100 == 0
        ? '₹${rupees.toInt()}'
        : '₹${rupees.toStringAsFixed(2)}';
  }
}

class FocusLockScreen extends ConsumerStatefulWidget {
  const FocusLockScreen({super.key, required this.packageName});

  final String packageName;

  static const List<SinglePassOption> passOptions = [
    SinglePassOption(minutes: 5, durationLabel: '5m'),
    SinglePassOption(minutes: 10, durationLabel: '10m'),
    SinglePassOption(minutes: 25, durationLabel: '25m'),
    SinglePassOption(minutes: 45, durationLabel: '45m'),
    SinglePassOption(minutes: 60, durationLabel: '1h'),
    SinglePassOption(minutes: 210, durationLabel: '3.5h'),
  ];

  @override
  ConsumerState<FocusLockScreen> createState() => _FocusLockScreenState();
}

class _FocusLockScreenState extends ConsumerState<FocusLockScreen> {
  int _selectedOptionIndex = 0; // Default: 5m (₹2.50)
  bool _celebrating = false;
  UrgeRecordResult? _celebrationResult;
  Timer? _exitTimer;

  @override
  void dispose() {
    _exitTimer?.cancel();
    super.dispose();
  }

  Future<void> _finishExit() async {
    _exitTimer?.cancel();
    final gateway = ref.read(focusGatewayProvider);
    await gateway.goToDeviceHome();
    if (!mounted) return;
    context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final db = ref.read(appDatabaseProvider);
    final gateway = ref.read(focusGatewayProvider);
    final apps = ref.watch(restrictedAppsStreamProvider).value ?? [];
    final usageList = ref.watch(todayUsageStreamProvider).value ?? [];
    final settings = ref.watch(settingsStreamProvider).value;
    final todayKey = ref.watch(todayDateKeyProvider);
    final urgesToday = settings?.urgesResistedDateKey == todayKey
        ? (settings?.urgesResistedToday ?? 0)
        : 0;
    final urgeProgress = settings?.urgePointsProgress ?? 0;
    final bonusMinutes = settings?.bonusFocusMinutes ?? 0;
    final breakPassBalance =
        ref.watch(breakPassBalanceStreamProvider).value ?? 0;

    final app = apps.where((a) => a.packageName == widget.packageName).firstOrNull;
    final appName = app?.appName ?? widget.packageName;
    final limit = app?.dailyLimitMinutes ?? 60;
    final used = usageList
            .where((u) => u.packageName == widget.packageName)
            .firstOrNull
            ?.usedMinutes ??
        limit;
    final selectedPass = FocusLockScreen.passOptions[_selectedOptionIndex];

    if (_celebrating) {
      final res = _celebrationResult;
      final progressVal = ((res?.urgeProgress ?? urgeProgress) /
              AppDatabase.urgePointsPerFreePass)
          .clamp(0.0, 1.0);
      final title = res?.earnedFreePass == true
          ? '30/30 Urge Points!'
          : res?.awarded == true
              ? 'You saved Pookie!'
              : 'Focus protected!';
      final subtitle = res?.earnedFreePass == true
          ? 'You unlocked 1 Free 10m Break Pass! Pookie is dancing for you.'
          : res?.awarded == true
              ? 'Thank you for resisting $appName! +1 Urge Point (${res!.urgeProgress}/30 toward a Free 10m Pass).'
              : res?.reason == 'daily_cap'
                  ? '5/5 Urge Points collected today—amazing willpower!'
                  : 'Nice restraint closing $appName! Take a deep breath.';

      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _finishExit();
        },
        child: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.primarySoft,
                    ),
                    child: PipMascot(
                      mood: res?.earnedFreePass == true
                          ? PipMood.dancing
                          : PipMood.cheering,
                      size: 136,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: c.primarySoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      res?.earnedFreePass == true
                          ? 'FREE 10M PASS UNLOCKED'
                          : res?.awarded == true
                              ? '+1 URGE POINT · ${res!.urgesToday}/5 TODAY'
                              : 'URGE RESISTED',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: c.primary,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: res?.earnedFreePass == true ? 1.0 : progressVal,
                      minHeight: 10,
                      backgroundColor: c.surfaceElevated,
                      color: c.primaryBright,
                    ),
                  ),
                  const Spacer(),
                  TactileButton(
                    label: 'Back to Home',
                    icon: Icons.home_rounded,
                    onPressed: _finishExit,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          gateway.goToDeviceHome();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
            child: Column(
              children: [
                const Spacer(flex: 2),
                const StaggeredEntrance(
                  index: 0,
                  child: PipMascot(mood: PipMood.gentleReminder, size: 108),
                ),
                const SizedBox(height: AppSpacing.lg),
                StaggeredEntrance(
                  index: 1,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIconAvatar(
                        appName: appName,
                        iconBytes: app?.iconBytes,
                        size: 32,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$appName · ${used}m / ${limit}m',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                StaggeredEntrance(
                  index: 2,
                  child: Text(
                    'Time\'s up for today',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: 6),
                StaggeredEntrance(
                  index: 3,
                  child: Text(
                    'Messages stay open. Step back now or unlock briefly.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const Spacer(flex: 2),

                // DECISION 1 (Primary): Resist & Leave
                StaggeredEntrance(
                  index: 4,
                  child: Column(
                    children: [
                      TactileButton(
                        label: urgesToday >= AppDatabase.maxUrgesPerDay
                            ? 'Resist & Leave (5/5 today)'
                            : 'Resist & Leave (+1 Urge · $urgesToday/5)',
                        variant: TactileButtonVariant.primary,
                        icon: Icons.shield_outlined,
                        onPressed: () async {
                          HapticFeedback.heavyImpact();
                          if (settings?.soundEffectsEnabled ?? true) {
                            await gateway.playCalmSound('chime_resist');
                          }
                          final res = await db.recordUrgeResisted();
                          if (!mounted) return;
                          setState(() {
                            _celebrating = true;
                            _celebrationResult = res;
                          });
                          _exitTimer?.cancel();
                          _exitTimer = Timer(
                            const Duration(milliseconds: 2200),
                            _finishExit,
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Urge Points: $urgeProgress / 30 toward 1 Free 10m Pass',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: c.textMuted,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // DECISION 2 (Secondary): Use Earned Quest Bonus, Break Pass, OR Pay to Unlock
                if (bonusMinutes > 0) ...[
                  StaggeredEntrance(
                    index: 5,
                    child: TactileButton(
                      label:
                          'Use Quest Bonus · ${bonusMinutes >= 5 ? 5 : bonusMinutes}m ($bonusMinutes min left)',
                      variant: TactileButtonVariant.secondary,
                      icon: Icons.stars_rounded,
                      onPressed: () async {
                        HapticFeedback.mediumImpact();
                        final unlockMins = bonusMinutes >= 5 ? 5 : bonusMinutes;
                        final ok = await db.consumeBonusFocusMinutes(
                          packageName: widget.packageName,
                          minutes: unlockMins,
                        );
                        if (!ok) return;
                        await gateway.unlockAppForDuration(
                          widget.packageName,
                          unlockMins,
                        );
                        if (!context.mounted) return;
                        context.go('/dashboard');
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (breakPassBalance > 0)
                  StaggeredEntrance(
                    index: 5,
                    child: TactileButton(
                      label:
                          'Use 1 Break Pass · 10m ($breakPassBalance left)',
                      variant: TactileButtonVariant.secondary,
                      icon: Icons.confirmation_number_outlined,
                      onPressed: () async {
                        HapticFeedback.mediumImpact();
                        final ok = await db.consumeBreakPassForApp(
                          packageName: widget.packageName,
                          durationMinutes: 10,
                        );
                        if (!ok) return;
                        await gateway.unlockAppForDuration(
                          widget.packageName,
                          10,
                        );
                        if (!context.mounted) return;
                        context.go('/dashboard');
                      },
                    ),
                  )
                else if (bonusMinutes == 0)
                  StaggeredEntrance(
                    index: 5,
                    child: Column(
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (var i = 0;
                                  i < FocusLockScreen.passOptions.length;
                                  i++) ...[
                                ChoiceChip(
                                  label: Text(
                                    '${FocusLockScreen.passOptions[i].durationLabel} · ${FocusLockScreen.passOptions[i].priceLabel}',
                                  ),
                                  selected: _selectedOptionIndex == i,
                                  onSelected: (_) {
                                    HapticFeedback.selectionClick();
                                    setState(() => _selectedOptionIndex = i);
                                  },
                                ),
                                if (i < FocusLockScreen.passOptions.length - 1)
                                  const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        TactileButton(
                          label:
                              'Unlock ${selectedPass.durationLabel} · ${selectedPass.priceLabel}',
                          variant: TactileButtonVariant.terracotta,
                          icon: Icons.bolt_rounded,
                          onPressed: () async {
                            HapticFeedback.mediumImpact();
                            await db.purchaseAndUnlockSinglePass(
                              packageName: widget.packageName,
                              durationMinutes: selectedPass.minutes,
                              pricePaise: selectedPass.pricePaise,
                            );
                            await gateway.unlockAppForDuration(
                              widget.packageName,
                              selectedPass.minutes,
                            );
                            if (!context.mounted) return;
                            context.go('/dashboard');
                          },
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
