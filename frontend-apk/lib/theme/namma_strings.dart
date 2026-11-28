import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'namma_theme.dart';

class NammaStrings {
  final String lang;
  const NammaStrings(this.lang);

  bool get isTa => lang == 'ta';

  String get appSubtitle =>
      isTa ? 'உங்கள் ஊருக்கு உங்கள் AI நண்பன்' : 'Your Rural Tamil AI Companion';
  String get welcomeTitle =>
      isTa ? 'கிராமப்புற சேவைகள் உங்கள் குரலில்' : 'Rural Services in Your Voice';
  String get welcomeSub => isTa
      ? 'விவசாய ஆலோசனை, அரசு திட்டங்கள் & அவசர உதவிகள் உடனுக்குடன்'
      : 'Crop care, govt schemes & emergency help — online and offline';
  String get continueGoogle =>
      isTa ? 'Google மூலம் தொடரவும்' : 'Continue with Google';
  String get continueOffline =>
      isTa ? 'கணக்கின்றி தொடரவும் (Offline)' : 'Continue Offline / Guest';

  // Bottom Nav (5 tabs)
  String get navHome => isTa ? 'முகப்பு' : 'Home';
  String get navVoice => isTa ? 'குரல் AI' : 'Voice AI';
  String get navSchemes => isTa ? 'திட்டங்கள்' : 'Schemes';
  String get navHelplines => isTa ? 'உதவி' : 'Helplines';
  String get navProfile => isTa ? 'சுயவிவரம்' : 'Profile';

  // Home
  String get searchHint =>
      isTa ? 'பயிர், திட்டம் அல்லது வானிலை கேளுங்கள்...' : 'Ask about crops, schemes, or weather...';
  String get tapToSpeak =>
      isTa ? 'தட்டிப் பேசவும்' : 'Tap to Speak';
  String get voiceOrbSub =>
      isTa ? 'தமிழ் & ஆங்கிலம் குரல் உதவி' : 'Tamil & English Voice AI';
  String get agriTitle => isTa ? 'விவசாயம்' : 'Agriculture';
  String get schemesTitle => isTa ? 'அரசுத் திட்டங்கள்' : 'Govt Schemes';
  String get emergencyTitle => isTa ? 'அவசர உதவி' : 'Emergency Helplines';
  String get dailyTitle => isTa ? 'தினசரி சேவைகள்' : 'Daily Services';

  // Voice Screen
  String get tapMic => isTa ? 'பேச மைக்கைத் தட்டவும்' : 'Tap Mic to Speak';
  String get listeningNow =>
      isTa ? 'கேட்டுக்கொண்டிருக்கிறேன்... (அனுப்ப தட்டவும்)' : 'Listening... (Tap to send)';
  String get voiceSub => isTa ? 'தமிழ் & ஆங்கிலம் குரல் உதவி' : 'Tamil & English Voice Ready';
  String get voiceHint =>
      isTa ? 'தமிழில் அல்லது English-ல் கேளுங்கள்...' : 'Type in Tamil or English...';
  String get listenBtn => isTa ? 'கேட்க' : 'Listen';

  // Schemes
  String get tabAgri => isTa ? 'விவசாயம்' : 'Agriculture';
  String get tabSchemes => isTa ? 'அரசுத் திட்டங்கள்' : 'Govt Schemes';
  String get searchSchemes =>
      isTa ? 'திட்டங்களைத் தேடுங்கள் (PM-KISAN)...' : 'Search schemes (PM-KISAN)...';
}

class LanguageTogglePill extends StatelessWidget {
  const LanguageTogglePill({
    super.key,
    required this.language,
    required this.onChanged,
    this.glass = false,
  });

  final String language;
  final ValueChanged<String> onChanged;
  final bool glass;

  @override
  Widget build(BuildContext context) {
    final isTa = language == 'ta';
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: glass
            ? Colors.white.withValues(alpha: 0.86)
            : NammaColors.mintBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: NammaColors.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LangChip(label: 'தமிழ்', active: isTa, onTap: () => onChanged('ta')),
          _LangChip(label: 'EN', active: !isTa, onTap: () => onChanged('en')),
        ],
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: active ? NammaColors.deepEmerald : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : NammaColors.deepEmerald,
          ),
        ),
      ),
    );
  }
}
