import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/namma_theme.dart';
import '../widgets/namma_components.dart';

class NammaSplashScreen extends StatelessWidget {
  const NammaSplashScreen({
    super.key,
    this.onContinue,
  });

  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      backgroundColor: NammaColors.canvas,
      body: ScreenBackground(
        asset: 'assets/backgrounds/01_splash.png',
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (onContinue != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: onContinue,
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.88),
                      foregroundColor: NammaColors.deepEmerald,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                        side: const BorderSide(color: NammaColors.hairline),
                      ),
                    ),
                    child: Text(
                      'Skip',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(height: 12),

              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BrandLogo(height: 148),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFECFDF5), Color(0xFFE0F2FE)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: NammaColors.hairline),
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
                    width: 185,
                    height: 185,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 10),
                  if (onContinue != null)
                    PrimaryButton(
                      label: 'Next  →',
                      onPressed: onContinue,
                    )
                  else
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
