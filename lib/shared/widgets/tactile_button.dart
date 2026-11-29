import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/motion_tokens.dart';

enum TactileButtonVariant { primary, terracotta, secondary, subtle }

enum TactileButtonSize { large, medium, compact }

/// GPU-composited Duolingo-inspired tactile 3D-pressable pill button.
///
/// Uses pure Transform.translate + AnimatedScale (zero layout thrashing)
/// for 60/120fps press responsiveness without hiccups.
class TactileButton extends StatefulWidget {
  const TactileButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = TactileButtonVariant.primary,
    this.size = TactileButtonSize.large,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final TactileButtonVariant variant;
  final TactileButtonSize size;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool expand;

  @override
  State<TactileButton> createState() => _TactileButtonState();
}

class _TactileButtonState extends State<TactileButton> {
  bool _pressed = false;

  void _handleTapDown(TapDownDetails _) {
    if (widget.onPressed == null || widget.isLoading) return;
    setState(() => _pressed = true);
    HapticFeedback.lightImpact();
  }

  void _handleTapUp(TapUpDetails _) {
    if (_pressed) setState(() => _pressed = false);
  }

  void _handleTapCancel() {
    if (_pressed) setState(() => _pressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final disabled = widget.onPressed == null || widget.isLoading;

    final (bg, lip, fg) = switch (widget.variant) {
      TactileButtonVariant.primary => (
          c.primary,
          c.primaryShadow,
          Colors.white,
        ),
      TactileButtonVariant.terracotta => (
          c.terracotta,
          c.terracottaShadow,
          Colors.white,
        ),
      TactileButtonVariant.secondary => (
          c.surface,
          c.hairline,
          c.textPrimary,
        ),
      TactileButtonVariant.subtle => (
          c.primarySoft,
          c.primarySoft.withValues(alpha: 0.75),
          c.primary,
        ),
    };

    final (height, radius, hPad, fontSize, iconSize, lipHeight) =
        switch (widget.size) {
      TactileButtonSize.large => (54.0, 18.0, 20.0, 15.0, 20.0, 4.0),
      TactileButtonSize.medium => (46.0, 15.0, 16.0, 14.0, 18.0, 3.5),
      TactileButtonSize.compact => (40.0, 13.0, 12.0, 13.0, 16.0, 3.0),
    };

    final effectiveBg = disabled ? c.surfaceElevated : bg;
    final effectiveLip = disabled ? c.hairline : lip;
    final effectiveFg = disabled ? c.textMuted : fg;
    final targetPress = _pressed ? lipHeight * 0.8 : 0.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: disabled ? null : widget.onPressed,
      child: AnimatedScale(
        scale: _pressed ? MotionTokens.pressedScale : 1.0,
        duration: MotionTokens.effective(context, MotionTokens.instant),
        curve: MotionTokens.standard,
        child: SizedBox(
          width: widget.expand ? double.infinity : null,
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // 3D bottom lip (static bounds, zero layout churn)
              Positioned(
                left: 0,
                right: 0,
                top: lipHeight,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: effectiveLip,
                    borderRadius: BorderRadius.circular(radius),
                  ),
                ),
              ),
              // Interactive face translated strictly on GPU
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                bottom: lipHeight,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: targetPress),
                  duration:
                      MotionTokens.effective(context, MotionTokens.instant),
                  curve: MotionTokens.standard,
                  builder: (context, offsetY, child) {
                    return Transform.translate(
                      offset: Offset(0, offsetY),
                      child: child,
                    );
                  },
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: effectiveBg,
                      borderRadius: BorderRadius.circular(radius),
                      border: widget.variant == TactileButtonVariant.secondary
                          ? Border.all(color: c.hairline, width: 1.4)
                          : null,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize:
                            widget.expand ? MainAxisSize.max : MainAxisSize.min,
                        children: [
                          if (widget.isLoading) ...[
                            SizedBox(
                              width: iconSize - 2,
                              height: iconSize - 2,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: effectiveFg,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ] else if (widget.icon != null) ...[
                            Icon(widget.icon, size: iconSize, color: effectiveFg),
                            const SizedBox(width: 8),
                          ],
                          Flexible(
                            child: Text(
                              widget.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    color: effectiveFg,
                                    fontSize: fontSize,
                                  ),
                            ),
                          ),
                          if (widget.trailingIcon != null) ...[
                            const SizedBox(width: 10),
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                widget.trailingIcon,
                                size: 15,
                                color: effectiveFg,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
