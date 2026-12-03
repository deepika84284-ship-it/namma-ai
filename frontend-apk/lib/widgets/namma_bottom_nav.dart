import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/namma_theme.dart';

/// Notched floating bottom navigation bar matching the uploaded design:
/// - White rounded pill bar with smooth center concave notch
/// - Center circular emerald button (#16834A)
/// - 4 side destinations (Home, Explore, History, Profile) with green active icon + dot indicator
class NammaFloatingBottomNav extends StatelessWidget {
  const NammaFloatingBottomNav({
    super.key,
    required this.currentIndex,
    required this.language,
    required this.onTap,
    this.onCenterTap,
  });

  final int currentIndex;
  final String language;
  final ValueChanged<int> onTap;
  final VoidCallback? onCenterTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 86,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          // Notched white floating bar
          PhysicalShape(
            clipper: const _CenterNotchPillClipper(),
            color: NammaColors.pureWhite,
            elevation: 6,
            shadowColor: Colors.black.withValues(alpha: 0.14),
            child: SizedBox(
              height: 66,
              width: double.infinity,
              child: CustomPaint(
                painter: _NotchBorderPainter(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      _NavTabItem(
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home_rounded,
                        label: 'Home',
                        selected: currentIndex == 0,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onTap(0);
                        },
                      ),
                      _NavTabItem(
                        icon: Icons.explore_outlined,
                        activeIcon: Icons.explore_rounded,
                        label: 'Explore',
                        selected: currentIndex == 1,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onTap(1);
                        },
                      ),
                      const SizedBox(width: 72), // Space for center notch button
                      _NavTabItem(
                        icon: Icons.history_rounded,
                        activeIcon: Icons.history_rounded,
                        label: 'History',
                        selected: currentIndex == 2,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onTap(2);
                        },
                      ),
                      _NavTabItem(
                        icon: Icons.person_outline_rounded,
                        activeIcon: Icons.person_rounded,
                        label: 'Profile',
                        selected: currentIndex == 3,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onTap(3);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Center raised emerald circle button
          Positioned(
            top: 0,
            child: Semantics(
              button: true,
              label: 'Namma AI Assistant',
              child: Material(
                color: NammaColors.primaryGreen,
                shape: const CircleBorder(),
                elevation: 4,
                shadowColor: NammaColors.deepEmerald.withValues(alpha: 0.3),
                child: InkWell(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    if (onCenterTap != null) {
                      onCenterTap!();
                    } else {
                      onTap(0);
                    }
                  },
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 56,
                    height: 56,
                    child: Icon(
                      Icons.spa_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? activeIcon : icon,
                size: 24,
                color: selected
                    ? NammaColors.primaryGreen
                    : const Color(0xFFB6C2BA),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected
                      ? NammaColors.primaryGreen
                      : const Color(0xFF94A39B),
                ),
              ),
              const SizedBox(height: 3),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: selected ? 6 : 0,
                height: 6,
                decoration: const BoxDecoration(
                  color: NammaColors.primaryGreen,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenterNotchPillClipper extends CustomClipper<Path> {
  const _CenterNotchPillClipper();

  @override
  Path getClip(Size size) => _buildNotchPath(size);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _NotchBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = NammaColors.hairline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawPath(_buildNotchPath(size), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Path _buildNotchPath(Size size) {
  final w = size.width;
  final h = size.height;
  final r = h / 2;
  final cx = w / 2;
  const notchRadius = 35.0;
  const notchDepth = 30.0;

  final path = Path()
    ..moveTo(r, 0)
    ..lineTo(cx - notchRadius - 14, 0)
    ..cubicTo(
      cx - notchRadius + 2,
      0,
      cx - notchRadius + 6,
      notchDepth,
      cx,
      notchDepth,
    )
    ..cubicTo(
      cx + notchRadius - 6,
      notchDepth,
      cx + notchRadius - 2,
      0,
      cx + notchRadius + 14,
      0,
    )
    ..lineTo(w - r, 0)
    ..arcToPoint(Offset(w - r, h), radius: Radius.circular(r))
    ..lineTo(r, h)
    ..arcToPoint(Offset(r, 0), radius: Radius.circular(r))
    ..close();

  return path;
}
