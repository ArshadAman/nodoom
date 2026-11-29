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
  int _limitChangeCooldown = 0;
  Timer? _cooldownTimer;
  int _selectedOptionIndex = 0; // Default: 5m (₹2.50)

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _startChangeLimitConfirmation() {
    if (_limitChangeCooldown > 0) return;
    setState(() => _limitChangeCooldown = 3);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_limitChangeCooldown <= 1) {
        timer.cancel();
        setState(() => _limitChangeCooldown = 0);
        context.push('/limit-setup?editing=true');
      } else {
        setState(() => _limitChangeCooldown -= 1);
      }
    });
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
                          HapticFeedback.lightImpact();
                          if (settings?.soundEffectsEnabled ?? true) {
                            await gateway.playCalmSound('chime_resist');
                          }
                          final res = await db.recordUrgeResisted();
                          await gateway.goToDeviceHome();
                          if (!context.mounted) return;
                          final msg = res.earnedFreePass
                              ? '30 Urge Points! Earned 1 Free 10m Break Pass!'
                              : res.awarded
                                  ? 'Urge resisted! (${res.urgeProgress}/30 → Free 10m Pass)'
                                  : res.reason == 'daily_cap'
                                      ? 'Daily Urge cap (5/5) reached—great restraint!'
                                      : 'Wait 60s between urges to earn another point.';
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(msg)),
                          );
                          context.go('/dashboard');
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

                // DECISION 2 (Secondary): Use Earned/Purchased Break Pass OR Pay to Unlock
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
                else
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
                TextButton(
                  onPressed: _startChangeLimitConfirmation,
                  child: Text(
                    _limitChangeCooldown > 0
                        ? 'Opening limits in $_limitChangeCooldown...'
                        : 'Edit limit',
                    style: TextStyle(
                      color: c.textMuted,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
