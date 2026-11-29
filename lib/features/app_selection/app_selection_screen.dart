import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' show Value;
import '../../core/database/app_database.dart';
import '../../core/platform/focus_platform_gateway.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/app_icon_avatar.dart';
import '../../shared/widgets/double_bezel_card.dart';
import '../../shared/widgets/tactile_button.dart';

class AppSelectionScreen extends ConsumerStatefulWidget {
  const AppSelectionScreen({super.key, this.isEditing = false});

  final bool isEditing;

  @override
  ConsumerState<AppSelectionScreen> createState() => _AppSelectionScreenState();
}

class _AppSelectionScreenState extends ConsumerState<AppSelectionScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  final Set<String> _selectedPackages = {};
  bool _seededFromDb = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleApp(String packageName, {bool isLockedToday = false}) {
    if (isLockedToday && _selectedPackages.contains(packageName)) {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Locked apps cannot be removed today. Use a Break Pass or Pomodoro break.',
          ),
        ),
      );
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedPackages.contains(packageName)) {
        _selectedPackages.remove(packageName);
      } else {
        _selectedPackages.add(packageName);
      }
    });
  }

  Future<void> _saveAndContinue(List<InstalledAppInfo> catalog) async {
    final db = ref.read(appDatabaseProvider);
    final existing = await db.getRestrictedApps();
    final existingMap = {for (final a in existing) a.packageName: a};

    // Remove unselected apps
    for (final old in existing) {
      if (!_selectedPackages.contains(old.packageName)) {
        await db.removeRestrictedApp(old.packageName);
      }
    }

    // Upsert selected apps (preserve existing limit if already configured)
    final catalogMap = {for (final a in catalog) a.packageName: a};
    for (final pkg in _selectedPackages) {
      final info = catalogMap[pkg];
      if (info == null) continue;
      final prev = existingMap[pkg];
      await db.upsertRestrictedApp(
        RestrictedAppsCompanion(
          packageName: Value(info.packageName),
          appName: Value(info.appName),
          iconBytes: Value(info.iconBytes),
          dailyLimitMinutes: Value(prev?.dailyLimitMinutes ?? 45),
          isEnabled: Value(prev?.isEnabled ?? true),
        ),
      );
    }

    if (!mounted) return;
    if (widget.isEditing) {
      context.pushReplacement('/limit-setup?editing=true');
    } else {
      context.push('/limit-setup');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final appsAsync = ref.watch(installedAppsProvider);
    final existingAsync = ref.watch(restrictedAppsStreamProvider);

    // Pre-populate ONLY apps the user previously saved in DB (never auto-select on first run).
    existingAsync.whenData((saved) {
      if (!_seededFromDb && saved.isNotEmpty) {
        _seededFromDb = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _selectedPackages.addAll(saved.map((e) => e.packageName));
            });
          }
        });
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose apps to limit'),
      ),
      body: appsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load apps: $e')),
        data: (apps) {
          final filtered = _query.trim().isEmpty
              ? apps
              : apps
                  .where((a) =>
                      a.appName.toLowerCase().contains(_query.toLowerCase()) ||
                      a.packageName
                          .toLowerCase()
                          .contains(_query.toLowerCase()))
                  .toList();

          return SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Unselected apps like Phone, WhatsApp, Maps, UPI, Camera, and Gmail stay completely normal.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _query = v),
                        decoration: InputDecoration(
                          hintText: 'Search installed apps...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Text(
                            'No matching apps found.',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final app = filtered[index];
                            final selected =
                                _selectedPackages.contains(app.packageName);
                            final restrictedApps =
                                ref.watch(restrictedAppsStreamProvider).value ??
                                    [];
                            final todayUsage =
                                ref.watch(todayUsageStreamProvider).value ?? [];
                            final restrictedMatch = restrictedApps
                                .where((r) => r.packageName == app.packageName)
                                .firstOrNull;
                            final usedToday = todayUsage
                                    .where((u) => u.packageName == app.packageName)
                                    .firstOrNull
                                    ?.usedMinutes ??
                                0;
                            final isLockedToday = restrictedMatch != null &&
                                usedToday >= restrictedMatch.dailyLimitMinutes;
                            return DoubleBezelCard(
                              outerRadius: 20,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              innerColor: selected ? c.primarySoft : c.surface,
                              onTap: () => _toggleApp(
                                app.packageName,
                                isLockedToday: isLockedToday,
                              ),
                              child: Row(
                                children: [
                                  AppIconAvatar(
                                    appName: app.appName,
                                    iconBytes: app.iconBytes,
                                    size: 44,
                                  ),
                                  const SizedBox(width: 14),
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
                                        if (app.isSuggestedDistraction) ...[
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: c.amberSoft,
                                                  borderRadius:
                                                      BorderRadius.circular(99),
                                                ),
                                                child: Text(
                                                  app.isSimulatedSample
                                                      ? 'Suggested · Sample'
                                                      : 'Suggested',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                        color: c.amber,
                                                        fontSize: 10,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 160),
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? c.primary
                                          : c.surfaceElevated,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: selected
                                            ? c.primary
                                            : c.hairline,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: selected
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 18,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: TactileButton(
                    label: _selectedPackages.isEmpty
                        ? 'Select at least 1 app'
                        : 'Set limits (${_selectedPackages.length} selected)',
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: _selectedPackages.isEmpty
                        ? null
                        : () => _saveAndContinue(apps),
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
