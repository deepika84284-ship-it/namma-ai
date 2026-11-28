import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF8AD8FF), Color(0xFFE1F3FF), Color(0xFFF8FFFB)],
            stops: [0.0, 0.42, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              if (Navigator.canPop(context))
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Color(0xFF0F2419)),
                    onPressed: () => Navigator.pop(context),
                  ),
                )
              else
                const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Text(
                      'Welcome to\nNamma AI',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F2419),
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Choose your language',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: const Color(0xFF557061),
                      ),
                    ),
                    const SizedBox(height: 26),
                    Row(
                      children: [
                        Expanded(
                          child: _buildLangCard(
                            code: 'ta',
                            badge: 'அ',
                            title: 'தமிழ்',
                            subtitle: '(Tamil)',
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _buildLangCard(
                            code: 'en',
                            badge: 'EN',
                            title: 'English',
                            subtitle: '(English)',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                child: Image.asset(
                  'assets/images/rural-village.png',
                  height: 145,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Container(
                color: const Color(0xFF15803D),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onLanguageSelected(_selected);
                      if (widget.onContinue != null) {
                        widget.onContinue!();
                      } else if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      _selected == 'ta'
                          ? 'தொடரவும் (Continue) →'
                          : 'Continue →',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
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

  Widget _buildLangCard({
    required String code,
    required String badge,
    required String title,
    required String subtitle,
  }) {
    final isSelected = _selected == code;
    return GestureDetector(
      onTap: () {
        setState(() => _selected = code);
        widget.onLanguageSelected(code);
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFF0FDF4) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF16A34A)
                    : const Color(0xFFD7EDE0),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                Text(
                  badge,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: code == 'ta'
                        ? const Color(0xFF15803D)
                        : const Color(0xFF0284C7),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F2419),
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: const Color(0xFF859E8F),
                  ),
                ),
              ],
            ),
          ),
          if (isSelected)
            Positioned(
              top: -8,
              right: -8,
              child: Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Color(0xFF16A34A),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    color: Colors.white, size: 15),
              ),
            ),
        ],
      ),
    );
  }
}
