import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/motion_tokens.dart';

/// Smooth, non-punitive progress ring for daily usage & Focus Score.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 64,
    this.strokeWidth = 7,
    this.activeColor,
    this.trackColor,
    this.center,
  });

  /// 0.0 to 1.0
  final double progress;
  final double size;
  final double strokeWidth;
  final Color? activeColor;
  final Color? trackColor;
  final Widget? center;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final clamped = progress.clamp(0.0, 1.0);
    final resolvedActive = activeColor ??
        (clamped >= 1.0
            ? c.terracotta
            : clamped >= 0.8
                ? c.amber
                : c.primaryBright);
    final resolvedTrack = trackColor ?? c.surfaceElevated;

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: clamped),
        duration: MotionTokens.effective(context, MotionTokens.slow),
        curve: MotionTokens.standard,
        builder: (context, animatedValue, _) {
          return CustomPaint(
            painter: _RingPainter(
              progress: animatedValue,
              strokeWidth: strokeWidth,
              activeColor: resolvedActive,
              trackColor: resolvedTrack,
            ),
            child: Center(child: center),
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.activeColor,
    required this.trackColor,
  });

  final double progress;
  final double strokeWidth;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
