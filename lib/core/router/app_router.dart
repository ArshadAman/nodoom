import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/motion_tokens.dart';
import '../../features/app_selection/app_selection_screen.dart';
import '../../features/break_pass/break_pass_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/focus_lock/focus_lock_screen.dart';
import '../../features/limit_setup/limit_setup_screen.dart';
import '../../features/onboarding/permissions_screen.dart';
import '../../features/onboarding/welcome_screen.dart';
import '../../features/pomodoro/pomodoro_screen.dart';
import '../../features/privacy/privacy_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/tutorial/tutorial_screen.dart';
import '../../features/weekly_report/weekly_report_screen.dart';

CustomTransitionPage<void> _buildPage(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  final duration = MotionTokens.effective(context, MotionTokens.moderate);
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    child: child,
    transitionsBuilder: (ctx, animation, secondaryAnimation, widget) {
      if (MotionTokens.isReduced(ctx)) return widget;
      final curved = CurvedAnimation(
        parent: animation,
        curve: MotionTokens.standard,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curved),
          child: widget,
        ),
      );
    },
  );
}

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      pageBuilder: (c, s) => _buildPage(c, s, const SplashScreen()),
    ),
    GoRoute(
      path: '/welcome',
      pageBuilder: (c, s) => _buildPage(c, s, const WelcomeScreen()),
    ),
    GoRoute(
      path: '/permissions',
      pageBuilder: (c, s) => _buildPage(
        c,
        s,
        PermissionsScreen(
          fromDashboard: s.uri.queryParameters['fromDashboard'] == 'true',
        ),
      ),
    ),
    GoRoute(
      path: '/select-apps',
      pageBuilder: (c, s) => _buildPage(
        c,
        s,
        AppSelectionScreen(
          isEditing: s.uri.queryParameters['editing'] == 'true',
        ),
      ),
    ),
    GoRoute(
      path: '/limit-setup',
      pageBuilder: (c, s) => _buildPage(
        c,
        s,
        LimitSetupScreen(
          isEditing: s.uri.queryParameters['editing'] == 'true',
        ),
      ),
    ),
    GoRoute(
      path: '/dashboard',
      pageBuilder: (c, s) => _buildPage(c, s, const DashboardScreen()),
    ),
    GoRoute(
      path: '/lock/:packageName',
      pageBuilder: (c, s) => _buildPage(
        c,
        s,
        FocusLockScreen(
          packageName: Uri.decodeComponent(s.pathParameters['packageName']!),
        ),
      ),
    ),
    GoRoute(
      path: '/break-passes',
      pageBuilder: (c, s) => _buildPage(c, s, const BreakPassScreen()),
    ),
    GoRoute(
      path: '/weekly-report',
      pageBuilder: (c, s) => _buildPage(c, s, const WeeklyReportScreen()),
    ),
    GoRoute(
      path: '/pomodoro',
      pageBuilder: (c, s) => _buildPage(
        c,
        s,
        PomodoroScreen(
          autostartMinutes:
              int.tryParse(s.uri.queryParameters['autostart'] ?? ''),
        ),
      ),
    ),
    GoRoute(
      path: '/privacy',
      pageBuilder: (c, s) => _buildPage(c, s, const PrivacyScreen()),
    ),
    GoRoute(
      path: '/tutorial',
      pageBuilder: (c, s) => _buildPage(
        c,
        s,
        TutorialScreen(
          fromDashboard: s.uri.queryParameters['fromDashboard'] == 'true',
        ),
      ),
    ),
  ],
);
