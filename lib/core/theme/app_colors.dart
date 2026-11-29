import 'package:material_ui/material_ui.dart';

/// Forest Sage & Warm Sand color system for No Doom.
///
/// Designed for calm, non-punitive focus with WCAG 2.2 AA contrast
/// in both Light (Warm Paper Cream) and Dark (Deep Pine Slate) modes.
@immutable
class NoDoomColors extends ThemeExtension<NoDoomColors> {
  const NoDoomColors({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.outerBezel,
    required this.hairline,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.primaryBright,
    required this.primaryShadow,
    required this.primarySoft,
    required this.terracotta,
    required this.terracottaShadow,
    required this.terracottaSoft,
    required this.amber,
    required this.amberSoft,
    required this.success,
    required this.successSoft,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color outerBezel;
  final Color hairline;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color primary;
  final Color primaryBright;
  final Color primaryShadow;
  final Color primarySoft;
  final Color terracotta;
  final Color terracottaShadow;
  final Color terracottaSoft;
  final Color amber;
  final Color amberSoft;
  final Color success;
  final Color successSoft;

  static const light = NoDoomColors(
    background: Color(0xFFFAF8F4),       // Warm Paper Cream
    surface: Color(0xFFFFFFFF),          // Crisp Card White
    surfaceElevated: Color(0xFFF3EFE6),  // Soft Sand
    outerBezel: Color(0xFFEBE5D8),       // Double-Bezel Outer Tray
    hairline: Color(0xFFE0D9C9),         // Warm Stone Hairline
    textPrimary: Color(0xFF17261F),      // Deep Forest Ink
    textSecondary: Color(0xFF42544B),    // Muted Pine Ink
    textMuted: Color(0xFF6B7D74),        // Soft Sage Gray
    primary: Color(0xFF1B6B4A),          // Deep Forest Sage
    primaryBright: Color(0xFF22A06B),    // Leaf Mint
    primaryShadow: Color(0xFF134E36),    // Tactile 3D Button Lip
    primarySoft: Color(0xFFE3F3EC),      // Mint Wash
    terracotta: Color(0xFFD96B2B),       // Warm Terracotta
    terracottaShadow: Color(0xFFA84C17), // Terracotta 3D Lip
    terracottaSoft: Color(0xFFFBECE3),   // Soft Terracotta Wash
    amber: Color(0xFFC9821E),            // Honey Ochre
    amberSoft: Color(0xFFFAF0DC),        // Ochre Wash
    success: Color(0xFF1D8356),          // Calm Emerald
    successSoft: Color(0xFFE2F5EB),      // Emerald Wash
  );

  static const dark = NoDoomColors(
    background: Color(0xFF0B1310),       // Deep Obsidian Pine
    surface: Color(0xFF172720),          // Elevated Forest Card
    surfaceElevated: Color(0xFF20342B),  // Crisp Inner Pill Surface
    outerBezel: Color(0xFF111D18),       // Double-Bezel Outer Tray
    hairline: Color(0xFF2D453B),         // Clear Pine Hairline
    textPrimary: Color(0xFFF4F7F4),      // Warm Ivory
    textSecondary: Color(0xFFBCCAC2),    // Soft Mist
    textMuted: Color(0xFF8A9E93),        // Muted Lichen
    primary: Color(0xFF34C789),          // Luminous Leaf Mint
    primaryBright: Color(0xFF4BE09F),    // Sprout Glow
    primaryShadow: Color(0xFF156E49),    // Tactile 3D Button Lip
    primarySoft: Color(0xFF163829),      // Rich Emerald Wash
    terracotta: Color(0xFFF08A4B),       // Sunset Terracotta
    terracottaShadow: Color(0xFFA34A18), // Terracotta 3D Lip
    terracottaSoft: Color(0xFF3B2114),   // Deep Terracotta Wash
    amber: Color(0xFFF2B44E),            // Moonlit Honey
    amberSoft: Color(0xFF352912),        // Deep Ochre Wash
    success: Color(0xFF3FD192),          // Calm Mint
    successSoft: Color(0xFF153829),      // Deep Emerald Wash
  );

  @override
  NoDoomColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? outerBezel,
    Color? hairline,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? primary,
    Color? primaryBright,
    Color? primaryShadow,
    Color? primarySoft,
    Color? terracotta,
    Color? terracottaShadow,
    Color? terracottaSoft,
    Color? amber,
    Color? amberSoft,
    Color? success,
    Color? successSoft,
  }) {
    return NoDoomColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      outerBezel: outerBezel ?? this.outerBezel,
      hairline: hairline ?? this.hairline,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      primary: primary ?? this.primary,
      primaryBright: primaryBright ?? this.primaryBright,
      primaryShadow: primaryShadow ?? this.primaryShadow,
      primarySoft: primarySoft ?? this.primarySoft,
      terracotta: terracotta ?? this.terracotta,
      terracottaShadow: terracottaShadow ?? this.terracottaShadow,
      terracottaSoft: terracottaSoft ?? this.terracottaSoft,
      amber: amber ?? this.amber,
      amberSoft: amberSoft ?? this.amberSoft,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
    );
  }

  @override
  NoDoomColors lerp(ThemeExtension<NoDoomColors>? other, double t) {
    if (other is! NoDoomColors) return this;
    return NoDoomColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      outerBezel: Color.lerp(outerBezel, other.outerBezel, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryBright: Color.lerp(primaryBright, other.primaryBright, t)!,
      primaryShadow: Color.lerp(primaryShadow, other.primaryShadow, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      terracotta: Color.lerp(terracotta, other.terracotta, t)!,
      terracottaShadow: Color.lerp(terracottaShadow, other.terracottaShadow, t)!,
      terracottaSoft: Color.lerp(terracottaSoft, other.terracottaSoft, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      amberSoft: Color.lerp(amberSoft, other.amberSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
    );
  }
}

extension NoDoomColorContext on BuildContext {
  NoDoomColors get colors => Theme.of(this).extension<NoDoomColors>()!;
}
