import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/providers/app_providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/sleep_schedule.dart';

class _SmoothScrollBehavior extends ScrollBehavior {
  const _SmoothScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }
}

class NoDoomApp extends ConsumerStatefulWidget {
  const NoDoomApp({super.key});

  @override
  ConsumerState<NoDoomApp> createState() => _NoDoomAppState();
}

class _NoDoomAppState extends ConsumerState<NoDoomApp> {
  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    ref.read(focusGatewayProvider).setDeepLinkHandler((route) {
      appRouter.go(route);
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsStreamProvider).value;

    return ValueListenableBuilder<bool>(
      valueListenable: simLateNightPreviewNotifier,
      builder: (context, simNightPreview, _) {
        final useDark = SleepScheduleUtils.shouldUseDarkMode(
          _now,
          sleepStartHour: settings?.sleepStartHour ?? 23,
          sleepStartMinute: settings?.sleepStartMinute ?? 0,
          sleepEndHour: settings?.sleepEndHour ?? 7,
          sleepEndMinute: settings?.sleepEndMinute ?? 0,
          simLateNight: simNightPreview,
        );

        return MaterialApp.router(
          title: 'No Doom',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: useDark ? ThemeMode.dark : ThemeMode.light,
          scrollBehavior: const _SmoothScrollBehavior(),
          routerConfig: appRouter,
        );
      },
    );
  }
}
