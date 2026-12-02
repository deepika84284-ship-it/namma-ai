import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/namma_theme.dart';
import '../widgets/namma_components.dart';

/// Home Screen (/home) per README Section 4:
/// Greeting, official transparent logo, Tamil/English quick toggle,
/// prominent mic, text question field, 4 colorful gradient category cards,
/// and recent answers.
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
  final TextEditingController _questionCtrl = TextEditingController();
  String? _inputError;

  @override
  void dispose() {
    _questionCtrl.dispose();
    super.dispose();
  }

  void _submitQuestion() {
    final q = _questionCtrl.text.trim();
    if (q.isEmpty) {
      setState(() {
        _inputError = widget.language == 'ta'
            ? 'தயவுசெய்து உங்கள் கேள்வியை உள்ளிடவும்'
            : 'Please enter a question';
      });
      return;
    }
    setState(() => _inputError = null);
    _questionCtrl.clear();
    widget.onQuickAsk(q);
  }

  @override
  Widget build(BuildContext context) {
    final isTa = widget.language == 'ta';
    final user = widget.data['user'] as Map<String, dynamic>? ?? {};
    final displayName =
        (user['name'] ?? user['full_name'] ?? (isTa ? 'நண்பர்' : 'Friend'))
            .toString();
    final village = (user['village'] ?? 'Thanjavur').toString();
    final recentQueries =
        (widget.data['recent_queries'] as List<dynamic>? ?? [])
            .cast<Map<String, dynamic>>();

    final categories = [
      (
        icon: Icons.eco_rounded,
        title: isTa ? 'விவசாயம்' : 'Agriculture',
        subtitle: isTa ? 'பயிர் & உர ஆலோசனை' : 'Crop & soil advice',
        colors: const [Color(0xFFECFDF5), Color(0xFFBBF7D0)],
        borderColor: const Color(0xFF86EFAC),
        iconBg: const Color(0xFFFFFFFF),
        iconColor: const Color(0xFF15803D),
        onTap: widget.onOpenAgri,
      ),
      (
        icon: Icons.account_balance_rounded,
        title: isTa ? 'அரசு திட்டங்கள்' : 'Gov Schemes',
        subtitle: isTa ? 'PM-KISAN & மானியம்' : 'Eligibility & benefits',
        colors: const [Color(0xFFEEF2FF), Color(0xFFC7D2FE)],
        borderColor: const Color(0xFFA5B4FC),
        iconBg: const Color(0xFFFFFFFF),
        iconColor: const Color(0xFF4338CA),
        onTap: widget.onOpenSchemes,
      ),
      (
        icon: Icons.favorite_rounded,
        title: isTa ? 'சுகாதாரம்' : 'Healthcare',
        subtitle: isTa ? 'முதலுதவி & 108/104' : 'First aid & 108/104',
        colors: const [Color(0xFFFFF1F2), Color(0xFFFECDD3)],
        borderColor: const Color(0xFFFDA4AF),
        iconBg: const Color(0xFFFFFFFF),
        iconColor: const Color(0xFFBE123C),
        onTap: widget.onOpenHealth,
      ),
      (
        icon: Icons.wb_sunny_rounded,
        title: isTa ? 'கிராம சேவைகள்' : 'Rural Services',
        subtitle: isTa ? 'வானிலை & இ-சேவை' : 'Weather & e-Sevai',
        colors: const [Color(0xFFE0F2FE), Color(0xFFBAE6FD)],
        borderColor: const Color(0xFF7DD3FC),
        iconBg: const Color(0xFFFFFFFF),
        iconColor: const Color(0xFF0369A1),
        onTap: widget.onOpenDailyServices,
      ),
    ];

    return Scaffold(
      backgroundColor: NammaColors.canvas,
      body: ScreenBackground(
        asset: 'assets/backgrounds/06_home.png',
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Greeting + Official Transparent Logo + Tamil/EN Switch (Gradient Card)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFECFDF5), Color(0xFFE0F2FE)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFBAE6FD)),
                ),
                child: Row(
                  children: [
                    const BrandLogo(height: 50),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isTa
                                ? 'வணக்கம், $displayName!'
                                : 'Hello, $displayName!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: NammaColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$village • ${widget.isOnline ? (isTa ? 'ஆன்லைன்' : 'Online') : (isTa ? 'ஆஃப்லைன்' : 'Offline')}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: widget.isOnline
                                  ? NammaColors.primaryGreen
                                  : NammaColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Quick Tamil / EN Switcher
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: NammaColors.canvas,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: NammaColors.hairline),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _LangChip(
                            label: 'தமிழ்',
                            selected: isTa,
                            onTap: () => widget.onLanguageChanged('ta'),
                          ),
                          _LangChip(
                            label: 'EN',
                            selected: !isTa,
                            onTap: () => widget.onLanguageChanged('en'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Prominent Mic + Text Question Card (Soft Emerald Gradient)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFF0FDF4), Color(0xFFDCFCE7)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isTa ? 'குரலில் கேளுங்கள்' : 'Ask by Voice',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: NammaColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isTa
                                    ? 'தமிழ் அல்லது ஆங்கிலத்தில் பேசுங்கள்'
                                    : 'Speak in Tamil or English',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: NammaColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 56,
                          height: 56,
                          child: Material(
                            color: NammaColors.primaryGreen,
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: widget.onOpenVoice,
                              customBorder: const CircleBorder(),
                              child: const Icon(
                                Icons.mic_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _questionCtrl,
                      label: isTa ? 'உங்கள் கேள்வி' : 'Your Question',
                      hint: isTa
                          ? 'நெல் உரம், PM-KISAN, வானிலை...'
                          : 'Paddy fertilizer, PM-KISAN, weather...',
                      errorText: _inputError,
                      onChanged: (_) {
                        if (_inputError != null) {
                          setState(() => _inputError = null);
                        }
                      },
                      onSubmitted: (_) => _submitQuestion(),
                      suffixIcon: IconButton(
                        tooltip: isTa ? 'அனுப்பு' : 'Submit',
                        icon: const Icon(
                          Icons.send_rounded,
                          color: NammaColors.primaryGreen,
                        ),
                        onPressed: _submitQuestion,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Four Colorful Gradient Category Cards
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: categories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.38,
                ),
                itemBuilder: (_, idx) {
                  final cat = categories[idx];
                  return Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      onTap: cat.onTap,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: cat.colors,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: cat.borderColor, width: 1.2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: cat.iconBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                cat.icon,
                                color: cat.iconColor,
                                size: 22,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              cat.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: NammaColors.textDark,
                              ),
                            ),
                            Text(
                              cat.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: NammaColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // Recent Answers (Soft Warm Cream-to-Mint Gradient)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFEFCE8), Color(0xFFECFDF5)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: NammaColors.hairline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isTa ? 'சமீபத்திய பதில்கள்' : 'Recent Answers',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: NammaColors.textDark,
                          ),
                        ),
                        if (widget.onOpenHistory != null)
                          TextButton(
                            onPressed: widget.onOpenHistory,
                            child: Text(
                              isTa ? 'அனைத்தும்' : 'View all',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: NammaColors.primaryGreen,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (recentQueries.isEmpty)
                      Text(
                        isTa
                            ? 'இதுவரை கேள்விகள் இல்லை. மேலே உள்ள மைக் அல்லது உரையைப் பயன்படுத்தி கேளுங்கள்.'
                            : 'No recent answers yet. Ask a question using voice or text above.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          color: NammaColors.textMuted,
                        ),
                      )
                    else
                      ...recentQueries.take(3).map(
                            (q) => InkWell(
                              onTap: () => widget.onQuickAsk(
                                (q['query_text'] ?? '').toString(),
                              ),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: NammaColors.canvas,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: NammaColors.hairline,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      (q['query_text'] ?? '').toString(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: NammaColors.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      (q['response_text'] ?? '').toString(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        color: NammaColors.textMuted,
                                      ),
                                    ),
                                  ],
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
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? NammaColors.primaryGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : NammaColors.textMuted,
          ),
        ),
      ),
    );
  }
}
