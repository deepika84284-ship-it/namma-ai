import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/namma_theme.dart';
import '../widgets/namma_components.dart';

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
      backgroundColor: NammaColors.canvas,
      body: ScreenBackground(
        asset: 'assets/backgrounds/02_language.png',
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (Navigator.canPop(context))
                Align(
                  alignment: Alignment.centerLeft,
                  child: SectionCard(
                    padding: EdgeInsets.zero,
                    borderRadius: 99,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: NammaColors.textDark,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              SectionCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(child: BrandLogo(height: 84)),
                    const SizedBox(height: 14),
                    Text(
                      isTa
                          ? 'நம்ம AI-க்கு வரவேற்கிறோம்!'
                          : 'Welcome to Namma AI',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: NammaColors.textDark,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isTa
                          ? 'தொடர உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்'
                          : 'Choose your preferred language to continue',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: NammaColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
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
              const SizedBox(height: 24),
              PrimaryButton(
                label: isTa ? 'தொடரவும் (Continue)' : 'Continue',
                icon: Icons.arrow_forward_rounded,
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  widget.onLanguageSelected(_selected);
                  if (widget.onContinue != null) {
                    widget.onContinue!();
                  } else if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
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

    return SectionCard(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selected = code);
        widget.onLanguageSelected(code);
      },
      borderColor:
          isSelected ? NammaColors.primaryGreen : NammaColors.hairline,
      color: isSelected ? NammaColors.pureWhite : NammaColors.pureWhite,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isSelected
                  ? NammaColors.primaryGreen
                  : NammaColors.lightGreen,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Text(
              badge,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: isSelected ? Colors.white : NammaColors.deepEmerald,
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
                    color: NammaColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: NammaColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            isSelected
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            color:
                isSelected ? NammaColors.primaryGreen : NammaColors.textMuted,
            size: 24,
          ),
        ],
      ),
    );
  }
}
