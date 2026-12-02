import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/namma_theme.dart';
import '../widgets/namma_components.dart';

class NammaSplashScreen extends StatelessWidget {
  const NammaSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NammaColors.canvas,
      body: ScreenBackground(
        asset: 'assets/backgrounds/01_splash.png',
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(height: 16),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BrandLogo(height: 144),
                  const SizedBox(height: 18),
                  SectionCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 14,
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
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: NammaColors.deepEmerald,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SectionCard(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: LoadingState(
                  label: 'தொடங்குகிறது... (Starting Namma AI...)',
                  compact: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
