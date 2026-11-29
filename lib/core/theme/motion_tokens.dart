import 'package:material_ui/material_ui.dart';

/// Centralized motion tokens for No Doom.
///
/// Follows Apple-level spring physics & restrained cubic-bezier curves.
/// Always respects OS reduced-motion preferences.
abstract final class MotionTokens {
  // Durations
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration moderate = Duration(milliseconds: 350);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration celebration = Duration(milliseconds: 800);

  // Curves (no linear or generic ease-in-out)
  static const Curve standard = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve enter = Cubic(0.0, 0.0, 0.2, 1.0);
  static const Curve exit = Cubic(0.4, 0.0, 1.0, 1.0);

  // Scale & distance
  static const double pressedScale = 0.97;
  static const double subtleScale = 0.98;
  static const double slideOffsetSmall = 6.0;
  static const double slideOffsetMedium = 16.0;

  // Springs
  static const SpringDescription responsiveSpring = SpringDescription(
    mass: 1.0,
    stiffness: 420.0,
    damping: 32.0,
  );

  static const SpringDescription softSpring = SpringDescription(
    mass: 1.0,
    stiffness: 260.0,
    damping: 26.0,
  );

  /// Returns [Duration.zero] when the user has enabled Reduced Motion in OS settings.
  static Duration effective(BuildContext context, Duration duration) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Duration.zero;
    }
    return duration;
  }

  static bool isReduced(BuildContext context) {
    return MediaQuery.disableAnimationsOf(context);
  }
}
