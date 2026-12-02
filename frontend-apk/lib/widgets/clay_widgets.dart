import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/namma_theme.dart';

/// Soft 3D Claymorphic Card with smooth press-down touch physics and optional haptic feedback.
class ClayCard extends StatefulWidget {
  const ClayCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 24,
    this.color = const Color(0xFFFFFFFF),
    this.gradient,
    this.shadowColor = const Color(0xFF0F5132),
    this.borderColor,
    this.enableHaptics = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color color;
  final Gradient? gradient;
  final Color shadowColor;
  final Color? borderColor;
  final bool enableHaptics;

  @override
  State<ClayCard> createState() => _ClayCardState();
}

class _ClayCardState extends State<ClayCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null) return;
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.borderRadius);
    final innerBorder = widget.borderColor ?? Colors.white.withValues(alpha: 0.85);

    Widget card = AnimatedScale(
      scale: _pressed ? 0.965 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        margin: widget.margin,
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.gradient == null ? widget.color : null,
          gradient: widget.gradient,
          borderRadius: radius,
          border: Border.all(color: innerBorder, width: 1.8),
          boxShadow: _pressed
              ? [
                  BoxShadow(
                    color: widget.shadowColor.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [
                  BoxShadow(
                    color: widget.shadowColor.withValues(alpha: 0.14),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                  BoxShadow(
                    color: widget.shadowColor.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 3),
                  ),
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.95),
                    blurRadius: 8,
                    offset: const Offset(-4, -4),
                  ),
                ],
        ),
        child: widget.child,
      ),
    );

    if (widget.onTap == null) return card;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: () {
        if (widget.enableHaptics) HapticFeedback.lightImpact();
        widget.onTap?.call();
      },
      child: card,
    );
  }
}

/// 3D Tactile Clay Button with raised bottom lip and smooth press animation.
class ClayButton extends StatefulWidget {
  const ClayButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.color = NammaColors.primaryGreen,
    this.lipColor = const Color(0xFF0B5328),
    this.borderRadius = 18,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    this.disabled = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Color color;
  final Color lipColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final bool disabled;

  @override
  State<ClayButton> createState() => _ClayButtonState();
}

class _ClayButtonState extends State<ClayButton> {
  bool _pressed = false;

  bool get _isEnabled => !widget.disabled && widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.borderRadius);

    return GestureDetector(
      onTapDown: (_) {
        if (_isEnabled) setState(() => _pressed = true);
      },
      onTapUp: (_) {
        if (_pressed) setState(() => _pressed = false);
      },
      onTapCancel: () {
        if (_pressed) setState(() => _pressed = false);
      },
      onTap: _isEnabled
          ? () {
              HapticFeedback.mediumImpact();
              widget.onPressed?.call();
            }
          : null,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: widget.padding,
          transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _isEnabled
                  ? [
                      widget.color,
                      Color.lerp(widget.color, widget.lipColor, 0.25)!,
                    ]
                  : [Colors.grey.shade400, Colors.grey.shade500],
            ),
            borderRadius: radius,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 1.5,
            ),
            boxShadow: _pressed || !_isEnabled
                ? [
                    BoxShadow(
                      color: widget.lipColor.withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: widget.lipColor,
                      blurRadius: 0,
                      offset: const Offset(0, 4),
                    ),
                    BoxShadow(
                      color: widget.color.withValues(alpha: 0.32),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
          ),
          child: Center(child: widget.child),
        ),
      ),
    );
  }
}

/// Puffed 3D Clay Icon Badge.
class ClayIconBadge extends StatelessWidget {
  const ClayIconBadge({
    super.key,
    required this.icon,
    this.size = 48,
    this.iconSize = 24,
    this.bgColor = const Color(0xFFDCFCE7),
    this.iconColor = const Color(0xFF15803D),
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final Color bgColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.9),
            bgColor,
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(color: Colors.white, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: iconColor.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(icon, color: iconColor, size: iconSize),
    );
  }
}

/// Full 9:16 portrait agricultural background with soft frosted overlay for UI inputs & cards.
class ClayAgriBackdrop extends StatelessWidget {
  const ClayAgriBackdrop({
    super.key,
    required this.child,
    this.assetPath = 'assets/ui_pack/agri_bg_clay.png',
    this.imageOpacity = 0.52,
  });

  final Widget child;
  final String assetPath;
  final double imageOpacity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            assetPath,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (_, __, ___) => Container(
              color: const Color(0xFFF3FBF6),
            ),
          ),
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFFEAF7FF).withValues(alpha: 1.0 - imageOpacity),
                  const Color(0xFFF4FBF7).withValues(alpha: 0.72),
                  const Color(0xFFFFFFFF).withValues(alpha: 0.86),
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}
