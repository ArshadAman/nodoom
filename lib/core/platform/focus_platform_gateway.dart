import 'package:flutter/services.dart';

/// Represents a launchable app installed on the Android device.
class InstalledAppInfo {
  const InstalledAppInfo({
    required this.packageName,
    required this.appName,
    this.iconBytes,
    this.isSuggestedDistraction = false,
    this.isSimulatedSample = false,
  });

  final String packageName;
  final String appName;
  final Uint8List? iconBytes;
  final bool isSuggestedDistraction;
  final bool isSimulatedSample;
}

/// Platform channel contract between Flutter and the native Android Kotlin module.
abstract class FocusPlatformGateway {
  Future<bool> hasUsageAccess();
  Future<void> requestUsageAccess();
  Future<bool> isAccessibilityEnabled();
  Future<void> requestAccessibilityAccess();
  Future<bool> isNotificationAccessEnabled();
  Future<void> requestNotificationAccess();
  Future<bool> isIgnoringBatteryOptimizations();
  Future<void> requestIgnoreBatteryOptimizations();
  Future<void> openOemBackgroundSettings();
  Future<String> getDeviceManufacturer();
  Future<void> playCalmSound(String type);
  Future<void> startAmbientSound(String soundscape);
  Future<void> stopAmbientSound();
  Future<List<InstalledAppInfo>> getInstalledLaunchableApps();
  Future<int> getTodayUsage(String packageName);
  Future<void> syncFocusRules({
    required Map<String, int> limits,
    required Map<String, String> names,
    required bool paused,
    int pausedUntilMs = 0,
    Map<String, int> offsets = const {},
    String offsetsDateKey = '',
    bool notificationGraceEnabled = true,
    bool isPipDead = false,
    int pomodoroEndsAtMs = 0,
    int pomodoroBreakEndsAtMs = 0,
  });
  Future<void> startFocusMonitoring();
  Future<void> stopFocusMonitoring();
  Future<bool> isMonitoringRunning();
  Future<void> unlockAppForDuration(String packageName, int durationMinutes);
  Future<void> goToDeviceHome();
  Future<void> updateHomeWidget({
    required int focusScore,
    int? vitality,
    required String savedLine,
    required String spendLine,
  });
  Future<bool> requestNotificationPermission();
  Future<bool> triggerSpendNotification({
    required String title,
    required String body,
    String route = '/weekly-report',
  });
  Future<void> scheduleEveningRecap({int hour = 20, int minute = 30});
  Future<void> cancelEveningRecap();
  Future<bool> updateStatusBarPet({
    required String title,
    required String body,
    required int vitality,
    String stage = 'healthy',
  });
  Future<void> hideStatusBarPet();
  Future<String?> consumeInitialRoute();
  Future<bool> openExternalUrl(String url);
  void setDeepLinkHandler(void Function(String route) handler);
}

class AndroidFocusGateway implements FocusPlatformGateway {
  static const MethodChannel _channel = MethodChannel('com.nodoom.app/focus');

  static const Set<String> suggestedPackages = {
    'com.instagram.android',
    'com.google.android.youtube',
    'com.snapchat.android',
    'com.facebook.katana',
    'com.twitter.android',
    'com.android.chrome',
    'com.supercell.brawlstars',
    'com.zhiliaoapp.musically',
  };

  static const List<InstalledAppInfo> _emulatorFallbackDistractions = [
    InstalledAppInfo(
      packageName: 'com.instagram.android',
      appName: 'Instagram',
      isSuggestedDistraction: true,
      isSimulatedSample: true,
    ),
    InstalledAppInfo(
      packageName: 'com.google.android.youtube',
      appName: 'YouTube',
      isSuggestedDistraction: true,
      isSimulatedSample: true,
    ),
    InstalledAppInfo(
      packageName: 'com.snapchat.android',
      appName: 'Snapchat',
      isSuggestedDistraction: true,
      isSimulatedSample: true,
    ),
    InstalledAppInfo(
      packageName: 'com.facebook.katana',
      appName: 'Facebook',
      isSuggestedDistraction: true,
      isSimulatedSample: true,
    ),
    InstalledAppInfo(
      packageName: 'com.twitter.android',
      appName: 'X',
      isSuggestedDistraction: true,
      isSimulatedSample: true,
    ),
    InstalledAppInfo(
      packageName: 'com.supercell.brawlstars',
      appName: 'Brawl Stars',
      isSuggestedDistraction: true,
      isSimulatedSample: true,
    ),
  ];

  @override
  void setDeepLinkHandler(void Function(String route) handler) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onDeepLink') {
        final route = call.arguments as String?;
        if (route != null && route.isNotEmpty) {
          handler(route);
        }
      }
    });
  }

  @override
  Future<List<InstalledAppInfo>> getInstalledLaunchableApps() async {
    final List<InstalledAppInfo> realApps = [];
    try {
      final raw = await _channel.invokeMethod<List<dynamic>>(
        'getInstalledLaunchableApps',
      );
      if (raw != null) {
        for (final item in raw) {
          if (item is Map) {
            final pkg = item['packageName'] as String? ?? '';
            final name = item['appName'] as String? ?? '';
            final icon = item['iconBytes'] as Uint8List?;
            if (pkg.isEmpty || name.isEmpty) continue;
            realApps.add(
              InstalledAppInfo(
                packageName: pkg,
                appName: name,
                iconBytes: icon,
                isSuggestedDistraction: suggestedPackages.contains(pkg),
              ),
            );
          }
        }
      }
    } on MissingPluginException {
      // Fallback for widget tests.
    } on PlatformException {
      // Gracefully fall back if PackageManager query fails.
    }

    final existingPackages = realApps.map((e) => e.packageName).toSet();
    final merged = [...realApps];
    for (final sample in _emulatorFallbackDistractions) {
      if (!existingPackages.contains(sample.packageName)) {
        merged.add(sample);
      }
    }

    merged.sort((a, b) {
      if (a.isSuggestedDistraction != b.isSuggestedDistraction) {
        return a.isSuggestedDistraction ? -1 : 1;
      }
      return a.appName.toLowerCase().compareTo(b.appName.toLowerCase());
    });
    return merged;
  }

  @override
  Future<bool> hasUsageAccess() async {
    try {
      return await _channel.invokeMethod<bool>('hasUsageAccess') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<void> requestUsageAccess() async {
    try {
      await _channel.invokeMethod('requestUsageAccess');
    } on MissingPluginException {
      // Ignore in widget tests.
    }
  }

  @override
  Future<bool> isAccessibilityEnabled() async {
    try {
      return await _channel.invokeMethod<bool>('isAccessibilityEnabled') ??
          false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<void> requestAccessibilityAccess() async {
    try {
      await _channel.invokeMethod('requestAccessibilityAccess');
    } on MissingPluginException {
      // Ignore in widget tests.
    }
  }

  @override
  Future<bool> isNotificationAccessEnabled() async {
    try {
      final res =
          await _channel.invokeMethod<bool>('isNotificationAccessEnabled');
      return res ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<void> requestNotificationAccess() async {
    try {
      await _channel.invokeMethod('requestNotificationAccess');
    } on MissingPluginException {
      // Ignore in widget tests.
    }
  }

  @override
  Future<void> playCalmSound(String type) async {
    try {
      await _channel.invokeMethod('playCalmSound', {'type': type});
    } on MissingPluginException {
      // Ignore in widget tests.
    }
  }

  @override
  Future<void> startAmbientSound(String soundscape) async {
    try {
      await _channel.invokeMethod('startAmbientSound', {'soundscape': soundscape});
    } on MissingPluginException {
      // Ignore in widget tests.
    }
  }

  @override
  Future<void> stopAmbientSound() async {
    try {
      await _channel.invokeMethod('stopAmbientSound');
    } on MissingPluginException {
      // Ignore in widget tests.
    }
  }

  @override
  Future<int> getTodayUsage(String packageName) async {
    try {
      return await _channel.invokeMethod<int>('getTodayUsage', {
            'packageName': packageName,
          }) ??
          0;
    } on MissingPluginException {
      return 0;
    }
  }

  @override
  Future<void> syncFocusRules({
    required Map<String, int> limits,
    required Map<String, String> names,
    required bool paused,
    int pausedUntilMs = 0,
    Map<String, int> offsets = const {},
    String offsetsDateKey = '',
    bool notificationGraceEnabled = true,
    bool isPipDead = false,
    int pomodoroEndsAtMs = 0,
    int pomodoroBreakEndsAtMs = 0,
  }) async {
    try {
      await _channel.invokeMethod('syncFocusRules', {
        'limits': limits,
        'names': names,
        'paused': paused,
        'pausedUntilMs': pausedUntilMs,
        'offsets': offsets,
        'offsetsDateKey': offsetsDateKey,
        'notificationGraceEnabled': notificationGraceEnabled,
        'isPipDead': isPipDead,
        'pomodoroEndsAtMs': pomodoroEndsAtMs,
        'pomodoroBreakEndsAtMs': pomodoroBreakEndsAtMs,
      });
    } on MissingPluginException {
      // Ignore in widget tests.
    }
  }

  @override
  Future<void> startFocusMonitoring() async {
    try {
      await _channel.invokeMethod('startFocusMonitoring');
    } on MissingPluginException {
      // Ignore in widget tests.
    }
  }

  @override
  Future<void> stopFocusMonitoring() async {
    try {
      await _channel.invokeMethod('stopFocusMonitoring');
    } on MissingPluginException {
      // Ignore in widget tests.
    }
  }

  @override
  Future<bool> isMonitoringRunning() async {
    try {
      return await _channel.invokeMethod<bool>('isMonitoringRunning') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<void> unlockAppForDuration(
    String packageName,
    int durationMinutes,
  ) async {
    try {
      await _channel.invokeMethod('unlockAppForDuration', {
        'packageName': packageName,
        'durationMinutes': durationMinutes,
      });
    } on MissingPluginException {
      // Ignore in widget tests.
    }
  }

  @override
  Future<void> goToDeviceHome() async {
    try {
      await _channel.invokeMethod('goToDeviceHome');
    } on MissingPluginException {
      // Ignore in widget tests.
    }
  }

  @override
  Future<void> updateHomeWidget({
    required int focusScore,
    int? vitality,
    required String savedLine,
    required String spendLine,
  }) async {
    try {
      await _channel.invokeMethod('updateHomeWidget', {
        'focusScore': focusScore,
        'vitality': vitality ?? focusScore,
        'savedLine': savedLine,
        'spendLine': spendLine,
      });
    } on MissingPluginException {
      // Ignore in widget tests.
    } on PlatformException {
      // Ignore on unsupported runners.
    }
  }

  @override
  Future<bool> requestNotificationPermission() async {
    try {
      return await _channel.invokeMethod<bool>(
            'requestNotificationPermission',
          ) ??
          false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<bool> triggerSpendNotification({
    required String title,
    required String body,
    String route = '/weekly-report',
  }) async {
    try {
      return await _channel.invokeMethod<bool>('triggerSpendNotification', {
            'title': title,
            'body': body,
            'route': route,
          }) ??
          false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<void> scheduleEveningRecap({int hour = 20, int minute = 30}) async {
    try {
      await _channel.invokeMethod('scheduleEveningRecap', {
        'hour': hour,
        'minute': minute,
      });
    } on MissingPluginException {
      // Ignore in widget tests.
    }
  }

  @override
  Future<void> cancelEveningRecap() async {
    try {
      await _channel.invokeMethod('cancelEveningRecap');
    } on MissingPluginException {
      // Ignore in widget tests.
    }
  }

  @override
  Future<bool> updateStatusBarPet({
    required String title,
    required String body,
    required int vitality,
    String stage = 'healthy',
  }) async {
    try {
      return await _channel.invokeMethod<bool>('updateStatusBarPet', {
            'title': title,
            'body': body,
            'vitality': vitality,
            'stage': stage,
          }) ??
          false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<void> hideStatusBarPet() async {
    try {
      await _channel.invokeMethod('hideStatusBarPet');
    } on MissingPluginException {
      // Ignore in widget tests.
    }
  }

  @override
  Future<String?> consumeInitialRoute() async {
    try {
      return await _channel.invokeMethod<String>('consumeInitialRoute');
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<bool> isIgnoringBatteryOptimizations() async {
    try {
      return await _channel.invokeMethod<bool>(
            'isIgnoringBatteryOptimizations',
          ) ??
          true;
    } on MissingPluginException {
      return true;
    }
  }

  @override
  Future<void> requestIgnoreBatteryOptimizations() async {
    try {
      await _channel.invokeMethod('requestIgnoreBatteryOptimizations');
    } on MissingPluginException {
      // Ignore in widget tests.
    }
  }

  @override
  Future<void> openOemBackgroundSettings() async {
    try {
      await _channel.invokeMethod('openOemBackgroundSettings');
    } on MissingPluginException {
      // Ignore in widget tests.
    }
  }

  @override
  Future<String> getDeviceManufacturer() async {
    try {
      return await _channel.invokeMethod<String>('getDeviceManufacturer') ?? '';
    } on MissingPluginException {
      return '';
    }
  }

  @override
  Future<bool> openExternalUrl(String url) async {
    try {
      return await _channel.invokeMethod<bool>('openExternalUrl', {'url': url}) ??
          false;
    } on MissingPluginException {
      return false;
    }
  }
}
