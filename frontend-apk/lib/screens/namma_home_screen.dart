import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NammaHomeScreen extends StatefulWidget {
  const NammaHomeScreen({
    super.key,
    required this.language,
    required this.isOnline,
    required this.data,
    required this.onLanguageChanged,
    required this.onQuickAsk,
    required this.onOpenVoice,
    required this.onOpenAgri,
    required this.onOpenSchemes,
    required this.onOpenHelplines,
    required this.onOpenProfile,
    this.onOpenChat,
    this.onOpenOcr,
    this.onOpenHealth,
    this.onOpenDailyServices,
    this.onOpenOfflineCenter,
    this.onOpenHistory,
    this.onOpenSaved,
    this.onOpenNotifications,
    this.onOpenAnalytics,
    this.onOpenLocation,
    this.onOpenDisease,
    this.onOpenDrawer,
  });

  final String language;
  final bool isOnline;
  final Map<String, dynamic> data;
  final ValueChanged<String> onLanguageChanged;
  final ValueChanged<String> onQuickAsk;
  final VoidCallback onOpenVoice;
  final VoidCallback onOpenAgri;
  final VoidCallback onOpenSchemes;
  final VoidCallback onOpenHelplines;
  final VoidCallback onOpenProfile;
  final VoidCallback? onOpenChat;
  final VoidCallback? onOpenOcr;
  final VoidCallback? onOpenHealth;
  final VoidCallback? onOpenDailyServices;
  final VoidCallback? onOpenOfflineCenter;
  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenSaved;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenAnalytics;
  final VoidCallback? onOpenLocation;
  final VoidCallback? onOpenDisease;
  final VoidCallback? onOpenDrawer;

  @override
  State<NammaHomeScreen> createState() => _NammaHomeScreenState();
}

class _NammaHomeScreenState extends State<NammaHomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTa = widget.language == 'ta';
    final user = widget.data['user'] as Map<String, dynamic>? ?? {};
    final displayName = user['name'] ?? (isTa ? 'தீபிகா' : 'Deepika');

    final List<Map<String, dynamic>> allSearchItems = [
      {
        'title': isTa ? 'AI அரட்டை (AI Chat)' : 'AI Chat Assistant',
        'keywords': 'ai chat tamil english question ask அரட்டை',
        'icon': Icons.chat_bubble_rounded,
        'color': const Color(0xFF0284C7),
        'bg': const Color(0xFFE0F2FE),
        'action': widget.onOpenChat,
      },
      {
        'title': isTa ? 'குரல் உதவி (Voice Assistant)' : 'Voice Assistant',
        'keywords': 'voice mic speak tamil audio குரல் மைக்',
        'icon': Icons.mic_rounded,
        'color': const Color(0xFF16A34A),
        'bg': const Color(0xFFDCFCE7),
        'action': widget.onOpenVoice,
      },
      {
        'title': isTa ? 'நெல் சாகுபடி & விவசாய தகவல்' : 'Paddy & Agriculture Info',
        'keywords': 'paddy rice agriculture crop fertilizer நெல் விவசாயம் உரம்',
        'icon': Icons.eco_rounded,
        'color': const Color(0xFF15803D),
        'bg': const Color(0xFFDCFCE7),
        'action': widget.onOpenAgri,
      },
      {
        'title': isTa ? 'பயிர் நோய் கண்டறிதல் (Leaf Scan)' : 'Plant Disease Detection',
        'keywords': 'disease leaf brown spot scan crop பயிர் நோய் இலை',
        'icon': Icons.center_focus_strong_rounded,
        'color': const Color(0xFFD97706),
        'bg': const Color(0xFFFEF3C7),
        'action': widget.onOpenDisease,
      },
      {
        'title': isTa ? 'PM Kisan & அரசு திட்டங்கள்' : 'PM Kisan & Gov Schemes',
        'keywords': 'pm kisan scheme govt subsidy ayushman திட்டம் மானியம்',
        'icon': Icons.account_balance_rounded,
        'color': const Color(0xFF4338CA),
        'bg': const Color(0xFFE0E7FF),
        'action': widget.onOpenSchemes,
      },
      {
        'title': isTa ? 'சுகாதாரம் & 108 அவசர உதவி' : 'Healthcare & 108 Emergency',
        'keywords': 'health medical 108 cold fever hospital சுகாதாரம் மருத்துவம்',
        'icon': Icons.favorite_rounded,
        'color': const Color(0xFFEF4444),
        'bg': const Color(0xFFFEE2E2),
        'action': widget.onOpenHealth,
      },
      {
        'title': isTa ? 'தினசரி சேவைகள் & வானிலை 29°C' : 'Daily Services & Weather 29°C',
        'keywords': 'daily weather education esevai bus வானிலை கல்வி',
        'icon': Icons.calendar_month_rounded,
        'color': const Color(0xFFB45309),
        'bg': const Color(0xFFFFEDD5),
        'action': widget.onOpenDailyServices,
      },
      {
        'title': isTa ? 'ஆவண ஸ்கேனர் (Document OCR)' : 'Document Scanner (Patta/PDF)',
        'keywords': 'scan document patta pdf camera ocr ஸ்கேனர் பட்டா',
        'icon': Icons.document_scanner_rounded,
        'color': const Color(0xFF0369A1),
        'bg': const Color(0xFFE0F2FE),
        'action': widget.onOpenOcr,
      },
      {
        'title': isTa ? 'அருகிலுள்ள சேவைகள் (Map)' : 'Nearby Services Map',
        'keywords': 'nearby map agri store ration health center அருகில் ரேஷன்',
        'icon': Icons.location_on_rounded,
        'color': const Color(0xFFDC2626),
        'bg': const Color(0xFFFEE2E2),
        'action': widget.onOpenLocation,
      },
      {
        'title': isTa ? 'ஆஃப்லைன் தகவல்கள் (Offline Data)' : 'Offline Data Center',
        'keywords': 'offline saved cache internet ஆஃப்லைன்',
        'icon': Icons.wifi_off_rounded,
        'color': const Color(0xFF15803D),
        'bg': const Color(0xFFDCFCE7),
        'action': widget.onOpenOfflineCenter,
      },
      {
        'title': isTa ? 'சேமிக்கப்பட்ட தகவல்கள் (Saved)' : 'Saved Information',
        'keywords': 'saved bookmark organic farming சேமிக்கப்பட்ட',
        'icon': Icons.bookmark_rounded,
        'color': const Color(0xFF4338CA),
        'bg': const Color(0xFFE0E7FF),
        'action': widget.onOpenSaved,
      },
    ];

    final filteredResults = _searchQuery.trim().isEmpty
        ? <Map<String, dynamic>>[]
        : allSearchItems.where((item) {
            final q = _searchQuery.toLowerCase();
            return item['title'].toString().toLowerCase().contains(q) ||
                item['keywords'].toString().toLowerCase().contains(q);
          }).toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF0F9FF), Color(0xFFF9FFFB), Color(0xFFFFFFFF)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Top App Bar: Menu Icon (☰) + Greeting + Notification Bell
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.onOpenDrawer != null) ...[
                      GestureDetector(
                        onTap: widget.onOpenDrawer,
                        child: Container(
                          width: 42,
                          height: 42,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: const Color(0xFFE4F1E9)),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF16A34A)
                                    .withValues(alpha: 0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.menu_rounded,
                            color: Color(0xFF15803D),
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isTa
                                ? 'வணக்கம் $displayName 👋'
                                : 'Hello $displayName 👋',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F2419),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            isTa
                                ? 'திறமையான கிராமப்புற வாழ்க்கையை உருவாக்குவோம்!'
                                : "Let's build a smarter rural life!",
                            maxLines: 2,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              color: const Color(0xFF557061),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: widget.onOpenNotifications,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: const Color(0xFFE4F1E9)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF16A34A)
                                  .withValues(alpha: 0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.notifications_none_rounded,
                              color: Color(0xFF15803D),
                              size: 22,
                            ),
                            Positioned(
                              right: 9,
                              top: 9,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEF4444),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // 2. Real Working Interactive Search Bar (TextField)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: const Color(0xFFCCEAD7),
                      width: 1.3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF16A34A).withValues(alpha: 0.08),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        color: Color(0xFF16A34A),
                        size: 21,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (val) =>
                              setState(() => _searchQuery = val),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0F2419),
                          ),
                          decoration: InputDecoration(
                            hintText: isTa
                                ? 'தேடுங்கள்: நெல், PM Kisan, சுகாதாரம், ஸ்கேனர்...'
                                : 'Search: Paddy, PM Kisan, Health, Scanner...',
                            hintStyle: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: const Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                      if (_searchQuery.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.close_rounded,
                              size: 18, color: Color(0xFF64748B)),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      else
                        GestureDetector(
                          onTap: widget.onOpenVoice,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: Color(0xFF16A34A),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.mic_rounded,
                              color: Colors.white,
                              size: 17,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Live Search Results Dropdown
                if (_searchQuery.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFCCEAD7)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: filteredResults.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text(
                                  isTa
                                      ? '"$_searchQuery" பற்றி AI-இடம் கேட்கலாமா?'
                                      : 'Ask Namma AI about "$_searchQuery"?',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF0F2419),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ElevatedButton(
                                  onPressed: () =>
                                      widget.onQuickAsk(_searchQuery),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF16A34A),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(isTa ? 'AI-இடம் கேள்' : 'Ask AI'),
                                ),
                              ],
                            ),
                          )
                        : Column(
                            children: filteredResults.map((item) {
                              return ListTile(
                                leading: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: item['bg'] as Color,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    item['icon'] as IconData,
                                    color: item['color'] as Color,
                                    size: 19,
                                  ),
                                ),
                                title: Text(
                                  item['title'] as String,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF0F2419),
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 14,
                                  color: Color(0xFF15803D),
                                ),
                                onTap: () {
                                  final fn = item['action'] as VoidCallback?;
                                  if (fn != null) fn();
                                },
                              );
                            }).toList(),
                          ),
                    ),
                  ),
                ],

                const SizedBox(height: 14),

                // 3. Featured Hero Banner Card with Robot Mascot & "Ask AI Now ->"
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFBAE6FD), Color(0xFFDCFCE7)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF15803D)
                                  .withValues(alpha: 0.10),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            'assets/images/robot-mascot.png',
                            height: 76,
                            width: 76,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isTa
                                  ? 'எப்படி உதவலாம்?'
                                  : 'How can I help you today?',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF052E16),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isTa
                                  ? 'தமிழ் & ஆங்கிலத்தில் உடனடி பதில்'
                                  : 'Instant Tamil & English AI answers',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                color: const Color(0xFF0B5328),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: widget.onOpenChat,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF15803D),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  isTa ? 'இப்போதே கேளுங்கள் →' : 'Ask AI Now →',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // 4. Spacious 3x3 Grid (9 Super-App Feature Cards)
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.92,
                  children: [
                    _buildFeatureTile(
                      icon: Icons.chat_bubble_rounded,
                      iconColor: const Color(0xFF0284C7),
                      iconBg: const Color(0xFFE0F2FE),
                      title: isTa ? 'AI அரட்டை' : 'AI Chat',
                      onTap: widget.onOpenChat,
                    ),
                    _buildFeatureTile(
                      icon: Icons.mic_rounded,
                      iconColor: Colors.white,
                      iconBg: const Color(0xFF16A34A),
                      title: isTa ? 'குரல் உதவி' : 'Voice AI',
                      onTap: widget.onOpenVoice,
                    ),
                    _buildFeatureTile(
                      icon: Icons.eco_rounded,
                      iconColor: const Color(0xFF15803D),
                      iconBg: const Color(0xFFDCFCE7),
                      title: isTa ? 'விவசாய தகவல்' : 'Agriculture',
                      onTap: widget.onOpenAgri,
                    ),
                    _buildFeatureTile(
                      icon: Icons.center_focus_strong_rounded,
                      iconColor: const Color(0xFFD97706),
                      iconBg: const Color(0xFFFEF3C7),
                      title: isTa ? 'பயிர் நோய்' : 'Disease Scan',
                      onTap: widget.onOpenDisease,
                    ),
                    _buildFeatureTile(
                      icon: Icons.account_balance_rounded,
                      iconColor: const Color(0xFF4338CA),
                      iconBg: const Color(0xFFE0E7FF),
                      title: isTa ? 'அரசு திட்டம்' : 'Gov Schemes',
                      onTap: widget.onOpenSchemes,
                    ),
                    _buildFeatureTile(
                      icon: Icons.favorite_rounded,
                      iconColor: const Color(0xFFEF4444),
                      iconBg: const Color(0xFFFEE2E2),
                      title: isTa ? 'சுகாதாரம்' : 'Healthcare',
                      onTap: widget.onOpenHealth,
                    ),
                    _buildFeatureTile(
                      icon: Icons.calendar_month_rounded,
                      iconColor: const Color(0xFFB45309),
                      iconBg: const Color(0xFFFFEDD5),
                      title: isTa ? 'தினசரி சேவை' : 'Daily Services',
                      onTap: widget.onOpenDailyServices,
                    ),
                    _buildFeatureTile(
                      icon: Icons.document_scanner_rounded,
                      iconColor: const Color(0xFF0369A1),
                      iconBg: const Color(0xFFE0F2FE),
                      title: isTa ? 'ஆவண ஸ்கேன்' : 'Doc Scanner',
                      onTap: widget.onOpenOcr,
                    ),
                    _buildFeatureTile(
                      icon: Icons.location_on_rounded,
                      iconColor: const Color(0xFFDC2626),
                      iconBg: const Color(0xFFFEE2E2),
                      title: isTa ? 'அருகில் சேவை' : 'Nearby Map',
                      onTap: widget.onOpenLocation,
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // 5. Bottom Full-Width Rich Feature Cards
                _buildRichBannerCard(
                  icon: Icons.wifi_off_rounded,
                  iconBg: const Color(0xFFDCFCE7),
                  iconColor: const Color(0xFF15803D),
                  title: isTa ? 'ஆஃப்லைன் தகவல்கள்' : 'Offline Data Center',
                  subtitle: isTa
                      ? 'இணையம் இல்லாதபோதும் பயிர் & திட்ட தகவல்கள்'
                      : 'Access saved crop & scheme guides without internet',
                  onTap: widget.onOpenOfflineCenter,
                ),
                const SizedBox(height: 10),
                _buildRichBannerCard(
                  icon: Icons.bookmark_rounded,
                  iconBg: const Color(0xFFE0E7FF),
                  iconColor: const Color(0xFF4338CA),
                  title: isTa ? 'சேமிக்கப்பட்ட தகவல்கள்' : 'Saved Information',
                  subtitle: isTa
                      ? 'உங்கள் முக்கிய விவசாயம் மற்றும் திட்டக் குறிப்புகள்'
                      : 'Your bookmarked farming tips & welfare schemes',
                  onTap: widget.onOpenSaved,
                ),
                const SizedBox(height: 10),
                _buildRichBannerCard(
                  icon: Icons.wb_sunny_rounded,
                  iconBg: const Color(0xFFFEF9C3),
                  iconColor: const Color(0xFFCA8A04),
                  title: isTa
                      ? 'இன்றைய வானிலை 29°C & விரைவு குறிப்பு'
                      : 'Today Weather 29°C & Quick Tip',
                  subtitle: isTa
                      ? 'பகுதி மேகமூட்டம் • குரல் வழியாக எளிதாகக் கேளுங்கள்!'
                      : 'Partly Cloudy • Tap to check daily alerts & forecasts',
                  onTap: widget.onOpenDailyServices,
                ),

                const SizedBox(height: 86),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE4F1E9)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF16A34A).withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 23),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F2419),
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRichBannerCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE4F1E9)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF16A34A).withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F2419),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: const Color(0xFF557061),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF15803D),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
