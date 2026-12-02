import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/namma_theme.dart';
import '../widgets/namma_components.dart';

class NammaSplashScreen extends StatelessWidget {
  const NammaSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      backgroundColor: NammaColors.canvas,
      body: ScreenBackground(
        asset: 'assets/backgrounds/01_splash.png',
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(height: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BrandLogo(height: 150),
                  const SizedBox(height: 14),
                  SectionCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Namma AI',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: NammaColors.textDark,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'உங்கள் கிராமப்புற AI உதவியாளர் • Rural AI Assistant',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: NammaColors.deepEmerald,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    reduceMotion
                        ? 'assets/branding/namma_ai_mascot_transparent.png'
                        : 'assets/branding/loading_handshake.gif',
                    width: 190,
                    height: 190,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 8),
                  SectionCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    borderRadius: 99,
                    child: Text(
                      'Loading...',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: NammaColors.deepEmerald,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
