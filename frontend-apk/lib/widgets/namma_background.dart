import 'package:flutter/material.dart';

/// Full-bleed portrait background artwork with optional soft mint scrim for 4.5:1 contrast.
class NammaBackground extends StatelessWidget {
  const NammaBackground({
    super.key,
    required this.asset,
    required this.child,
    this.scrimOpacity = 0.0,
  });

  final String asset;
  final Widget child;
  final double scrimOpacity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          child: Image.asset(
            asset,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (_, __, ___) => Container(
              color: const Color(0xFFF7FAF5),
            ),
          ),
        ),
        if (scrimOpacity > 0)
          ExcludeSemantics(
            child: Container(
              color: const Color(0xFFF7FAF5).withValues(alpha: scrimOpacity),
            ),
          ),
        SafeArea(child: child),
      ],
    );
  }
}

/// Accessible handshake loading indicator using the generated looping GIF
/// (falls back to static mascot when reduced motion is enabled).
class NammaLoading extends StatelessWidget {
  const NammaLoading({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Image.asset(
              MediaQuery.of(context).disableAnimations
                  ? 'assets/branding/namma_ai_mascot_transparent.png'
                  : 'assets/animations/namma_ai_handshake_loading.gif',
              width: 160,
              height: 160,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 12),
          ExcludeSemantics(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF122318),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
