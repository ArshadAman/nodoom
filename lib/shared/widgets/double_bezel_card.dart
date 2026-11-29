import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';

/// "Double-Bezel" nested card container:
/// outer machined tray shell + inner concentric core surface.
class DoubleBezelCard extends StatelessWidget {
  const DoubleBezelCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.outerRadius = 24,
    this.innerColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double outerRadius;
  final Color? innerColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const shellPadding = 4.0;
    final innerRadius = outerRadius - shellPadding;

    final card = Container(
      decoration: BoxDecoration(
        color: c.outerBezel,
        borderRadius: BorderRadius.circular(outerRadius),
        border: Border.all(color: c.hairline, width: 1),
      ),
      padding: const EdgeInsets.all(shellPadding),
      child: Container(
        decoration: BoxDecoration(
          color: innerColor ?? c.surface,
          borderRadius: BorderRadius.circular(innerRadius),
          boxShadow: [
            BoxShadow(
              color: c.primaryShadow.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: padding,
        child: child,
      ),
    );

    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(outerRadius),
      child: card,
    );
  }
}
