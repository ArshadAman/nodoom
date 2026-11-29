import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/motion_tokens.dart';
import '../../shared/widgets/no_doom_wordmark.dart';
import '../../shared/widgets/pip_mascot.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _introController.forward();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final db = ref.read(appDatabaseProvider);
    final gateway = ref.read(focusGatewayProvider);
    await db.ensureInitialized();
    final settings = await db.getSettings();
    final deepLink = await gateway.consumeInitialRoute();
    await Future<void>.delayed(const Duration(milliseconds: 1850));
    if (!mounted) return;
    if (settings.onboardingCompleted) {
      context.go(deepLink ?? '/dashboard');
    } else {
      context.go('/welcome');
    }
  }

  @override
  void dispose() {
    _introController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reduced = MotionTokens.isReduced(context);

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: Listenable.merge([_introController, _pulseController]),
          builder: (context, _) {
            final t = reduced ? 1.0 : _introController.value;
            final pulse = reduced ? 0.5 : _pulseController.value;

            // Elastic pop-up + squash-and-stretch landing for Pookie
            final popCurve = Curves.easeOutBack.transform(t.clamp(0.0, 1.0));
            final squash = t < 0.75
                ? math.sin((t / 0.75) * math.pi * 2) * (1 - t) * 0.16
                : 0.0;
            final scaleX = (0.7 + 0.3 * popCurve) + squash;
            final scaleY = (0.7 + 0.3 * popCurve) - squash * 0.8;
            final dropY = (1.0 - popCurve) * 28.0;

            final textOpacity =
                ((t - 0.32) / 0.45).clamp(0.0, 1.0);
            final textSlide = (1.0 - textOpacity) * 16.0;

            return Column(
              children: [
                const Spacer(),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Transform.scale(
                            scale: (0.85 + 0.15 * popCurve) + pulse * 0.08,
                            child: Container(
                              width: 210,
                              height: 210,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: c.primarySoft.withValues(alpha: 0.48),
                              ),
                            ),
                          ),
                          Transform.scale(
                            scale: (0.85 + 0.15 * popCurve) +
                                (1 - pulse) * 0.05,
                            child: Container(
                              width: 164,
                              height: 164,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: c.primarySoft,
                              ),
                            ),
                          ),
                          Transform.translate(
                            offset: Offset(0, dropY),
                            child: Transform(
                              alignment: Alignment.bottomCenter,
                              transform: Matrix4.diagonal3Values(
                                scaleX,
                                scaleY,
                                1.0,
                              ),
                              child: const PipMascot(
                                mood: PipMood.dancing,
                                size: 138,
                                animate: true,
                                interactive: false,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Opacity(
                        opacity: textOpacity,
                        child: Transform.translate(
                          offset: Offset(0, textSlide),
                          child: Column(
                            children: [
                              const NoDoomWordmark(
                                mood: PipMood.dancing,
                                fontSize: 34,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 40),
                                child: Text(
                                  'Never miss important messages.\nStop the endless scroll.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(color: c.textSecondary),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Opacity(
                  opacity: textOpacity,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: c.surfaceElevated,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: c.hairline),
                    ),
                    child: Text(
                      '100% ON-DEVICE · POOKIE IS READY',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: c.textMuted,
                            letterSpacing: 1.0,
                          ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
