import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' show Value;
import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/app_icon_avatar.dart';
import '../../shared/widgets/double_bezel_card.dart';
import '../../shared/widgets/tactile_button.dart';

class LimitSetupScreen extends ConsumerStatefulWidget {
  const LimitSetupScreen({super.key, this.isEditing = false});

  final bool isEditing;

  @override
  ConsumerState<LimitSetupScreen> createState() => _LimitSetupScreenState();
}

class _LimitSetupScreenState extends ConsumerState<LimitSetupScreen> {
  static const List<int> _limitPresets = [15, 30, 45, 60, 90];
  static const List<int> _breakPassOptions = [5, 10, 15, 30];

  final Map<String, int> _limits = {};
  int? _breakPassDuration;
  bool _saving = false;

  Future<void> _pickCustomLimit(String packageName, int current) async {
    int temp = current.clamp(5, 240);
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Custom daily limit'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$temp minutes / day',
                    style: AppTypography.metric(ctx, size: 24),
                  ),
                  const SizedBox(height: 12),
                  Slider(
                    value: temp.toDouble(),
                    min: 5,
                    max: 240,
                    divisions: 47,
                    label: '${temp}m',
                    onChanged: (v) => setDialogState(() => temp = v.round()),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, temp),
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() => _limits[packageName] = result);
    }
  }

  Future<void> _finishSetup(List<RestrictedApp> apps, int breakDuration) async {
    setState(() => _saving = true);
    final db = ref.read(appDatabaseProvider);
    for (final app in apps) {
      final limit = _limits[app.packageName] ?? app.dailyLimitMinutes;
      await db.upsertRestrictedApp(
        RestrictedAppsCompanion(
          packageName: Value(app.packageName),
          appName: Value(app.appName),
          iconBytes: Value(app.iconBytes),
          dailyLimitMinutes: Value(limit),
          isEnabled: Value(app.isEnabled),
        ),
      );
    }

    await db.updateSettings(
      AppSettingsCompanion(
        breakPassDurationMinutes: Value(_breakPassDuration ?? breakDuration),
        onboardingCompleted: const Value(true),
      ),
    );

    // Seed sample 6-day history for Weekly Report exploration if empty.
    final updatedApps = await db.getRestrictedApps();
    await db.seedSampleWeeklyHistoryIfEmpty(updatedApps);

    if (!mounted) return;
    if (widget.isEditing) {
      context.go('/dashboard');
    } else {
      context.go('/tutorial');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final appsAsync = ref.watch(restrictedAppsStreamProvider);
    final settingsAsync = ref.watch(settingsStreamProvider);
    final todayUsage = ref.watch(todayUsageStreamProvider).value ?? [];
    final usageByPkg = {
      for (final u in todayUsage) u.packageName: u.usedMinutes,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily limits'),
      ),
      body: appsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (apps) {
          final currentBreakDuration = _breakPassDuration ??
              settingsAsync.value?.breakPassDurationMinutes ??
              15;

          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      Text(
                        'Set a gentle daily budget for each selected app.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      ...apps.map((app) {
                        final limit =
                            _limits[app.packageName] ?? app.dailyLimitMinutes;
                        final isCustom = !_limitPresets.contains(limit);
                        final usedToday = usageByPkg[app.packageName] ?? 0;
                        final isLockedToday = usedToday >= app.dailyLimitMinutes;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: DoubleBezelCard(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    AppIconAvatar(
                                      appName: app.appName,
                                      iconBytes: app.iconBytes,
                                      size: 40,
                                    ),
                                    const SizedBox(width: 12),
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
                                          if (isLockedToday)
                                            Text(
                                              'Locked today (${usedToday}m / ${app.dailyLimitMinutes}m) · Use Break Pass or Pomodoro',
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
                                    Text(
                                      '${limit}m / day',
                                      style: AppTypography.metric(
                                        context,
                                        size: 16,
                                        color: isLockedToday
                                            ? c.terracotta
                                            : c.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    ..._limitPresets.map((preset) {
                                      final active = limit == preset;
                                      return ChoiceChip(
                                        label: Text('${preset}m'),
                                        selected: active,
                                        selectedColor: c.primarySoft,
                                        labelStyle: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: active
                                              ? c.primary
                                              : c.textSecondary,
                                        ),
                                        onSelected: isLockedToday
                                            ? null
                                            : (_) {
                                                HapticFeedback.selectionClick();
                                                setState(() =>
                                                    _limits[app.packageName] =
                                                        preset);
                                              },
                                      );
                                    }),
                                    ChoiceChip(
                                      label: Text(
                                          isCustom ? 'Custom (${limit}m)' : 'Custom'),
                                      selected: isCustom,
                                      selectedColor: c.primarySoft,
                                      labelStyle: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: isCustom
                                            ? c.primary
                                            : c.textSecondary,
                                      ),
                                      onSelected: isLockedToday
                                          ? null
                                          : (_) => _pickCustomLimit(
                                                app.packageName,
                                                limit,
                                              ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: AppSpacing.md),
                      DoubleBezelCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Break Pass duration',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'When you use a Break Pass, it temporarily unlocks one app for this long.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _breakPassOptions.map((mins) {
                                final active = currentBreakDuration == mins;
                                return ChoiceChip(
                                  label: Text('$mins min'),
                                  selected: active,
                                  selectedColor: c.terracottaSoft,
                                  labelStyle: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: active
                                        ? c.terracotta
                                        : c.textSecondary,
                                  ),
                                  onSelected: (_) {
                                    HapticFeedback.selectionClick();
                                    setState(
                                        () => _breakPassDuration = mins);
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: TactileButton(
                    label: widget.isEditing
                        ? 'Save limits'
                        : 'Activate Focus Lock',
                    isLoading: _saving,
                    trailingIcon: Icons.check_rounded,
                    onPressed: apps.isEmpty
                        ? null
                        : () => _finishSetup(apps, currentBreakDuration),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
