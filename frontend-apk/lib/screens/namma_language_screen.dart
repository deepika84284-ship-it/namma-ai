import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/namma_background.dart';

class NammaLanguageScreen extends StatefulWidget {
  const NammaLanguageScreen({
    super.key,
    required this.currentLanguage,
    required this.onLanguageSelected,
    this.onContinue,
  });

  final String currentLanguage;
  final ValueChanged<String> onLanguageSelected;
  final VoidCallback? onContinue;

  @override
  State<NammaLanguageScreen> createState() => _NammaLanguageScreenState();
}

class _NammaLanguageScreenState extends State<NammaLanguageScreen> {
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.currentLanguage;
  }

  @override
  Widget build(BuildContext context) {
    final isTa = _selected == 'ta';

    return Scaffold(
      body: NammaBackground(
        asset: 'assets/backgrounds/02_language.png',
        scrimOpacity: 0.0,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (Navigator.canPop(context))
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFE2EAE4)),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Color(0xFF122318),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
              const SizedBox(height: 12),

              // Stylish Welcome Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE2EAE4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7F5E9),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Image.asset(
                            'assets/branding/namma_ai_mascot_transparent.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7F5E9),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            isTa ? 'நம்ம AI' : 'NAMMA AI',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: const Color(0xFF0F5132),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isTa ? 'நம்ம AI-க்கு வரவேற்கிறோம்!' : 'Welcome to Namma AI',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF122318),
                        letterSpacing: -0.4,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isTa
                          ? 'தொடர உங்கள் விருப்பமான மொழியைத் தேர்ந்தெடுக்கவும்'
                          : 'Choose your preferred language to get started',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF53695A),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Column-based Modern Language Cards
              _buildLangCard(
                code: 'ta',
                badge: 'அ',
                title: 'தமிழ்',
                subtitle: 'Tamil • குரல் மற்றும் உரை உதவி',
              ),
              const SizedBox(height: 12),
              _buildLangCard(
                code: 'en',
                badge: 'EN',
                title: 'English',
                subtitle: 'English • Voice & Smart Assistant',
              ),

              const Spacer(),

              // Modern Primary Continue Button
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    widget.onLanguageSelected(_selected);
                    if (widget.onContinue != null) {
                      widget.onContinue!();
                    } else if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16834A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isTa ? 'தொடரவும் (Continue)' : 'Continue',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLangCard({
    required String code,
    required String badge,
    required String title,
    required String subtitle,
  }) {
    final isSelected = _selected == code;

    return Material(
      color: isSelected
          ? Colors.white
          : Colors.white.withValues(alpha: 0.90),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _selected = code);
          widget.onLanguageSelected(code);
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF16834A)
                  : const Color(0xFFE2EAE4),
              width: isSelected ? 2.2 : 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF16834A)
                      : const Color(0xFFE7F5E9),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  badge,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? Colors.white : const Color(0xFF0F5132),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF122318),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF53695A),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: isSelected
                    ? const Color(0xFF16834A)
                    : const Color(0xFF94A3B8),
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
