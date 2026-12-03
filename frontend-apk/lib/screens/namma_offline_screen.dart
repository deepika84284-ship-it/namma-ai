import 'package:flutter/material.dart';
import '../widgets/namma_components.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../services/local_db_service.dart';
import 'namma_saved_screen.dart';

class NammaOfflineScreen extends StatefulWidget {
  const NammaOfflineScreen({
    super.key,
    required this.language,
    required this.isOnline,
    required this.api,
    required this.localDb,
    required this.onOpenAgri,
    required this.onOpenSchemes,
  });

  final String language;
  final bool isOnline;
  final ZenithApiService api;
  final LocalDbService localDb;
  final VoidCallback onOpenAgri;
  final VoidCallback onOpenSchemes;

  @override
  State<NammaOfflineScreen> createState() => _NammaOfflineScreenState();
}

class _NammaOfflineScreenState extends State<NammaOfflineScreen> {
  int _cachedCount = 0;

  @override
  void initState() {
    super.initState();
    _loadCount();
  }

  Future<void> _loadCount() async {
    final c = await widget.localDb.getOfflineHistoryCount();
    if (mounted) setState(() => _cachedCount = c);
  }

  void _showOfflineDataSheet() {
    final isTa = widget.language == 'ta';
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Color(0xFF16834A)),
                const SizedBox(width: 8),
                Text(
                  isTa ? 'ஆஃப்லைன் தரவு தயாராக உள்ளது' : 'Offline Cache Ready',
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              isTa
                  ? '• நெல், வாழை, நிலக்கடலை சாகுபடி வழிகாட்டல்கள்\n• PM-கிசான் மற்றும் கலைஞர் மகளிர் உரிமைத் தொகை விதிகள்\n• 108 அவசர ஆம்புலன்ஸ் & ஆரம்ப சுகாதார வழிகாட்டல்'
                  : '• Paddy, Banana and Groundnut crop advisories\n• PM-KISAN and welfare scheme guidelines\n• 108 Emergency Ambulance & Primary Health contacts',
              style: GoogleFonts.poppins(fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16834A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(isTa ? 'மூடு' : 'Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTa = widget.language == 'ta';

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF172B20)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isTa ? 'ஆஃப்லைன் தகவல்' : 'Offline Information',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B20),
          ),
        ),
      ),
      body: ScreenBackground(
        asset: 'assets/backgrounds/23_offline_saved.png',
        useSafeArea: false,
        child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),

            // Large Circular Green Badge with Crossed Wi-Fi Icon
            Center(
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFE8F5E9),
                  border: Border.all(color: const Color(0xFF16834A), width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF16834A).withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.wifi_off_rounded,
                    color: Color(0xFF16834A),
                    size: 52,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Online / Offline Status Heading
            Text(
              widget.isOnline
                  ? (isTa ? 'இணையம் இணைக்கப்பட்டுள்ளது' : 'You are Online')
                  : (isTa ? 'நீங்கள் ஆஃப்லைனில் உள்ளீர்கள்' : 'You are Offline'),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF172B20),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.isOnline
                  ? (isTa
                      ? 'ஆஃப்லைன் பதிவுகள்: $_cachedCount'
                      : 'Synced • $_cachedCount cached chats')
                  : (isTa
                      ? 'இணைய இணைப்பு இல்லை • $_cachedCount சேமிப்புகள்'
                      : 'No internet connection • $_cachedCount cached'),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 36),

            // Section: Saved Information
            Text(
              isTa ? 'சேமிக்கப்பட்ட தகவல்கள்' : 'Saved Information',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF172B20),
              ),
            ),
            const SizedBox(height: 14),

            // 1. Agriculture Info
            _buildOfflineItem(
              title: isTa ? 'விவசாய தகவல்' : 'Agriculture Info',
              icon: Icons.eco_rounded,
              iconColor: const Color(0xFF16834A),
              iconBg: const Color(0xFFE8F5E9),
              onTap: widget.onOpenAgri,
            ),
            const SizedBox(height: 10),

            // 2. Schemes
            _buildOfflineItem(
              title: isTa ? 'அரசு திட்டங்கள்' : 'Schemes',
              icon: Icons.account_balance_rounded,
              iconColor: const Color(0xFF0F766E),
              iconBg: const Color(0xFFCCFBF1),
              onTap: widget.onOpenSchemes,
            ),
            const SizedBox(height: 10),

            // 3. Health Tips
            _buildOfflineItem(
              title: isTa ? 'சுகாதார குறிப்புகள்' : 'Health Tips',
              icon: Icons.favorite_rounded,
              iconColor: const Color(0xFF15803D),
              iconBg: const Color(0xFFDCFCE7),
              onTap: _showOfflineDataSheet,
            ),

            const SizedBox(height: 36),

            // Green "View Offline Data" Button -> Screen 17 (Saved Info)
            ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => NammaSavedScreen(
                    language: widget.language,
                    api: widget.api,
                  ),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16834A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                isTa ? 'ஆஃப்லைன் தகவலைக் காண்க' : 'View Offline Data',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildOfflineItem({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2EAE4), width: 1.1),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF172B20),
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
