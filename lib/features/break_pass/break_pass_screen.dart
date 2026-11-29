import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_links.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/pet_health.dart';
import '../../shared/widgets/double_bezel_card.dart';
import '../../shared/widgets/pip_mascot.dart';
import '../../shared/widgets/staggered_entrance.dart';
import '../../shared/widgets/tactile_button.dart';

class BreakPassPack {
  const BreakPassPack({
    required this.productId,
    required this.count,
    required this.title,
    required this.priceLabel,
    required this.subtitle,
  });

  final String productId;
  final int count;
  final String title;
  final String priceLabel;
  final String subtitle;
}

class BreakPassScreen extends ConsumerWidget {
  const BreakPassScreen({super.key});

  /// Configurable product catalog (Phase 5 wires Google Play Billing to these IDs).
  static const List<BreakPassPack> packs = [
    BreakPassPack(
      productId: 'break_pass_3',
      count: 3,
      title: '3 Break Passes',
      priceLabel: '₹49',
      subtitle: 'Light backup for busy weeks',
    ),
    BreakPassPack(
      productId: 'break_pass_10',
      count: 10,
      title: '10 Break Passes',
      priceLabel: '₹129',
      subtitle: 'Most popular · Flexible buffer',
    ),
    BreakPassPack(
      productId: 'break_pass_30',
      count: 30,
      title: '30 Break Passes',
      priceLabel: '₹299',
      subtitle: 'Best value · Monthly reserve',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final db = ref.read(appDatabaseProvider);
    final balance = ref.watch(breakPassBalanceStreamProvider).value ?? 0;
    final settings = ref.watch(settingsStreamProvider).value;
    final todayKey = ref.watch(todayDateKeyProvider);
    final todayUsage = ref.watch(todayUsageStreamProvider).value ?? [];
    final totalUsedToday =
        todayUsage.fold<int>(0, (sum, r) => sum + r.usedMinutes);
    final penaltyToday = settings?.lateNightDateKey == todayKey
        ? (settings?.lateNightPenaltyMinutes ?? 0)
        : 0;
    final healthUsedToday = totalUsedToday + penaltyToday;
    final curedToday = settings?.lastCuredDateKey == todayKey;
    final curedAtMinutes = curedToday ? (settings?.curedAtMinutes ?? 0) : 0;
    final petStage = PetHealthCalculator.computeStage(
      healthUsedToday,
      curedToday: curedToday,
      curedAtMinutes: curedAtMinutes,
    );
    final isFainted = petStage == PetStage.dead;

    return Scaffold(
      appBar: AppBar(title: const Text('Break Passes')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            StaggeredEntrance(
              index: 0,
              child: DoubleBezelCard(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const PipMascot(mood: PipMood.calm, size: 72),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current balance',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$balance ${balance == 1 ? 'Pass' : 'Passes'}',
                            style: AppTypography.metric(
                              context,
                              size: 28,
                              color: c.terracotta,
                            ),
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
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.hairline),
                ),
                child: Text(
                  'A Break Pass unlocks one selected app temporarily. It does not remove your daily limit.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ...packs.asMap().entries.map((entry) {
              final idx = entry.key;
              final pack = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: StaggeredEntrance(
                  index: idx + 2,
                  child: DoubleBezelCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              pack.title,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: c.terracottaSoft,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                pack.priceLabel,
                                style: AppTypography.metric(
                                  context,
                                  size: 14,
                                  color: c.terracotta,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          pack.subtitle,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 14),
                        TactileButton(
                          label: 'Test Grant +${pack.count} (Local Prototype)',
                          size: TactileButtonSize.medium,
                          variant: idx == 1
                              ? TactileButtonVariant.terracotta
                              : TactileButtonVariant.subtle,
                          onPressed: () async {
                            HapticFeedback.mediumImpact();
                            await db.addBreakPassTokens(
                              pack.count,
                              'Local test grant: ${pack.title}',
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Added ${pack.count} Break Passes locally.',
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            DoubleBezelCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Pookie Cure Pack (Early)',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: c.primarySoft,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '₹10',
                          style: AppTypography.metric(
                            context,
                            size: 14,
                            color: c.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isFainted
                        ? 'Pookie has already fainted — Cure cannot be used now. Use Revive (₹29) below or wait until midnight.'
                        : 'Heals a tired or aging Pookie (2h–8h) back to full energy before he faints.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  TactileButton(
                    label: isFainted
                        ? 'Unavailable (Pookie Fainted)'
                        : 'Test Cure Pookie (₹10)',
                    size: TactileButtonSize.medium,
                    variant: TactileButtonVariant.primary,
                    icon: Icons.healing_rounded,
                    onPressed: isFainted
                        ? null
                        : () async {
                            HapticFeedback.mediumImpact();
                            await db.curePipWithDirectPack(
                              dateKey: todayKey,
                              currentTotalMinutes: healthUsedToday,
                              priceInr: 10,
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Pookie cured for ₹10!'),
                                ),
                              );
                            }
                          },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            DoubleBezelCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Pookie Revive Pack (8h+)',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: c.terracottaSoft,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '₹29',
                          style: AppTypography.metric(
                            context,
                            size: 14,
                            color: c.terracotta,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isFainted
                        ? 'Revives Pookie immediately after fainting at 8h+ (or wait until midnight for a free reset).'
                        : 'Only needed if Pookie faints at 8h+ of daily scrolling.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  TactileButton(
                    label: isFainted
                        ? 'Test Revive Pookie (₹29)'
                        : 'Only When Fainted (8h+)',
                    size: TactileButtonSize.medium,
                    variant: TactileButtonVariant.terracotta,
                    icon: Icons.favorite_rounded,
                    onPressed: !isFainted
                        ? null
                        : () async {
                            HapticFeedback.mediumImpact();
                            await db.curePipWithDirectPack(
                              dateKey: todayKey,
                              currentTotalMinutes: healthUsedToday,
                              priceInr: 29,
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Pookie revived for ₹29!'),
                                ),
                              );
                            }
                          },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Real Google Play Billing will be enabled in Phase 5 after native blocking is verified on a physical device.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: c.textMuted,
                    fontSize: 12,
                  ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () => ref
                      .read(focusGatewayProvider)
                      .openExternalUrl(AppLinks.termsUrl),
                  child: const Text('Terms & Conditions'),
                ),
                Text('·', style: TextStyle(color: c.textMuted)),
                TextButton(
                  onPressed: () => ref
                      .read(focusGatewayProvider)
                      .openExternalUrl(AppLinks.privacyPolicyUrl),
                  child: const Text('Privacy Policy'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
