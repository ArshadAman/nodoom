import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_links.dart';
import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/double_bezel_card.dart';
import '../../shared/widgets/pip_mascot.dart';
import '../../shared/widgets/tactile_button.dart';

class PrivacyScreen extends ConsumerStatefulWidget {
  const PrivacyScreen({super.key});

  @override
  ConsumerState<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends ConsumerState<PrivacyScreen>
    with WidgetsBindingObserver {
  bool _notifAccessGranted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAccess();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkAccess();
    }
  }

  Future<void> _checkAccess() async {
    final granted =
        await ref.read(focusGatewayProvider).isNotificationAccessEnabled();
    if (mounted) {
      setState(() => _notifAccessGranted = granted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final db = ref.read(appDatabaseProvider);
    final gateway = ref.read(focusGatewayProvider);
    final settings = ref.watch(settingsStreamProvider).value;
    final graceEnabled = settings?.notificationGraceEnabled ?? true;

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & Control')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            const Center(
              child: PipMascot(mood: PipMood.shielded, size: 96),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Your attention belongs to you.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            DoubleBezelCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('5-Min Notification Reply Grace'),
                    subtitle: const Text(
                      'Tapping a message/social notification grants 5 min to reply, then re-locks. Direct app launches stay locked.',
                    ),
                    value: graceEnabled,
                    onChanged: (val) async {
                      await db.updateSettings(
                        AppSettingsCompanion(
                          notificationGraceEnabled: Value(val),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  TactileButton(
                    label: _notifAccessGranted
                        ? 'Notification Access Enabled'
                        : 'Enable Notification Access (Android Settings)',
                    size: TactileButtonSize.compact,
                    variant: _notifAccessGranted
                        ? TactileButtonVariant.secondary
                        : TactileButtonVariant.primary,
                    icon: _notifAccessGranted
                        ? Icons.check_circle_outline_rounded
                        : Icons.notifications_active_outlined,
                    onPressed: () => gateway.requestNotificationAccess(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _PrivacyItem(
              icon: Icons.smartphone_rounded,
              title: 'Private on your phone',
              body:
                  'Your app limits and screen time never leave your phone.',
              accent: c.primary,
              soft: c.primarySoft,
            ),
            const SizedBox(height: 12),
            _PrivacyItem(
              icon: Icons.mark_chat_read_outlined,
              title: 'Messages stay private',
              body:
                  'No Doom never reads your messages, notifications, or passwords.',
              accent: c.primary,
              soft: c.primarySoft,
            ),
            const SizedBox(height: 12),
            _PrivacyItem(
              icon: Icons.toggle_on_outlined,
              title: 'Always in your control',
              body:
                  'You can pause, change limits, or turn off Focus Lock anytime.',
              accent: c.terracotta,
              soft: c.terracottaSoft,
            ),
            const SizedBox(height: 16),
            DoubleBezelCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 4),
                    child: Text(
                      'Website & Legal',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.public_rounded, color: c.primary),
                    title: const Text('Official Website'),
                    subtitle: const Text('nodoom-tgha.netlify.app'),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    onTap: () => gateway.openExternalUrl(AppLinks.websiteUrl),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.shield_outlined, color: c.primary),
                    title: const Text('Privacy Policy'),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    onTap: () =>
                        gateway.openExternalUrl(AppLinks.privacyPolicyUrl),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.description_outlined, color: c.primary),
                    title: const Text('Terms & Conditions'),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    onTap: () => gateway.openExternalUrl(AppLinks.termsUrl),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyItem extends StatelessWidget {
  const _PrivacyItem({
    required this.icon,
    required this.title,
    required this.body,
    required this.accent,
    required this.soft,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color accent;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return DoubleBezelCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(body, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
