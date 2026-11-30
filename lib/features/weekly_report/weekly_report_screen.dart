import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/insight_engine.dart';
import '../../core/utils/pet_health.dart';
import '../../shared/widgets/app_icon_avatar.dart';
import '../../shared/widgets/double_bezel_card.dart';
import '../../shared/widgets/pip_mascot.dart';
import '../../shared/widgets/staggered_entrance.dart';

class WeeklyReportScreen extends ConsumerWidget {
  const WeeklyReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final db = ref.read(appDatabaseProvider);
    final apps = ref.watch(restrictedAppsStreamProvider).value ?? [];
    final settings = ref.watch(settingsStreamProvider).value;
    final dateKeys = FocusDateUtils.trailingDateKeys(DateTime.now(), days: 7);
    final weekKey = FocusDateUtils.isoWeekKey(DateTime.now());
    final urgesResistedWeek = settings?.weeklyQuestWeekKey == weekKey
        ? (settings?.weeklyUrgesResisted ?? 0)
        : 0;
    final lifeStage =
        PetHealthCalculator.lifeStageForStreak(settings?.streakDays ?? 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Weekly report')),
      body: FutureBuilder<(List<DailyUsageRecord>, BreakPassSpendSummary)>(
        future: Future.wait([
          db.getUsageForDateRange(dateKeys),
          db.getSpendSummary(
            since: DateTime.now().subtract(const Duration(days: 7)),
          ),
        ]).then(
          (res) => (
            res[0] as List<DailyUsageRecord>,
            res[1] as BreakPassSpendSummary,
          ),
        ),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final records = snapshot.data!.$1;
          final spendSummary = snapshot.data!.$2;
          final passesUsed = spendSummary.totalUnlocks;
          final spendInr = spendSummary.estimatedSpendInr;

          final dailyTotals = <String, int>{for (final k in dateKeys) k: 0};
          final appTotals = <String, int>{};
          var totalUsed = 0;
          var totalLimit = 0;
          var daysWithinLimit = 0;

          for (final r in records) {
            dailyTotals[r.dateKey] = (dailyTotals[r.dateKey] ?? 0) + r.usedMinutes;
            appTotals[r.packageName] =
                (appTotals[r.packageName] ?? 0) + r.usedMinutes;
            totalUsed += r.usedMinutes;
            totalLimit += r.limitMinutes;
          }

          final dailyCapSum =
              apps.fold<int>(0, (sum, a) => sum + a.dailyLimitMinutes);
          for (final k in dateKeys) {
            final usedOnDay = dailyTotals[k] ?? 0;
            if (dailyCapSum > 0 && usedOnDay <= dailyCapSum) {
              daysWithinLimit += 1;
            }
          }

          final totalSaved = (totalLimit - totalUsed).clamp(0, 10000);

          String? topAppName;
          int topAppAvg = 0;
          if (appTotals.isNotEmpty) {
            final topEntry = appTotals.entries.reduce(
              (a, b) => a.value >= b.value ? a : b,
            );
            topAppName = apps
                    .where((a) => a.packageName == topEntry.key)
                    .firstOrNull
                    ?.appName ??
                topEntry.key;
            topAppAvg = (topEntry.value / 7).round();
          }

          final insight = InsightEngine.generateWeeklyInsight(
            totalMinutesSaved: totalSaved,
            breakPassesUsed: passesUsed,
            activeDaysWithinLimit: daysWithinLimit,
            topAppName: topAppName,
            topAppAvgMinutes: topAppAvg,
          );

          final maxDay = dailyTotals.values.fold<int>(60, (m, v) => v > m ? v : m);

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                StaggeredEntrance(
                  index: 0,
                  child: DoubleBezelCard(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const PipMascot(mood: PipMood.happy, size: 64),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Weekly reflection',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                insight,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                StaggeredEntrance(
                  index: 1,
                  child: Row(
                    children: [
                      Expanded(
                        child: DoubleBezelCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Time saved',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                FocusDateUtils.formatMinutes(totalSaved),
                                style: AppTypography.metric(
                                  context,
                                  size: 24,
                                  color: c.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DoubleBezelCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Break Pass spend',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '₹$spendInr · $passesUsed',
                                style: AppTypography.metric(
                                  context,
                                  size: 22,
                                  color: c.terracotta,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                StaggeredEntrance(
                  index: 2,
                  child: Row(
                    children: [
                      Expanded(
                        child: DoubleBezelCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Urges resisted',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '$urgesResistedWeek',
                                style: AppTypography.metric(
                                  context,
                                  size: 24,
                                  color: c.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DoubleBezelCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Life chapter',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                PetHealthCalculator.lifeStageLabel(lifeStage),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(color: c.primary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                StaggeredEntrance(
                  index: 2,
                  child: DoubleBezelCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '7-day usage trend',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 140,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: dateKeys.map((key) {
                              final val = dailyTotals[key] ?? 0;
                              final frac = (val / maxDay).clamp(0.06, 1.0);
                              final dayLabel = key.substring(8);
                              return Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${val}m',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(fontSize: 9),
                                    ),
                                    const SizedBox(height: 6),
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.bottomCenter,
                                        child: FractionallySizedBox(
                                          heightFactor: frac,
                                          child: Container(
                                            width: 22,
                                            decoration: BoxDecoration(
                                              color: val > dailyCapSum &&
                                                      dailyCapSum > 0
                                                  ? c.terracotta
                                                  : c.primaryBright,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      dayLabel,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(fontSize: 11),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'By restricted app (7 days)',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                ...apps.map((app) {
                  final totalForApp = appTotals[app.packageName] ?? 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DoubleBezelCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          AppIconAvatar(
                            appName: app.appName,
                            iconBytes: app.iconBytes,
                            size: 40,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              app.appName,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Text(
                            FocusDateUtils.formatMinutes(totalForApp),
                            style: AppTypography.metric(context, size: 16),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}
