import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/pet_health.dart';
import '../../shared/widgets/double_bezel_card.dart';
import '../../shared/widgets/pip_mascot.dart';
import '../../shared/widgets/staggered_entrance.dart';
import '../../shared/widgets/tactile_button.dart';

class PermissionsScreen extends ConsumerStatefulWidget {
  const PermissionsScreen({super.key, this.fromDashboard = false});

  final bool fromDashboard;

  @override
  ConsumerState<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends ConsumerState<PermissionsScreen>
    with WidgetsBindingObserver {
  bool _usageGranted = false;
  bool _accessibilityGranted = false;
  bool _notificationAccessGranted = false;
  bool _batteryUnrestricted = true;
  String _manufacturer = '';
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshPermissions();
    }
  }

  Future<void> _refreshPermissions() async {
    final gateway = ref.read(focusGatewayProvider);
    final usage = await gateway.hasUsageAccess();
    final acc = await gateway.isAccessibilityEnabled();
    final notifAccess = await gateway.isNotificationAccessEnabled();
    final batteryOk = await gateway.isIgnoringBatteryOptimizations();
    final mfg = await gateway.getDeviceManufacturer();
    if (!mounted) return;
    setState(() {
      _usageGranted = usage;
      _accessibilityGranted = acc;
      _notificationAccessGranted = notifAccess;
      _batteryUnrestricted = batteryOk;
      _manufacturer = mfg;
      _checking = false;
    });
  }

  Future<void> _promptAccessibilityWithDisclosure() async {
    final gateway = ref.read(focusGatewayProvider);
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Accessibility Disclosure'),
        content: const Text(
          'No Doom uses Android AccessibilityService solely to detect when a restricted app enters the foreground so Focus Lock can appear.\n\n'
          'It never reads your messages, passwords, notifications, or screen contents, and never taps buttons inside other apps. All data stays on your device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
    if (proceed == true) {
      await gateway.requestAccessibilityAccess();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final allGranted = _usageGranted && _accessibilityGranted;

    return Scaffold(
      appBar: AppBar(title: const Text('Permissions')),
      body: _checking
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      children: [
                        StaggeredEntrance(
                          index: 0,
                          child: Row(
                            children: [
                              const PipMascot(
                                mood: PipMood.shielded,
                                age: PetAge.baby,
                                size: 76,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Only what Focus Lock needs',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'You stay in full control and can disable or revoke these anytime in Android Settings.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        StaggeredEntrance(
                          index: 1,
                          child: _PermissionCard(
                            title: 'Usage Access',
                            subtitle:
                                'Counts daily minutes spent in the apps you choose to limit. Never reads messages or screen contents.',
                            granted: _usageGranted,
                            icon: Icons.bar_chart_rounded,
                            buttonLabel: _usageGranted
                                ? 'Usage Access Granted'
                                : 'Open Usage Access Settings',
                            onTap: () => ref
                                .read(focusGatewayProvider)
                                .requestUsageAccess(),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        StaggeredEntrance(
                          index: 2,
                          child: _PermissionCard(
                            title: 'App Lock Protection',
                            subtitle:
                                'Detects only when a restricted app at its limit opens so Focus Lock can appear. Never reads text, passwords, or taps buttons.',
                            granted: _accessibilityGranted,
                            icon: Icons.visibility_outlined,
                            buttonLabel: _accessibilityGranted
                                ? 'Accessibility Enabled'
                                : 'Enable Accessibility Service',
                            onTap: _promptAccessibilityWithDisclosure,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        StaggeredEntrance(
                          index: 3,
                          child: _PermissionCard(
                            title: 'Notification Access (Optional · 5-Min Reply Grace)',
                            subtitle:
                                'Detects when you tap a DM notification so you get 5 min to reply without unlocking your feed. Never reads message text. On Android 13+, if greyed out, open App Info → ⋮ → Allow restricted settings.',
                            granted: _notificationAccessGranted,
                            badgeWhenPending: 'Optional',
                            icon: Icons.mark_chat_unread_outlined,
                            buttonLabel: _notificationAccessGranted
                                ? 'Notification Access Enabled'
                                : 'Enable Notification Access',
                            onTap: () => ref
                                .read(focusGatewayProvider)
                                .requestNotificationAccess(),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        StaggeredEntrance(
                          index: 4,
                          child: _PermissionCard(
                            title: '24/7 Background Protection',
                            subtitle: _oemBatterySubtitle(_manufacturer),
                            granted: _batteryUnrestricted,
                            badgeWhenPending: 'Recommended',
                            icon: Icons.battery_saver_rounded,
                            buttonLabel: _batteryUnrestricted
                                ? 'Battery Optimization Off'
                                : 'Turn Off Battery Optimization',
                            onTap: () => ref
                                .read(focusGatewayProvider)
                                .requestIgnoreBatteryOptimizations(),
                            secondaryLabel: 'Open AutoStart / App Battery Settings',
                            onSecondaryTap: () => ref
                                .read(focusGatewayProvider)
                                .openOemBackgroundSettings(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: Column(
                      children: [
                        if (!allGranted)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              'Grant both essential permissions above to continue.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: c.terracotta,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        TactileButton(
                          label: widget.fromDashboard
                              ? 'Back to Dashboard'
                              : 'Continue',
                          trailingIcon: Icons.arrow_forward_rounded,
                          onPressed: allGranted
                              ? () {
                                  if (widget.fromDashboard) {
                                    context.pop();
                                  } else {
                                    context.push('/select-apps');
                                  }
                                }
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  String _oemBatterySubtitle(String mfg) {
    final lower = mfg.toLowerCase();
    final oemHint = (lower.contains('xiaomi') ||
            lower.contains('redmi') ||
            lower.contains('poco'))
        ? 'On Xiaomi/MIUI/HyperOS, also enable AutoStart & set Battery Saver to "No restrictions".'
        : (lower.contains('oppo') ||
                lower.contains('realme') ||
                lower.contains('oneplus'))
            ? 'On Oppo/Realme/OnePlus, also allow Auto-launch & Background activity in App Battery settings.'
            : lower.contains('vivo') || lower.contains('iqoo')
                ? 'On Vivo/iQOO, also allow High background power consumption & Auto-start.'
                : lower.contains('samsung')
                    ? 'On Samsung One UI, set Battery to "Unrestricted" so Focus Lock is never put to sleep.'
                    : 'Disable Android battery optimization so Focus Lock and 5-minute Reply Grace stay active 24/7 with minimal battery.';
    return oemHint;
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.title,
    required this.subtitle,
    required this.granted,
    required this.icon,
    required this.buttonLabel,
    required this.onTap,
    this.badgeWhenPending = 'Required',
    this.secondaryLabel,
    this.onSecondaryTap,
  });

  final String title;
  final String subtitle;
  final bool granted;
  final IconData icon;
  final String buttonLabel;
  final VoidCallback onTap;
  final String badgeWhenPending;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return DoubleBezelCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: granted ? c.successSoft : c.terracottaSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: granted ? c.success : c.terracotta,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: granted ? c.successSoft : c.terracottaSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  granted ? 'Granted' : badgeWhenPending,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: granted ? c.success : c.terracotta,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 14),
          TactileButton(
            label: buttonLabel,
            size: TactileButtonSize.medium,
            variant: granted
                ? TactileButtonVariant.subtle
                : TactileButtonVariant.primary,
            icon: granted ? Icons.check_circle_outline_rounded : null,
            onPressed: onTap,
          ),
          if (secondaryLabel != null && onSecondaryTap != null) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: onSecondaryTap,
                icon: Icon(Icons.tune_rounded, size: 16, color: c.textSecondary),
                label: Text(
                  secondaryLabel!,
                  style: TextStyle(color: c.textSecondary, fontSize: 13),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
