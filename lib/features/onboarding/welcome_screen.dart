import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_links.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/backup_restore_dialog.dart';
import '../../shared/widgets/double_bezel_card.dart';
import '../../shared/widgets/pip_mascot.dart';
import '../../shared/widgets/staggered_entrance.dart';
import '../../shared/widgets/tactile_button.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: c.primarySoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'CALM FOCUS',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: c.primary,
                          ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/privacy'),
                    child: Text(
                      'Privacy',
                      style: TextStyle(
                        color: c.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              const StaggeredEntrance(
                index: 0,
                child: Center(
                  child: PipMascot(mood: PipMood.cheering, size: 148),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              StaggeredEntrance(
                index: 1,
                child: Text(
                  'Never miss important messages.\nStop the endless scroll.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              StaggeredEntrance(
                index: 2,
                child: Text(
                  'Focus Lock helps you reduce distracting scrolling while keeping messages and essential apps available.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              StaggeredEntrance(
                index: 3,
                child: DoubleBezelCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: c.primarySoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.shield_outlined,
                          color: c.primary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Essential apps stay untouched',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Phone, WhatsApp, Maps, UPI, Camera, and Gmail always work normally.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              StaggeredEntrance(
                index: 4,
                child: TactileButton(
                  label: 'Get started',
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: () => context.push('/permissions'),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: TextButton.icon(
                  onPressed: () async {
                    final db = ref.read(appDatabaseProvider);
                    await showRestoreBackupDialog(context, db);
                  },
                  icon: Icon(Icons.restore_rounded, size: 16, color: c.textMuted),
                  label: Text(
                    'Restore existing backup',
                    style: TextStyle(color: c.textMuted, fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => ref
                        .read(focusGatewayProvider)
                        .openExternalUrl(AppLinks.privacyPolicyUrl),
                    child: Text(
                      'Privacy Policy',
                      style: TextStyle(color: c.textMuted, fontSize: 12),
                    ),
                  ),
                  Text('·', style: TextStyle(color: c.textMuted)),
                  TextButton(
                    onPressed: () => ref
                        .read(focusGatewayProvider)
                        .openExternalUrl(AppLinks.termsUrl),
                    child: Text(
                      'Terms & Conditions',
                      style: TextStyle(color: c.textMuted, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
