import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import 'pip_mascot.dart';

/// Custom graphic-designed brand logo for No Doom.
///
/// Pookie's two eyes & round body form the "oo" in "doom" ("no d[Pookie]m")
/// using rounded Fredoka Bold letterforms with subtle 3D ink depth.
class NoDoomWordmark extends StatelessWidget {
  const NoDoomWordmark({
    super.key,
    this.mood = PipMood.happy,
    this.fontSize = 23,
    this.animate = true,
    this.isActive = true,
  });

  final PipMood mood;
  final double fontSize;
  final bool animate;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final inkColor = isActive ? c.primary : c.textMuted;
    final depthColor = isActive
        ? c.primaryShadow.withValues(alpha: 0.22)
        : c.hairline;

    final baseStyle = GoogleFonts.fredoka(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.8,
      height: 1.0,
      color: inkColor,
      shadows: [
        Shadow(
          color: depthColor,
          offset: Offset(0, fontSize * 0.08),
        ),
      ],
    );

    final pookieSize = fontSize * 1.24;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text('no', style: baseStyle.copyWith(color: c.textPrimary)),
        SizedBox(width: fontSize * 0.14),
        Text('d', style: baseStyle),
        Transform.translate(
          offset: Offset(-fontSize * 0.04, -fontSize * 0.08),
          child: PipMascot(
            mood: mood,
            size: pookieSize,
            animate: animate,
            isActive: isActive,
            interactive: false,
          ),
        ),
        Transform.translate(
          offset: Offset(-fontSize * 0.05, 0),
          child: Text('m', style: baseStyle),
        ),
      ],
    );
  }
}
