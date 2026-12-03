import 'package:flutter/material.dart';
import '../theme/namma_theme.dart';
import '../widgets/namma_components.dart';
import 'package:google_fonts/google_fonts.dart';

class NammaExploreScreen extends StatefulWidget {
  const NammaExploreScreen({
    super.key,
    required this.language,
    required this.onOpenScreen,
  });

  final String language;
  final ValueChanged<String> onOpenScreen;

  @override
  State<NammaExploreScreen> createState() => _NammaExploreScreenState();
}

class _NammaExploreScreenState extends State<NammaExploreScreen> {
  int _selectedIdx = 0;

  @override
  Widget build(BuildContext context) {
    final isTa = widget.language == 'ta';

    final categories = [
      {
        'key': 'chat',
        'label': isTa ? 'AI அரட்டை' : 'AI Chat',
        'icon': Icons.chat_bubble_rounded,
        'color': const Color(0xFF0284C7),
        'bg': const Color(0xFFE0F2FE),
        'title': isTa ? 'AI அரட்டை உதவியாளர்' : 'AI Chat Assistant',
        'desc': isTa
            ? 'விவசாயம், அரசு திட்டங்கள் மற்றும் சுகாதாரம் பற்றி தமிழ் அல்லது ஆங்கிலத்தில் உடனடியாகக் கேளுங்கள்.'
            : 'Ask questions in Tamil or English and get instant bullet-pointed AI guidance with verified sources.',
        'highlights': isTa
            ? ['நெல் சாகுபடி ஆலோசனை', 'தமிழ் ஆடியோ பதில்', 'அரசு போர்டல் ஆதாரங்கள்']
            : ['Paddy & crop guidance', 'Tamil audio playback', 'Verified portal sources'],
      },
      {
        'key': 'voice',
        'label': isTa ? 'குரல் AI' : 'Voice AI',
        'icon': Icons.mic_rounded,
        'color': const Color(0xFF16A34A),
        'bg': const Color(0xFFDCFCE7),
        'title': isTa ? 'தமிழ் குரல் உதவியாளர்' : 'Tamil Voice Assistant',
        'desc': isTa
            ? 'தட்டச்சு செய்யாமல் நேரடியாகத் தமிழில் பேசி உடனடி குரல் பதிலைப் பெறுங்கள்.'
            : 'Tap the pulsing mic and speak naturally in Tamil or English for hands-free AI answers.',
        'highlights': isTa
            ? ['தமிழ் பேச்சு உணர்தல்', 'அலைவரிசை காட்சி', 'உடனடி குரல் பதில்']
            : ['Tamil speech recognition', 'Live audio waveform', 'Voice-to-voice replies'],
      },
      {
        'key': 'agri',
        'label': isTa ? 'விவசாயம்' : 'Agriculture',
        'icon': Icons.eco_rounded,
        'color': const Color(0xFF15803D),
        'bg': const Color(0xFFDCFCE7),
        'title': isTa ? 'விவசாய தகவல் மையம்' : 'Agriculture Info Center',
        'desc': isTa
            ? 'நெல் சாகுபடி, பருவ கால வழிகாட்டி, நீர் மேலாண்மை மற்றும் உர அளவு விவரங்கள்.'
            : 'Complete Rice Cultivation Guide, optimal sowing season (June–July), water depth & fertilizer schedule.',
        'highlights': isTa
            ? ['சிறந்த பருவம்: ஜூன் – ஜூலை', 'நீர்: 5–10 செ.மீ', 'இயற்கை உரம் + யூரியா']
            : ['Season: June – July', 'Water: 5–10 cm', 'Organic + Urea'],
      },
      {
        'key': 'disease',
        'label': isTa ? 'பயிர் நோய்' : 'Disease Scan',
        'icon': Icons.center_focus_strong_rounded,
        'color': const Color(0xFFD97706),
        'bg': const Color(0xFFFEF3C7),
        'title': isTa ? 'பயிர் நோய் கண்டறிதல்' : 'Plant Disease Detection',
        'desc': isTa
            ? 'இலையை ஸ்கேன் செய்து பழுப்பு இலைப்புள்ளி போன்ற நோய்களையும் தடுப்பு முறைகளையும் கண்டறியுங்கள்.'
            : 'AI leaf camera scanner detects Brown Leaf Spot with symptoms, prevention, and fungicide guidance.',
        'highlights': isTa
            ? ['98% துல்லிய ஸ்கேன்', 'அறிகுறிகள் & தடுப்பு', 'உடனடி சிகிச்சை']
            : ['AI laser leaf scan', 'Symptoms & prevention', 'Recommended treatment'],
      },
      {
        'key': 'schemes',
        'label': isTa ? 'அரசு திட்டம்' : 'Gov Schemes',
        'icon': Icons.account_balance_rounded,
        'color': const Color(0xFF0F766E),
        'bg': const Color(0xFFCCFBF1),
        'title': isTa ? 'அரசு நலத்திட்டங்கள்' : 'Government Schemes',
        'desc': isTa
            ? 'PM கisan சம்மான் நிதி (₹6,000/ஆண்டு), ஆயுஷ்மான் பாரத், டிஜிட்டல் இந்தியா திட்ட விவரங்கள்.'
            : 'Explore PM Kisan Samman Nidhi (₹6,000/yr), Ayushman Bharat, Digital India & Startup India.',
        'highlights': isTa
            ? ['PM Kisan ₹6,000/ஆண்டு', 'தகுதி சரிபார்ப்பு', 'ஆயுஷ்மான் பாரத்']
            : ['PM Kisan ₹6,000/year', 'Eligibility checker', 'Ayushman Bharat'],
      },
      {
        'key': 'health',
        'label': isTa ? 'சுகாதாரம்' : 'Healthcare',
        'icon': Icons.favorite_rounded,
        'color': const Color(0xFF15803D),
        'bg': const Color(0xFFDCFCE7),
        'title': isTa ? 'கிராம சுகாதார வழிகாட்டி' : 'Rural Healthcare Guide',
        'desc': isTa
            ? 'தினசரி ஆரோக்கிய குறிப்புகள், சளி-காய்ச்சல் பராமரிப்பு மற்றும் 108 அவசர ஆம்புலன்ஸ் உதவி.'
            : 'Preventive health tips, Common Cold & Fever care guide, and instant 108 Emergency Ambulance alert.',
        'highlights': isTa
            ? ['அவசர உதவி: 108', 'தினசரி ஆரோக்கியம்', 'சளி & காய்ச்சல் பராமரிப்பு']
            : ['Emergency? Call 108', 'Daily health checklist', 'Cold & fever guidance'],
      },
      {
        'key': 'daily',
        'label': isTa ? 'தினசரி சேவை' : 'Daily Services',
        'icon': Icons.calendar_month_rounded,
        'color': const Color(0xFFB45309),
        'bg': const Color(0xFFFFEDD5),
        'title': isTa ? 'தினசரி கிராம சேவைகள்' : 'Daily Village Services',
        'desc': isTa
            ? 'கல்வி, பொது இ-சேவை மையம், முக்கிய கிராம அறிவிப்புகள் மற்றும் 29°C வானிலை தகவல்.'
            : 'Education scholarships, Public e-Sevai services, Grama Sabha notices, and 29°C weather updates.',
        'highlights': isTa
            ? ['கல்வி & உதவித்தொகை', 'இ-சேவை மையம்', 'வானிலை: 29°C']
            : ['Education & e-Sevai', 'Important alerts', 'Weather: 29°C Cloudy'],
      },
      {
        'key': 'offline',
        'label': isTa ? 'ஆஃப்லைன்' : 'Offline Info',
        'icon': Icons.wifi_off_rounded,
        'color': const Color(0xFF15803D),
        'bg': const Color(0xFFDCFCE7),
        'title': isTa ? 'ஆஃப்லைன் தகவல் மையம்' : 'Offline Information Center',
        'desc': isTa
            ? 'இணையம் இல்லாத போதும் சேமிக்கப்பட்ட விவசாயம், திட்டங்கள் மற்றும் சுகாதாரத் தகவல்களைப் படியுங்கள்.'
            : 'Access cached Agriculture, Welfare Schemes, and Health Tips even with zero internet connection.',
        'highlights': isTa
            ? ['இணையம் இன்றி இயங்கும்', 'SQLite உள்ளூர் சேமிப்பு', 'விரைவு அணுகல்']
            : ['Works without internet', 'Local SQLite cache', 'One-tap offline view'],
      },
      {
        'key': 'ocr',
        'label': isTa ? 'ஸ்கேனர்' : 'Doc Scanner',
        'icon': Icons.document_scanner_rounded,
        'color': const Color(0xFF0369A1),
        'bg': const Color(0xFFE0F2FE),
        'title': isTa ? 'ஆவண ஸ்கேனர் (OCR)' : 'Document Scanner (OCR)',
        'desc': isTa
            ? 'பட்டா, சிட்டா, ரேஷன் கார்டு மற்றும் அரசு படிவங்களை கேமரா/PDF மூலம் ஸ்கேன் செய்து AI-இடம் கேளுங்கள்.'
            : 'Scan Patta, Ration Card, or Govt notices via Camera, Gallery, or PDF and ask AI to explain them.',
        'highlights': isTa
            ? ['கேமரா / கேலரி / PDF', 'உரை பிரித்தெடுத்தல்', 'AI-இடம் உடனே கேட்கலாம்']
            : ['Camera / Gallery / PDF', 'Text extraction', 'Ask AI directly'],
      },
      {
        'key': 'nearby',
        'label': isTa ? 'அருகில்' : 'Nearby Map',
        'icon': Icons.location_on_rounded,
        'color': const Color(0xFF0F766E),
        'bg': const Color(0xFFCCFBF1),
        'title': isTa ? 'அருகிலுள்ள சேவைகள்' : 'Nearby Services Map',
        'desc': isTa
            ? 'உங்கள் அருகிலுள்ள வேளாண் கடை (1.2 km), சுகாதார நிலையம் (2.4 km), ரேஷன் கடை (3.1 km).'
            : 'Find your nearest Agri Store (1.2 km), Primary Health Center (2.4 km), and Ration Shop (3.1 km).',
        'highlights': isTa
            ? ['உரக்கடை: 1.2 km', 'சுகாதார நிலையம்: 2.4 km', 'ரேஷன் கடை: 3.1 km']
            : ['Agri Store: 1.2 km', 'Health Center: 2.4 km', 'Ration Shop: 3.1 km'],
      },
      {
        'key': 'saved',
        'label': isTa ? 'சேமித்தவை' : 'Saved Info',
        'icon': Icons.bookmark_rounded,
        'color': const Color(0xFF15803D),
        'bg': const Color(0xFFDCFCE7),
        'title': isTa ? 'சேமிக்கப்பட்ட தகவல்கள்' : 'Saved Information',
        'desc': isTa
            ? 'விவசாயம், அரசு திட்டங்கள் மற்றும் சுகாதாரப் பிரிவுகளின் கீழ் நீங்கள் சேமித்த குறிப்புகள்.'
            : 'Filter your saved farming tips, PM Kisan scheme details, and health notes by category.',
        'highlights': isTa
            ? ['All / Agriculture / Schemes', 'தேதியுடன் சேமிப்பு', 'ஆஃப்லைன் பார்வை']
            : ['All / Agriculture / Schemes', 'Timestamped bookmarks', 'Offline accessible'],
      },
      {
        'key': 'notifications',
        'label': isTa ? 'அறிவிப்பு' : 'Alerts',
        'icon': Icons.notifications_rounded,
        'color': const Color(0xFFCA8A04),
        'bg': const Color(0xFFFEF9C3),
        'title': isTa ? 'அறிவிப்புகள் & எச்சரிக்கை' : 'Notifications & Alerts',
        'desc': isTa
            ? 'புதிய திட்ட அறிவிப்புகள், கனமழை வானிலை எச்சரிக்கை மற்றும் AI பதில் அறிவிப்புகள்.'
            : 'Stay updated with New Scheme Updates, Heavy Rain Weather Alerts, and AI response notices.',
        'highlights': isTa
            ? ['புதிய திட்ட அறிவிப்பு', 'கனமழை எச்சரிக்கை', 'படித்ததாகக் குறிக்கலாம்']
            : ['New Scheme Update', 'Heavy Rain Alert', 'Mark All as Read'],
      },
      {
        'key': 'history',
        'label': isTa ? 'வரலாறு' : 'History',
        'icon': Icons.history_rounded,
        'color': const Color(0xFF0D9488),
        'bg': const Color(0xFFCCFBF1),
        'title': isTa ? 'அரட்டை வரலாறு' : 'Chat History',
        'desc': isTa
            ? 'முந்தைய கேள்விகளைத் தேடவும், மீண்டும் பார்க்கவும் அல்லது வரலாற்றை அழிக்கவும்.'
            : 'Search past conversations by keyword, review previous AI answers, or clear history.',
        'highlights': isTa
            ? ['நேரடி தேடல்', 'பிரிவு குறிச்சொற்கள்', 'வரலாற்றை அழிக்கலாம்']
            : ['Instant search', 'Category tags', 'Delete or Clear All'],
      },
      {
        'key': 'profile',
        'label': isTa ? 'சுயவிவரம்' : 'Profile',
        'icon': Icons.person_rounded,
        'color': const Color(0xFF0F2419),
        'bg': const Color(0xFFE2E8F0),
        'title': isTa ? 'பயனர் சுயவிவரம்' : 'User Profile (M Deepika)',
        'desc': isTa
            ? 'உங்கள் கணக்கு விவரங்கள், மொழி அமைப்புகள், சேமித்தவை மற்றும் உதவி எண்கள்.'
            : 'Manage M Deepika account, switch Tamil/English language, view saved info, or sign out.',
        'highlights': isTa
            ? ['M Deepika (deepika@gmail.com)', 'தமிழ் / English மாற்றம்', 'உதவி & ஆதரவு']
            : ['M Deepika account', 'Language settings', 'Help & Support'],
      },
    ];

    final current = categories[_selectedIdx];

    return Scaffold(
      backgroundColor: NammaColors.canvas,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFDCFCE7), Color(0xFFE0F2FE)],
            ),
          ),
        ),
        title: Text(
          isTa ? 'அனைத்து பிரிவுகள் (Explore)' : 'Explore Services',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: NammaColors.textDark,
          ),
        ),
      ),
      body: ScreenBackground(
        asset: 'assets/backgrounds/14_explore.png',
        useSafeArea: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Horizontal Scrollable Category Row at Top
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.90),
                border: const Border(
                  bottom: BorderSide(color: NammaColors.hairline),
                ),
              ),
              child: SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final item = categories[idx];
                    final isSelected = idx == _selectedIdx;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedIdx = idx),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? const LinearGradient(
                                  colors: [
                                    NammaColors.primaryGreen,
                                    NammaColors.deepEmerald,
                                  ],
                                )
                              : null,
                          color: isSelected ? null : NammaColors.canvas,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: isSelected
                                ? NammaColors.primaryGreen
                                : NammaColors.hairline,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              item['icon'] as IconData,
                              size: 18,
                              color: isSelected
                                  ? Colors.white
                                  : (item['color'] as Color),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              item['label'] as String,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : NammaColors.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Selected Module Detail View Below
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Colors.white, current['bg'] as Color],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: NammaColors.hairline),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: NammaColors.hairline),
                            ),
                            child: Icon(
                              current['icon'] as IconData,
                              color: current['color'] as Color,
                              size: 26,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            current['title'] as String,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: NammaColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            current['desc'] as String,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: NammaColors.textMuted,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SectionCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            isTa ? 'முக்கிய சிறப்பம்சங்கள்' : 'Key Features',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: NammaColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...(current['highlights'] as List<String>).map(
                            (h) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: NammaColors.canvas,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: NammaColors.hairline),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: NammaColors.primaryGreen,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      h,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: NammaColors.textDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          PrimaryButton(
                            label: isTa
                                ? 'முழுத் திரையில் திற →'
                                : 'Open Full Screen →',
                            onPressed: () =>
                                widget.onOpenScreen(current['key'] as String),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
