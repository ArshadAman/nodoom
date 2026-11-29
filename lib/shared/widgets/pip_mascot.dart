import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/motion_tokens.dart';
import '../../core/utils/pet_health.dart';

enum PipMood {
  happy,
  cheering,
  dancing,
  laughing,
  excited,
  winking,
  surprised,
  thinking,
  crying,
  calm,
  gentleReminder,
  resting,
  shielded,
  wilted,
  dying,
  dead,
}

/// "Pookie" — No Doom's live, expressive Calm Sprout/Pebble doodle mascot.
///
/// Supports rich animated emotions: dancing, thinking, crying, cheering,
/// calm, gentleReminder, resting, shielded, wilted, and happy.
class PipMascot extends StatefulWidget {
  const PipMascot({
    super.key,
    this.mood = PipMood.happy,
    this.age = PetAge.baby,
    this.size = 112,
    this.animate = true,
    this.interactive = true,
    this.isActive = true,
    this.onTap,
  });

  final PipMood mood;
  final PetAge age;
  final double size;
  final bool animate;
  final bool interactive;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  State<PipMascot> createState() => _PipMascotState();
}

class _PipMascotState extends State<PipMascot> with TickerProviderStateMixin {
  late final AnimationController _idleController;
  late final AnimationController _pokeController;
  Timer? _blinkTimer;
  bool _isBlinking = false;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: _durationForMood(widget.mood),
    );
    _pokeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );

    if (widget.animate) {
      _idleController.repeat(reverse: true);
      _scheduleBlink();
    }
  }

  Duration _durationForMood(PipMood mood) {
    return switch (mood) {
      PipMood.dancing => const Duration(milliseconds: 1100),
      PipMood.crying || PipMood.dying => const Duration(milliseconds: 1400),
      PipMood.thinking => const Duration(milliseconds: 2200),
      PipMood.dead => const Duration(milliseconds: 3000),
      _ => const Duration(milliseconds: 2600),
    };
  }

  void _scheduleBlink() {
    _blinkTimer?.cancel();
    _blinkTimer = Timer.periodic(const Duration(milliseconds: 3500), (_) async {
      if (!mounted || !widget.animate) return;
      setState(() => _isBlinking = true);
      await Future<void>.delayed(const Duration(milliseconds: 130));
      if (mounted) setState(() => _isBlinking = false);
    });
  }

  void _handleTap() {
    if (!widget.interactive) return;
    HapticFeedback.lightImpact();
    _pokeController.forward(from: 0);
    widget.onTap?.call();
  }

  @override
  void didUpdateWidget(covariant PipMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) {
      _idleController.duration = _durationForMood(widget.mood);
      if (widget.animate) _idleController.repeat(reverse: true);
    }
    if (widget.animate && !_idleController.isAnimating) {
      _idleController.repeat(reverse: true);
      _scheduleBlink();
    } else if (!widget.animate && _idleController.isAnimating) {
      _idleController.stop();
      _blinkTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _idleController.dispose();
    _pokeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reduced = MotionTokens.isReduced(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.interactive ? _handleTap : null,
      child: AnimatedBuilder(
        animation: Listenable.merge([_idleController, _pokeController]),
        builder: (context, _) {
          final t = reduced || !widget.animate ? 0.5 : _idleController.value;
          final poke = reduced ? 0.0 : _pokeController.value;

          final squash = poke > 0 && poke < 1
              ? math.sin(poke * math.pi * 2) * (1 - poke) * 0.14
              : 0.0;
          final scaleX = 1.0 + squash;
          final scaleY = 1.0 - squash * 0.85;

          final (dx, dy, tilt) = switch (widget.mood) {
            PipMood.dancing => (
                math.sin(t * math.pi * 2) * (widget.size * 0.05),
                -math.sin(t * math.pi * 2).abs() * (widget.size * 0.06),
                math.sin(t * math.pi * 2) * 0.12,
              ),
            PipMood.crying || PipMood.dying => (
                math.sin(t * math.pi * 6) * (widget.size * 0.018),
                math.sin(t * math.pi) * (widget.size * 0.015),
                -0.06,
              ),
            PipMood.dead => (
                0.0,
                math.sin(t * math.pi) * (widget.size * 0.012),
                0.18,
              ),
            PipMood.thinking => (
                0.0,
                -math.sin(t * math.pi) * (widget.size * 0.02),
                0.10,
              ),
            _ => (
                0.0,
                -math.sin(t * math.pi) * (widget.size * 0.028),
                0.0,
              ),
          };

          final leafTilt = (t - 0.5) * 0.12 + squash * 0.8;

          return SizedBox(
            width: widget.size,
            height: widget.size,
            child: Transform.translate(
              offset: Offset(dx, dy),
              child: Transform.rotate(
                angle: tilt,
                child: Transform(
                  alignment: Alignment.bottomCenter,
                  transform: Matrix4.diagonal3Values(scaleX, scaleY, 1.0),
                  child: CustomPaint(
                    painter: _PipPainter(
                      mood: widget.mood,
                      age: widget.age,
                      colors: c,
                      leafTilt: leafTilt,
                      isBlinking: _isBlinking,
                      pulse: t,
                      pokeProgress: poke,
                      isActive: widget.isActive,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PipPainter extends CustomPainter {
  const _PipPainter({
    required this.mood,
    required this.age,
    required this.colors,
    required this.leafTilt,
    required this.isBlinking,
    required this.pulse,
    required this.pokeProgress,
    required this.isActive,
  });

  final PipMood mood;
  final PetAge age;
  final NoDoomColors colors;
  final double leafTilt;
  final bool isBlinking;
  final double pulse;
  final double pokeProgress;
  final bool isActive;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.58;

    // Aura for shielded / cheering / dancing / excited / laughing
    if (mood == PipMood.shielded ||
        mood == PipMood.cheering ||
        mood == PipMood.dancing ||
        mood == PipMood.excited ||
        mood == PipMood.laughing) {
      final auraRadius = w * (0.38 + pulse * 0.05);
      canvas.drawCircle(
        Offset(cx, cy),
        auraRadius,
        Paint()
          ..color = colors.primaryBright.withValues(alpha: 0.10)
          ..style = PaintingStyle.fill,
      );
    }

    // Soft ambient shadow under Pookie
    final shadowPaint = Paint()
      ..color = colors.primaryShadow.withValues(alpha: 0.14)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.92),
        width: w * 0.56,
        height: h * 0.1,
      ),
      shadowPaint,
    );

    // Sprout stem & leaves (droops when wilted, crying, dying, or dead)
    canvas.save();
    canvas.translate(cx, h * 0.27);
    final drooped = mood == PipMood.wilted ||
        mood == PipMood.crying ||
        mood == PipMood.dying ||
        mood == PipMood.dead;
    canvas.rotate(drooped ? -0.38 : leafTilt);

    final stemPaint = Paint()
      ..color = mood == PipMood.dead
          ? const Color(0xFF58605C)
          : colors.primaryShadow
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.036
      ..strokeCap = StrokeCap.round;

    final stemPath = Path()
      ..moveTo(0, h * 0.05)
      ..quadraticBezierTo(-w * 0.02, -h * 0.08, 0, -h * 0.14);
    canvas.drawPath(stemPath, stemPaint);

    final leafPaint = Paint()
      ..color = mood == PipMood.dead
          ? const Color(0xFF8C9490)
          : age == PetAge.elder
              ? colors.amber
              : isActive
                  ? colors.primaryBright
                  : colors.textMuted;

    final leftLeaf = Path()
      ..moveTo(0, -h * 0.11)
      ..cubicTo(-w * 0.16, -h * 0.22, -w * 0.22, -h * 0.06, -w * 0.03, -h * 0.07)
      ..close();
    canvas.drawPath(leftLeaf, leafPaint);

    final rightLeaf = Path()
      ..moveTo(0, -h * 0.12)
      ..cubicTo(w * 0.18, -h * 0.25, w * 0.22, -h * 0.07, w * 0.02, -h * 0.08)
      ..close();
    canvas.drawPath(rightLeaf, leafPaint);

    // Adult & Elder grow a fuller 3rd center crown leaf
    if (age == PetAge.adult || age == PetAge.elder) {
      final centerLeaf = Path()
        ..moveTo(0, -h * 0.13)
        ..cubicTo(-w * 0.06, -h * 0.26, w * 0.06, -h * 0.26, 0, -h * 0.13)
        ..close();
      canvas.drawPath(centerLeaf, leafPaint);
    }
    canvas.restore();

    // Main rounded pebble body
    final bodyRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: w * 0.68,
      height: h * 0.60,
    );
    final bodyRRect = RRect.fromRectAndCorners(
      bodyRect,
      topLeft: Radius.circular(w * 0.30),
      topRight: Radius.circular(w * 0.30),
      bottomLeft: Radius.circular(w * 0.26),
      bottomRight: Radius.circular(w * 0.26),
    );

    final isWarmMood = mood == PipMood.gentleReminder ||
        mood == PipMood.wilted ||
        mood == PipMood.crying ||
        mood == PipMood.dying;

    final bodyColor = mood == PipMood.dead
        ? const Color(0xFF7A827E)
        : !isActive
            ? colors.textMuted
            : isWarmMood
                ? colors.terracotta
                : mood == PipMood.resting
                    ? colors.primary.withValues(alpha: 0.85)
                    : colors.primary;

    final bodyShadowColor = mood == PipMood.dead
        ? const Color(0xFF58605C)
        : !isActive
            ? colors.textSecondary
            : isWarmMood
                ? colors.terracottaShadow
                : colors.primaryShadow;

    // 3D bottom lip
    canvas.drawRRect(
      bodyRRect.shift(Offset(0, h * 0.04)),
      Paint()..color = bodyShadowColor,
    );
    canvas.drawRRect(bodyRRect, Paint()..color = bodyColor);

    // Subtle top highlight
    final highlightRect = Rect.fromCenter(
      center: Offset(cx - w * 0.12, cy - h * 0.16),
      width: w * 0.16,
      height: h * 0.07,
    );
    canvas.save();
    canvas.translate(highlightRect.center.dx, highlightRect.center.dy);
    canvas.rotate(-0.35);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: highlightRect.width,
        height: highlightRect.height,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );
    canvas.restore();

    // Soft belly patch
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + h * 0.11),
        width: w * 0.42,
        height: h * 0.26,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.14),
    );

    // Rosy cheeks
    final cheekPaint = Paint()
      ..color = isWarmMood
          ? Colors.white.withValues(alpha: 0.24)
          : colors.terracotta.withValues(alpha: 0.48);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - w * 0.19, cy + h * 0.02),
        width: w * 0.09,
        height: h * 0.055,
      ),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + w * 0.19, cy + h * 0.02),
        width: w * 0.09,
        height: h * 0.055,
      ),
      cheekPaint,
    );

    _drawFace(canvas, w, h, cx, cy);
    _drawEmotionAccents(canvas, w, h, cx, cy);
  }

  void _drawFace(Canvas canvas, double w, double h, double cx, double cy) {
    final eyeY = cy - h * 0.05;
    final eyeOffsetX = w * 0.125;
    const darkInk = Color(0xFF12211A);

    if (mood == PipMood.dead) {
      // X_X eyes
      final xPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.03
        ..strokeCap = StrokeCap.round;

      for (final sign in [-1.0, 1.0]) {
        final ex = cx + sign * eyeOffsetX;
        final r = w * 0.04;
        canvas.drawLine(Offset(ex - r, eyeY - r), Offset(ex + r, eyeY + r), xPaint);
        canvas.drawLine(Offset(ex + r, eyeY - r), Offset(ex - r, eyeY + r), xPaint);
      }
    } else if (mood == PipMood.crying || mood == PipMood.dying) {
      // Squeezed sad eyes (> <)
      final cryEyePaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.03
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final leftPath = Path()
        ..moveTo(cx - eyeOffsetX - w * 0.04, eyeY - h * 0.03)
        ..lineTo(cx - eyeOffsetX + w * 0.03, eyeY)
        ..lineTo(cx - eyeOffsetX - w * 0.04, eyeY + h * 0.03);
      final rightPath = Path()
        ..moveTo(cx + eyeOffsetX + w * 0.04, eyeY - h * 0.03)
        ..lineTo(cx + eyeOffsetX - w * 0.03, eyeY)
        ..lineTo(cx + eyeOffsetX + w * 0.04, eyeY + h * 0.03);
      canvas.drawPath(leftPath, cryEyePaint);
      canvas.drawPath(rightPath, cryEyePaint);
    } else if (mood == PipMood.laughing) {
      // Joyful ^ ^ curved laughing eyes
      final arcPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.036
        ..strokeCap = StrokeCap.round;
      for (final sign in [-1.0, 1.0]) {
        final ex = cx + sign * eyeOffsetX;
        final path = Path()
          ..moveTo(ex - w * 0.052, eyeY + h * 0.015)
          ..quadraticBezierTo(ex, eyeY - h * 0.055, ex + w * 0.052, eyeY + h * 0.015);
        canvas.drawPath(path, arcPaint);
      }
    } else if (mood == PipMood.winking) {
      // Left eye winking (>), right eye bright open
      final winkPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.034
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final lx = cx - eyeOffsetX;
      canvas.drawPath(
        Path()
          ..moveTo(lx - w * 0.04, eyeY - h * 0.03)
          ..lineTo(lx + w * 0.035, eyeY)
          ..lineTo(lx - w * 0.04, eyeY + h * 0.03),
        winkPaint,
      );
      final rx = cx + eyeOffsetX;
      canvas.drawCircle(Offset(rx, eyeY), w * 0.072, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(rx, eyeY), w * 0.042, Paint()..color = darkInk);
      canvas.drawCircle(
        Offset(rx - w * 0.015, eyeY - h * 0.015),
        w * 0.016,
        Paint()..color = Colors.white,
      );
    } else if (isBlinking || mood == PipMood.resting || mood == PipMood.calm) {
      final arcPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.03
        ..strokeCap = StrokeCap.round;

      for (final sign in [-1.0, 1.0]) {
        final ex = cx + sign * eyeOffsetX;
        final path = Path()
          ..moveTo(ex - w * 0.045, eyeY)
          ..quadraticBezierTo(
            ex,
            mood == PipMood.calm && !isBlinking
                ? eyeY - h * 0.035
                : eyeY + h * 0.03,
            ex + w * 0.045,
            eyeY,
          );
        canvas.drawPath(path, arcPaint);
      }
    } else {
      // Thinking looks slightly up-right
      final pupilShiftX = mood == PipMood.thinking ? w * 0.018 : 0.0;
      final pupilShiftY = mood == PipMood.thinking ? -h * 0.018 : 0.0;

      for (final sign in [-1.0, 1.0]) {
        final ex = cx + sign * eyeOffsetX;
        canvas.drawCircle(
          Offset(ex, eyeY),
          w * 0.068,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          Offset(ex + pupilShiftX, eyeY + pupilShiftY),
          w * 0.04,
          Paint()..color = darkInk,
        );
        canvas.drawCircle(
          Offset(ex + pupilShiftX - w * 0.014, eyeY + pupilShiftY - h * 0.014),
          w * 0.015,
          Paint()..color = Colors.white,
        );
      }
    }

    final mouthPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.028
      ..strokeCap = StrokeCap.round;

    final mouthY = cy + h * 0.045;
    if (mood == PipMood.cheering ||
        mood == PipMood.dancing ||
        mood == PipMood.laughing ||
        mood == PipMood.excited) {
      final widthFactor = mood == PipMood.laughing ? 0.08 : 0.068;
      final depthFactor = mood == PipMood.laughing ? 0.095 : 0.08;
      final smile = Path()
        ..moveTo(cx - w * widthFactor, mouthY - h * 0.01)
        ..quadraticBezierTo(
          cx,
          mouthY + h * depthFactor,
          cx + w * widthFactor,
          mouthY - h * 0.01,
        )
        ..close();
      canvas.drawPath(smile, Paint()..color = Colors.white);
    } else if (mood == PipMood.surprised) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, mouthY + h * 0.02),
          width: w * 0.06,
          height: h * 0.075,
        ),
        Paint()..color = Colors.white,
      );
    } else if (mood == PipMood.winking) {
      final smirk = Path()
        ..moveTo(cx - w * 0.045, mouthY)
        ..quadraticBezierTo(cx + w * 0.01, mouthY + h * 0.055, cx + w * 0.06, mouthY - h * 0.01);
      canvas.drawPath(smirk, mouthPaint);
    } else if (mood == PipMood.dead) {
      // Flat line mouth
      canvas.drawLine(
        Offset(cx - w * 0.045, mouthY + h * 0.02),
        Offset(cx + w * 0.045, mouthY + h * 0.02),
        mouthPaint,
      );
    } else if (mood == PipMood.crying || mood == PipMood.dying) {
      // Wavy sad frown
      final frown = Path()
        ..moveTo(cx - w * 0.05, mouthY + h * 0.04)
        ..quadraticBezierTo(cx, mouthY - h * 0.02, cx + w * 0.05, mouthY + h * 0.04);
      canvas.drawPath(frown, mouthPaint);
    } else if (mood == PipMood.thinking) {
      // Curious small 'o' / flat line
      canvas.drawCircle(
        Offset(cx + w * 0.02, mouthY + h * 0.015),
        w * 0.024,
        Paint()..color = Colors.white,
      );
    } else if (mood == PipMood.gentleReminder || mood == PipMood.wilted) {
      final gentle = Path()
        ..moveTo(cx - w * 0.04, mouthY + h * 0.02)
        ..quadraticBezierTo(cx, mouthY, cx + w * 0.04, mouthY + h * 0.02);
      canvas.drawPath(gentle, mouthPaint);
    } else {
      final smile = Path()
        ..moveTo(cx - w * 0.048, mouthY)
        ..quadraticBezierTo(cx, mouthY + h * 0.045, cx + w * 0.048, mouthY);
      canvas.drawPath(smile, mouthPaint);
    }
  }

  void _drawEmotionAccents(
    Canvas canvas,
    double w,
    double h,
    double cx,
    double cy,
  ) {
    // Crying / Dying teardrops falling smoothly
    if (mood == PipMood.crying || mood == PipMood.dying) {
      final tearColor = const Color(0xFF7CC7F7);
      final dropY = cy - h * 0.01 + pulse * h * 0.14;
      final alpha = (1.0 - pulse * 0.6).clamp(0.2, 1.0);
      final tearPaint = Paint()..color = tearColor.withValues(alpha: alpha);
      for (final sign in [-1.0, 1.0]) {
        final tx = cx + sign * w * 0.14;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(tx, dropY),
            width: w * 0.045,
            height: h * 0.065,
          ),
          tearPaint,
        );
      }
    }

    // Thinking floating dots
    if (mood == PipMood.thinking) {
      final dotPaint = Paint()..color = colors.amber;
      final float = math.sin(pulse * math.pi) * h * 0.02;
      canvas.drawCircle(
        Offset(cx + w * 0.27, cy - h * 0.24 - float),
        w * 0.022,
        dotPaint,
      );
      canvas.drawCircle(
        Offset(cx + w * 0.34, cy - h * 0.31 - float * 1.2),
        w * 0.030,
        dotPaint,
      );
      canvas.drawCircle(
        Offset(cx + w * 0.42, cy - h * 0.39 - float * 1.4),
        w * 0.040,
        dotPaint,
      );
    }

    // Dancing / Tap sparkles
    if (mood == PipMood.dancing || (pokeProgress > 0.02 && pokeProgress < 0.95)) {
      final progress = mood == PipMood.dancing ? pulse : pokeProgress;
      final alpha = mood == PipMood.dancing
          ? (0.4 + 0.5 * math.sin(progress * math.pi)).clamp(0.0, 1.0)
          : (1.0 - progress).clamp(0.0, 1.0);
      final spread = mood == PipMood.dancing
          ? math.sin(progress * math.pi) * w * 0.05
          : progress * w * 0.16;
      final sparklePaint = Paint()
        ..color = colors.amber.withValues(alpha: alpha);
      canvas.drawCircle(
        Offset(cx - w * 0.36 - spread * 0.3, cy - h * 0.24 - spread),
        w * 0.032,
        sparklePaint,
      );
      canvas.drawCircle(
        Offset(cx + w * 0.36 + spread * 0.3, cy - h * 0.26 - spread * 0.8),
        w * 0.028,
        sparklePaint,
      );
    }

    // Elder age: silver-white bushy brows, round reading glasses, mustache & walking cane
    if (age == PetAge.elder && mood != PipMood.dead) {
      final silverPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.92)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.03
        ..strokeCap = StrokeCap.round;

      final eyeY = cy - h * 0.05;
      final eyeOffsetX = w * 0.125;

      // Bushy white eyebrows
      for (final sign in [-1.0, 1.0]) {
        final bx = cx + sign * eyeOffsetX;
        canvas.drawLine(
          Offset(bx - w * 0.05, eyeY - h * 0.095),
          Offset(bx + w * 0.05, eyeY - h * 0.085),
          silverPaint,
        );
      }

      // Reading glasses frames + bridge
      final glassPaint = Paint()
        ..color = const Color(0xFFE5D29A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.022;
      canvas.drawCircle(
        Offset(cx - eyeOffsetX, eyeY),
        w * 0.095,
        glassPaint,
      );
      canvas.drawCircle(
        Offset(cx + eyeOffsetX, eyeY),
        w * 0.095,
        glassPaint,
      );
      canvas.drawLine(
        Offset(cx - eyeOffsetX + w * 0.095, eyeY),
        Offset(cx + eyeOffsetX - w * 0.095, eyeY),
        glassPaint,
      );

      // Silver mustache
      final stacheY = cy + h * 0.028;
      final leftStache = Path()
        ..moveTo(cx, stacheY)
        ..quadraticBezierTo(cx - w * 0.07, stacheY - h * 0.015, cx - w * 0.11, stacheY + h * 0.025);
      final rightStache = Path()
        ..moveTo(cx, stacheY)
        ..quadraticBezierTo(cx + w * 0.07, stacheY - h * 0.015, cx + w * 0.11, stacheY + h * 0.025);
      canvas.drawPath(leftStache, silverPaint);
      canvas.drawPath(rightStache, silverPaint);

      // Wooden walking cane beside Pookie
      final canePaint = Paint()
        ..color = const Color(0xFF7A4B2A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.032
        ..strokeCap = StrokeCap.round;
      final caneX = cx + w * 0.38;
      final canePath = Path()
        ..moveTo(caneX, h * 0.88)
        ..lineTo(caneX, cy + h * 0.04)
        ..arcToPoint(
          Offset(caneX - w * 0.06, cy + h * 0.04),
          radius: Radius.circular(w * 0.03),
          clockwise: false,
        );
      canvas.drawPath(canePath, canePaint);
    }

    // Floating golden halo for dead/fainted state
    if (mood == PipMood.dead) {
      final haloY = h * 0.09 + math.sin(pulse * math.pi) * h * 0.02;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, haloY),
          width: w * 0.34,
          height: h * 0.085,
        ),
        Paint()
          ..color = colors.amber
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.026,
      );
    }

    // Shield badge for shielded mood
    if (mood == PipMood.shielded) {
      final shieldCenter = Offset(cx + w * 0.26, cy + h * 0.16);
      canvas.drawCircle(
        shieldCenter,
        w * 0.11,
        Paint()..color = colors.surface,
      );
      canvas.drawCircle(
        shieldCenter,
        w * 0.085,
        Paint()..color = colors.primaryBright,
      );
      final checkPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.024
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final check = Path()
        ..moveTo(shieldCenter.dx - w * 0.035, shieldCenter.dy)
        ..lineTo(shieldCenter.dx - w * 0.008, shieldCenter.dy + w * 0.03)
        ..lineTo(shieldCenter.dx + w * 0.04, shieldCenter.dy - w * 0.028);
      canvas.drawPath(check, checkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PipPainter oldDelegate) {
    return oldDelegate.mood != mood ||
        oldDelegate.age != age ||
        oldDelegate.colors != colors ||
        oldDelegate.leafTilt != leafTilt ||
        oldDelegate.isBlinking != isBlinking ||
        oldDelegate.pulse != pulse ||
        oldDelegate.pokeProgress != pokeProgress ||
        oldDelegate.isActive != isActive;
  }
}
