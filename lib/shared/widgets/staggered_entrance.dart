import 'package:material_ui/material_ui.dart';
import '../../core/theme/motion_tokens.dart';

/// Lightweight, GPU-composited entrance animation without Future.delayed timers
/// so scrolling lists never hitch or re-stall.
class StaggeredEntrance extends StatelessWidget {
  const StaggeredEntrance({
    super.key,
    required this.child,
    this.index = 0,
  });

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    if (MotionTokens.isReduced(context)) {
      return child;
    }

    final duration = Duration(
      milliseconds: 240 + (index.clamp(0, 4) * 45),
    );

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: duration,
      curve: MotionTokens.standard,
      child: child,
      builder: (context, t, inner) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1.0 - t) * 14),
            child: inner,
          ),
        );
      },
    );
  }
}
