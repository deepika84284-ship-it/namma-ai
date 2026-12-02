import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/namma_theme.dart';

/// Animated floating bottom navigation bar per README Section 5:
/// - Four destinations: Home, Explore, History, Profile
/// - White floating bar with thin 1px border, no glow
/// - Selected icon sits inside a 48dp circular mint fill (#E7F5E9) with 2dp emerald ring (#16834A)
/// - Moves horizontally with 260ms easeInOutCubic (disabled when reduced motion is enabled)
class NammaFloatingBottomNav extends StatelessWidget {
  const NammaFloatingBottomNav({
    super.key,
    required this.currentIndex,
    required this.language,
    required this.onTap,
  });

  final int currentIndex;
  final String language;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final isTa = language == 'ta';
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 260);

    final items = [
      (Icons.home_rounded, isTa ? 'முகப்பு' : 'Home'),
      (Icons.explore_rounded, isTa ? 'பிரிவுகள்' : 'Explore'),
      (Icons.history_rounded, isTa ? 'வரலாறு' : 'History'),
      (Icons.person_rounded, isTa ? 'சுயவிவரம்' : 'Profile'),
    ];

    return Container(
      height: 76,
      decoration: BoxDecoration(
        color: NammaColors.pureWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: NammaColors.hairline, width: 1),
        boxShadow: NammaShadows.floating,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotWidth = constraints.maxWidth / items.length;
          const ringSize = 48.0;
          final ringLeft =
              (currentIndex * slotWidth) + (slotWidth - ringSize) / 2;

          return Stack(
            children: [
              AnimatedPositioned(
                duration: duration,
                curve: Curves.easeInOutCubic,
                left: ringLeft,
                top: 6,
                child: ExcludeSemantics(
                  child: Container(
                    width: ringSize,
                    height: ringSize,
                    decoration: BoxDecoration(
                      color: NammaColors.lightGreen,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: NammaColors.primaryGreen,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                children: List.generate(items.length, (i) {
                  final selected = i == currentIndex;
                  final item = items[i];
                  return Expanded(
                    child: Semantics(
                      selected: selected,
                      button: true,
                      label: item.$2,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onTap(i);
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: 40,
                                child: Center(
                                  child: AnimatedScale(
                                    scale: selected && !reduceMotion ? 1.06 : 1.0,
                                    duration: duration,
                                    curve: Curves.easeInOutCubic,
                                    child: Icon(
                                      item.$1,
                                      size: 24,
                                      color: selected
                                          ? NammaColors.primaryGreen
                                          : NammaColors.textMuted,
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                item.$2,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: selected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: selected
                                      ? NammaColors.deepEmerald
                                      : NammaColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}
