import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/motion_tokens.dart';
import '../../core/utils/pet_health.dart';
import '../../shared/widgets/double_bezel_card.dart';
import '../../shared/widgets/pip_mascot.dart';
import '../../shared/widgets/tactile_button.dart';

class _TutorialStep {
  const _TutorialStep({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.mood,
    required this.age,
    required this.tip,
  });

  final String eyebrow;
  final String title;
  final String body;
  final PipMood mood;
  final PetAge age;
  final String tip;
}

class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key, this.fromDashboard = false});

  final bool fromDashboard;

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  final PageController _pageController = PageController();
  int _page = 0;

  static const List<_TutorialStep> _steps = [
    _TutorialStep(
      eyebrow: 'STEP 1 · LIFE STAGES & VILLAGE',
      title: 'Grow Pookie from Baby to Family',
      body:
          'Keep daily scrolling under 2h to evolve Pookie from Baby → Growing → Teen → Married → Family, unlocking Village builds (Treehouse, Windmill, Greenhouse, Lantern Bridge) and Day 100/365/1000 eras.',
      mood: PipMood.dancing,
      age: PetAge.baby,
      tip: 'Tap Pookie anytime on the Dashboard to open Settings, Sleep Timing, or Backup.',
    ),
    _TutorialStep(
      eyebrow: 'STEP 2 · HEALTH, SLEEP & AUTO-DARK',
      title: 'Protect Pookie’s HP — especially at night',
      body:
          '2h–5h wilts Pookie, 5h–8h makes him fragile, and 8h+ causes fainting (3h window to save the family). Late-night scrolling after bedtime drains HP 2× faster, and Auto-Dark Mode kicks in for your eyes.',
      mood: PipMood.dying,
      age: PetAge.elder,
      tip: 'At local midnight, daily limits reset and Pookie recovers automatically.',
    ),
    _TutorialStep(
      eyebrow: 'STEP 3 · LOCK & 5-MIN REPLY GRACE',
      title: 'Calm Focus Lock — never miss DMs',
      body:
          'Hit a limit and Focus Lock gives one clear choice: step away to gain an Urge Resisted, or use a Break Pass. Tapping a DM notification grants 5-min Reply Grace, plus you get 1× daily 15-min Pause.',
      mood: PipMood.shielded,
      age: PetAge.baby,
      tip: 'Reply Grace inspects only notification metadata — never your message text.',
    ),
    _TutorialStep(
      eyebrow: 'STEP 4 · POMODORO & QUICK WIDGET',
      title: 'Pomodoro Sanctuary & 1-Tap Widget',
      body:
          'Start a Focus Session with rain/forest ambient audio and cozy landscape mode to lock distracting apps, heal Pookie’s HP, and earn bonus minutes — or launch it in 1 tap from the Home Screen Widget.',
      mood: PipMood.cheering,
      age: PetAge.adult,
      tip: 'Pin the No Doom widget to see Pookie’s live HP bar, streak, and quick Focus button.',
    ),
    _TutorialStep(
      eyebrow: 'STEP 5 · QUESTS & SAFE BACKUPS',
      title: 'Weekly Quests & uninstall-safe rewards',
      body:
          'Every time you walk away from a locked app, you earn an Urge Resisted toward Weekly Mastery Quests. Save a 1-tap Progress Backup in Settings (plus Android Auto Backup) so rewards survive reinstalls.',
      mood: PipMood.dancing,
      age: PetAge.adult,
      tip: 'Use "Copy Backup" before uninstalling and "Restore" on the Welcome screen anytime.',
    ),
    _TutorialStep(
      eyebrow: 'STEP 6 · PRIVACY & 24/7 BATTERY',
      title: '100% private & tuned for 24/7 battery',
      body:
          'WhatsApp, Phone, Maps, UPI, and Camera always stay open. Focus Lock sleeps when your screen is off, and disabling Battery Optimization keeps 24/7 protection reliable on Xiaomi, Oppo, Vivo & Samsung.',
      mood: PipMood.shielded,
      age: PetAge.baby,
      tip: 'Check Permissions → 24/7 Background Protection if locks ever pause in the background.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    HapticFeedback.lightImpact();
    if (_page < _steps.length - 1) {
      _pageController.nextPage(
        duration: MotionTokens.effective(context, MotionTokens.moderate),
        curve: MotionTokens.standard,
      );
    } else {
      _finish();
    }
  }

  void _finish() {
    if (widget.fromDashboard) {
      context.pop();
    } else {
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isLast = _page == _steps.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: const Text('How No Doom works'),
        actions: [
          TextButton(
            onPressed: _finish,
            child: Text(
              'Skip',
              style: TextStyle(
                color: c.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _steps.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, index) {
                  final step = _steps[index];
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: c.primarySoft,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            step.eyebrow,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: c.primary),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Container(
                          width: 172,
                          height: 172,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: step.age == PetAge.dead
                                ? c.surfaceElevated
                                : c.primarySoft,
                          ),
                          alignment: Alignment.center,
                          child: PipMascot(
                            mood: step.mood,
                            age: step.age,
                            size: 136,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          step.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          step.body,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        DoubleBezelCard(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Icon(
                                Icons.lightbulb_outline_rounded,
                                color: c.amber,
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  step.tip,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Animated step dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_steps.length, (i) {
                final active = i == _page;
                return AnimatedContainer(
                  duration: MotionTokens.effective(context, MotionTokens.fast),
                  curve: MotionTokens.standard,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: active ? c.primary : c.hairline,
                    borderRadius: BorderRadius.circular(99),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: TactileButton(
                label: isLast ? 'Start focusing' : 'Next',
                trailingIcon:
                    isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
