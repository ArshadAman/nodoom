import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../core/database/app_database.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/motion_tokens.dart';
import 'pip_mascot.dart';
import 'tactile_button.dart';

/// High-energy celebration view shown when the user resists a locked app.
///
/// Combines a radial confetti/leaf burst, an elastic-popping dancing Pookie,
/// an expressive speech bubble, and zero boring progress bars.
class ResistCelebrationView extends StatefulWidget {
  const ResistCelebrationView({
    super.key,
    required this.appName,
    required this.result,
    required this.onDone,
  });

  final String appName;
  final UrgeRecordResult? result;
  final VoidCallback onDone;

  @override
  State<ResistCelebrationView> createState() => _ResistCelebrationViewState();
}

class _ResistCelebrationViewState extends State<ResistCelebrationView>
    with TickerProviderStateMixin {
  late final AnimationController _burstController;
  late final AnimationController _popController;

  @override
  void initState() {
    super.initState();
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();

    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..forward();
  }

  @override
  void dispose() {
    _burstController.dispose();
    _popController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final res = widget.result;
    final reduced = MotionTokens.isReduced(context);

    final isPassEarned = res?.earnedFreePass == true;
    final isAwarded = res?.awarded == true;

    final speechText = isPassEarned
        ? 'FREE 10m PASS!!'
        : isAwarded
            ? 'You saved me!'
            : 'Focus wins!';

    final badgeText = isPassEarned
        ? '30/30 URGE POINTS · FREE PASS!'
        : isAwarded
            ? '+1 URGE POINT · ${res!.urgesToday}/5 TODAY'
            : 'URGE RESISTED';

    final title = isPassEarned
        ? 'Free 10m Pass Unlocked!'
        : isAwarded
            ? 'Pookie is cheering!'
            : 'Willpower +1!';

    final subtitle = isPassEarned
        ? '30 Urge Points collected—enjoy a guilt-free 10m break anytime.'
        : 'You chose yourself over ${widget.appName}.';

    return Scaffold(
      body: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Full-screen radial confetti & leaf burst
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _burstController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _ConfettiBurstPainter(
                      progress: reduced ? 0.45 : _burstController.value,
                      colors: [
                        c.primaryBright,
                        c.amber,
                        c.terracotta,
                        c.success,
                        c.primary,
                      ],
                    ),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),

                  // Speech bubble from Pookie
                  AnimatedBuilder(
                    animation: _popController,
                    builder: (context, child) {
                      final t = reduced
                          ? 1.0
                          : Curves.easeOutBack.transform(_popController.value);
                      return Transform.scale(
                        scale: t,
                        child: Opacity(
                          opacity: _popController.value.clamp(0.0, 1.0),
                          child: child,
                        ),
                      );
                    },
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: c.primary, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: c.primary.withValues(alpha: 0.16),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Text(
                            speechText,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: c.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                        CustomPaint(
                          size: const Size(18, 9),
                          painter: _BubbleTailPainter(
                            fill: c.surface,
                            stroke: c.primary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Dancing Pookie with elastic pop + warm glow
                  AnimatedBuilder(
                    animation: _popController,
                    builder: (context, child) {
                      final scale = reduced
                          ? 1.0
                          : Curves.elasticOut.transform(_popController.value);
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            c.primaryBright.withValues(alpha: 0.24),
                            c.primarySoft.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                      child: PipMascot(
                        mood: isPassEarned ? PipMood.excited : PipMood.dancing,
                        size: 148,
                        interactive: false,
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isPassEarned ? c.amberSoft : c.primarySoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badgeText,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: isPassEarned ? c.amber : c.primary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),

                  const Spacer(),

                  TactileButton(
                    label: 'Back to Home',
                    icon: Icons.home_rounded,
                    onPressed: widget.onDone,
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

class _BubbleTailPainter extends CustomPainter {
  const _BubbleTailPainter({required this.fill, required this.stroke});

  final Color fill;
  final Color stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = fill);
    final border = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0);
    canvas.drawPath(
      border,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _BubbleTailPainter oldDelegate) => false;
}

class _ConfettiBurstPainter extends CustomPainter {
  const _ConfettiBurstPainter({
    required this.progress,
    required this.colors,
  });

  final double progress;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width * 0.5, size.height * 0.44);
    final easeOut = 1.0 - math.pow(1.0 - progress, 3).toDouble();
    final fade = progress > 0.72 ? (1.0 - (progress - 0.72) / 0.28) : 1.0;

    const count = 30;
    for (var i = 0; i < count; i++) {
      final seed = i * 1.6180339;
      final angle = (i / count) * math.pi * 2 + (seed % 0.4);
      final speed = 110.0 + (i % 5) * 42.0;
      final gravity = 140.0 * progress * progress;

      final dx = math.cos(angle) * speed * easeOut;
      final dy = math.sin(angle) * speed * easeOut + gravity;
      final pos = origin + Offset(dx, dy);

      final color = colors[i % colors.length].withValues(alpha: fade.clamp(0.0, 1.0));
      final paint = Paint()..color = color;

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(progress * 6.0 * ((i % 2 == 0) ? 1 : -1) + seed);
      if (i % 3 == 0) {
        canvas.drawCircle(Offset.zero, 4.5, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-5, -2.5, 10, 5),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiBurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
