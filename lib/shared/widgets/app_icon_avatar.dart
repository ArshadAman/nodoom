import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';

/// Displays an Android app's real launcher icon bytes, or a clean
/// tinted initial badge when running with simulated sample apps.
class AppIconAvatar extends StatelessWidget {
  const AppIconAvatar({
    super.key,
    required this.appName,
    this.iconBytes,
    this.size = 44,
    this.radius = 14,
  });

  final String appName;
  final Uint8List? iconBytes;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (iconBytes != null && iconBytes!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.memory(
          iconBytes!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
      );
    }

    final letter = appName.isNotEmpty ? appName[0].toUpperCase() : '?';
    final palette = [
      c.primary,
      c.terracotta,
      c.amber,
      c.primaryBright,
    ];
    final tint = palette[appName.hashCode.abs() % palette.length];

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: tint.withValues(alpha: 0.28)),
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(
          fontSize: size * 0.42,
          fontWeight: FontWeight.w800,
          color: tint,
        ),
      ),
    );
  }
}
