import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/pet_health.dart';
import '../../shared/widgets/double_bezel_card.dart';
import '../../shared/widgets/pip_mascot.dart';

Future<void> showQuestsLifeSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _QuestsLifeSheet(),
  );
}

class _QuestsLifeSheet extends ConsumerWidget {
  const _QuestsLifeSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final db = ref.read(appDatabaseProvider);
    final settings = ref.watch(settingsStreamProvider).value;
    final now = DateTime.now();
    final weekKey = FocusDateUtils.isoWeekKey(now);
    final todayKey = FocusDateUtils.toDateKey(now);

    final sameWeek = settings?.weeklyQuestWeekKey == weekKey;
    final weeklyUrges = sameWeek ? (settings?.weeklyUrgesResisted ?? 0) : 0;
    final weeklyClean = sameWeek ? (settings?.weeklyCleanDays ?? 0) : 0;
    final weeklySleep = sameWeek ? (settings?.weeklySleepNights ?? 0) : 0;
    final claimedMask = sameWeek ? (settings?.weeklyClaimedMask ?? 0) : 0;

    final urgesToday = settings?.urgesResistedDateKey == todayKey
        ? (settings?.urgesResistedToday ?? 0)
        : 0;
    final streakDays = settings?.streakDays ?? 0;
    final bonusMin = settings?.bonusFocusMinutes ?? 0;

    final quests = [
      (
        index: 0,
        title: 'Urge Surfer',
        subtitle: 'Resist 5 locked-app urges',
        current: weeklyUrges,
        target: 5,
        icon: Icons.shield_outlined,
      ),
      (
        index: 1,
        title: 'Clean Days',
        subtitle: 'Stay under limits 3 days',
        current: weeklyClean,
        target: 3,
        icon: Icons.eco_outlined,
      ),
      (
        index: 2,
        title: 'Sleep Guardian',
        subtitle: '4 nights without late-night scroll',
        current: weeklySleep,
        target: 4,
        icon: Icons.bedtime_outlined,
      ),
    ];

    final chapters = [
      (days: 0, label: 'Cozy Camp', icon: Icons.local_fire_department_rounded),
      (days: 3, label: 'Built a Home', icon: Icons.cottage_rounded),
      (days: 7, label: 'Married Life', icon: Icons.favorite_rounded),
      (days: 14, label: 'Home Kitchen', icon: Icons.soup_kitchen_rounded),
      (days: 21, label: 'Happy Family', icon: Icons.family_restroom_rounded),
      (days: 28, label: 'Treehouse · Spring', icon: Icons.park_rounded),
      (days: 35, label: 'Windmill · Autumn', icon: Icons.wind_power_rounded),
      (days: 42, label: 'Greenhouse · Starry', icon: Icons.eco_rounded),
      (days: 49, label: 'Lantern Bridge', icon: Icons.wb_twilight_rounded),
      (days: 60, label: 'Star Observatory', icon: Icons.auto_awesome_rounded),
      (days: 100, label: '100-Day Centurion', icon: Icons.emoji_events_rounded),
      (days: 180, label: 'Lantern Festival', icon: Icons.celebration_rounded),
      (days: 365, label: '1-Year Aurora', icon: Icons.nights_stay_rounded),
      (days: 500, label: 'Grand Sanctuary Oak', icon: Icons.forest_rounded),
      (days: 730, label: '2-Year Guardian', icon: Icons.water_drop_rounded),
      (days: 1000, label: '1000-Day Mythic Island', icon: Icons.public_rounded),
    ];
    final bestStreak = settings?.bestStreakDays ?? streakDays;
    final selectedBiomeIdx = settings?.selectedBiomeIndex ?? -1;

    return DraggableScrollableSheet(
      initialChildSize: 0.76,
      minChildSize: 0.35,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: c.background,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.hairline,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const PipMascot(
                    mood: PipMood.cheering,
                    size: 56,
                    interactive: false,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quests & Life Map',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$urgesToday urges · ${bonusMin}m bonus · Best ${bestStreak}d',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Weekly Mastery Quests',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              for (final q in quests) ...[
                _QuestTile(
                  title: q.title,
                  subtitle: q.subtitle,
                  current: q.current,
                  target: q.target,
                  icon: q.icon,
                  claimed: (claimedMask & (1 << q.index)) != 0,
                  onClaim: () async {
                    HapticFeedback.mediumImpact();
                    final ok = await db.claimWeeklyQuestReward(
                      questIndex: q.index,
                      weekKey: weekKey,
                    );
                    if (ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${q.title} claimed! +5m bonus banked.'),
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: AppSpacing.md),
              DoubleBezelCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Theme(
                  data: Theme.of(context).copyWith(
                    dividerColor: Colors.transparent,
                  ),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: const EdgeInsets.only(bottom: 10),
                    initiallyExpanded: false,
                    title: Text(
                      'Life Map & Pookie Village',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      '${chapters.where((ch) => streakDays >= ch.days).length}/${chapters.length} milestones unlocked · Tap to expand',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    children: [
                      for (var i = 0; i < chapters.length; i++) ...[
                        Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: streakDays >= chapters[i].days
                                    ? c.primarySoft
                                    : c.surfaceElevated,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                chapters[i].icon,
                                size: 18,
                                color: streakDays >= chapters[i].days
                                    ? c.primary
                                    : c.textMuted,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                chapters[i].label,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      color: streakDays >= chapters[i].days
                                          ? c.textPrimary
                                          : c.textMuted,
                                    ),
                              ),
                            ),
                            Text(
                              streakDays >= chapters[i].days
                                  ? 'Unlocked'
                                  : 'Day ${chapters[i].days}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: streakDays >= chapters[i].days
                                        ? c.primary
                                        : c.textMuted,
                                  ),
                            ),
                          ],
                        ),
                        if (i < chapters.length - 1) const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Seasonal Biomes',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Auto'),
                    selected: selectedBiomeIdx == -1,
                    onSelected: (_) async {
                      await db.updateSettings(
                        const AppSettingsCompanion(
                          selectedBiomeIndex: Value(-1),
                        ),
                      );
                    },
                  ),
                  for (final entry in [
                    (biome: PookieBiome.meadow, req: 0),
                    (biome: PookieBiome.springBlossom, req: 28),
                    (biome: PookieBiome.goldenAutumn, req: 35),
                    (biome: PookieBiome.starryNight, req: 42),
                  ])
                    ChoiceChip(
                      label: Text(
                        streakDays >= entry.req
                            ? PetHealthCalculator.biomeLabel(entry.biome)
                            : '${PetHealthCalculator.biomeLabel(entry.biome)} (D${entry.req})',
                      ),
                      selected: selectedBiomeIdx == entry.biome.index,
                      onSelected: streakDays >= entry.req
                          ? (_) async {
                              await db.updateSettings(
                                AppSettingsCompanion(
                                  selectedBiomeIndex: Value(entry.biome.index),
                                ),
                              );
                            }
                          : null,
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
  }
}

class _QuestTile extends StatelessWidget {
  const _QuestTile({
    required this.title,
    required this.subtitle,
    required this.current,
    required this.target,
    required this.icon,
    required this.claimed,
    required this.onClaim,
  });

  final String title;
  final String subtitle;
  final int current;
  final int target;
  final IconData icon;
  final bool claimed;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final done = current >= target;
    final progress = (current / target).clamp(0.0, 1.0);

    return DoubleBezelCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: done ? c.primarySoft : c.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 19,
              color: done ? c.primary : c.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$title (${current.clamp(0, target)}/$target)',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 4,
                    backgroundColor: c.hairline,
                    valueColor: AlwaysStoppedAnimation<Color>(c.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (claimed)
            Icon(Icons.check_circle_rounded, color: c.primary, size: 22)
          else if (done)
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onClaim,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: c.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Claim +5m',
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: Colors.white),
                ),
              ),
            )
          else
            Text(
              '+5m',
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: c.textMuted),
            ),
        ],
      ),
    );
  }
}
