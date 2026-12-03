import 'package:flutter/material.dart';
import '../widgets/namma_components.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'namma_daily_services_screen.dart';
import 'namma_disease_screen.dart';

class NammaAgriSchemesScreen extends StatefulWidget {
  const NammaAgriSchemesScreen({
    super.key,
    required this.language,
    required this.api,
    required this.agriData,
    required this.schemes,
    required this.initialSegment,
    required this.onRefresh,
  });

  final String language;
  final ZenithApiService api;
  final Map<String, dynamic> agriData;
  final List<Map<String, dynamic>> schemes;
  final int initialSegment; // 0 = Agriculture (Screen 8), 1 = Schemes (Screen 10)
  final Future<void> Function() onRefresh;

  @override
  State<NammaAgriSchemesScreen> createState() => NammaAgriSchemesScreenState();
}

class NammaAgriSchemesScreenState extends State<NammaAgriSchemesScreen> {
  late int _segment;

  @override
  void initState() {
    super.initState();
    _segment = widget.initialSegment;
  }

  @override
  void didUpdateWidget(covariant NammaAgriSchemesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSegment != widget.initialSegment) {
      _segment = widget.initialSegment;
    }
  }

  void setSegment(int index) {
    setState(() => _segment = index);
  }

  void _showSchemeEligibilityDialog(BuildContext context, String schemeTitle) {
    final isTa = widget.language == 'ta';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Color(0xFF16834A)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isTa ? 'தகுதி சரிபார்ப்பு' : 'Eligibility Check',
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              schemeTitle,
              style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFF16834A)),
            ),
            const SizedBox(height: 12),
            Text(
              isTa
                  ? '• 2 ஹெக்டேர் வரை சாகுபடி நிலம் உள்ள விவசாய குடும்பங்கள்.\n• செல்லுபடியாகும் ஆதார் அட்டை மற்றும் நில பட்டா ஆவணம்.\n• நேரடி வங்கி கணக்கு (DBT) இணைப்பு தேவை.'
                  : '• Farmer families with cultivable land up to 2 hectares.\n• Valid Aadhaar Card and Land Patta document.\n• Direct Bank Account (DBT) link mandatory.',
              style: GoogleFonts.poppins(fontSize: 13, height: 1.45),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              isTa ? 'சரி' : 'Close',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: const Color(0xFF16834A)),
            ),
          ),
        ],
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
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF172B20)),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Row(
          children: [
            Icon(
              _segment == 0 ? Icons.eco_rounded : Icons.account_balance_rounded,
              color: const Color(0xFF16834A),
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              _segment == 0
                  ? (isTa ? 'விவசாயம்' : 'Agriculture')
                  : (isTa ? 'அரசு திட்டங்கள்' : 'Government Schemes'),
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF172B20),
              ),
            ),
          ],
        ),
        actions: [
          // Segment Toggle pill in AppBar
          Container(
            margin: const EdgeInsets.only(right: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _segment = 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: _segment == 0 ? const Color(0xFF16834A) : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.eco_rounded,
                      size: 16,
                      color: _segment == 0 ? Colors.white : const Color(0xFF16834A),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _segment = 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: _segment == 1 ? const Color(0xFF16834A) : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.account_balance_rounded,
                      size: 16,
                      color: _segment == 1 ? Colors.white : const Color(0xFF16834A),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: ScreenBackground(
        asset: 'assets/backgrounds/08_agriculture.png',
        useSafeArea: false,
        child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: _segment == 0 ? _buildAgricultureScreen(isTa) : _buildGovernmentSchemesScreen(isTa),
      ),
      ),
    );
  }

  // ==========================================
  // SCREEN 8: AGRICULTURE SCREEN
  // ==========================================
  Widget _buildAgricultureScreen(bool isTa) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Rice Cultivation Guide Hero Card
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE2EAE4), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // High-resolution Paddy Field Photo
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: Image.asset(
                  'assets/backgrounds/08_agriculture.png',
                  height: 190,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isTa ? 'நெல் சாகுபடி வழிகாட்டி' : 'Rice Cultivation Guide',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF172B20),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildSpecRow(
                      Icons.calendar_month_rounded,
                      isTa ? 'சிறந்த பருவம்: ஜூன் – ஜூலை' : 'Best time: June – July',
                    ),
                    const SizedBox(height: 8),
                    _buildSpecRow(
                      Icons.water_drop_rounded,
                      isTa ? 'நீர் மேலாண்மை: 5–10 செ.மீ' : 'Water: 5–10 cm',
                    ),
                    const SizedBox(height: 8),
                    _buildSpecRow(
                      Icons.grass_rounded,
                      isTa ? 'உரம்: இயற்கை உரம் + யூரியா' : 'Fertilizer: Organic + Urea',
                    ),
                    const SizedBox(height: 18),
                    // Green "View More Details ->" Button
                    ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isTa
                                  ? 'முழு நெல் சாகுபடி கையேடு பதிவிறக்கப்பட்டது'
                                  : 'Full paddy guide loaded for Kuruvai/Thaladi season.',
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16834A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isTa ? 'கூடுதல் விவரங்களைக் காண்க' : 'View More Details ->',
                            style: GoogleFonts.poppins(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Lower Action Tiles: Crop Disease Detection & Weather Info
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2EAE4), width: 1.2),
          ),
          child: Column(
            children: [
              // Tile 1: Crop Disease Detection
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.center_focus_strong_rounded, color: Color(0xFF16834A), size: 24),
                ),
                title: Text(
                  isTa ? 'பயிர் நோய் கண்டறிதல்' : 'Crop Disease Detection',
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF172B20),
                  ),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFF16834A)),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => NammaDiseaseScreen(
                        language: widget.language,
                        api: widget.api,
                      ),
                    ),
                  );
                },
              ),
              const Divider(color: Color(0xFFF0F4F1)),
              // Tile 2: Weather Info
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFF3E0),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.wb_sunny_outlined, color: Color(0xFFFB8C00), size: 24),
                ),
                title: Text(
                  isTa ? 'வானிலை தகவல்' : 'Weather Info',
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF172B20),
                  ),
                ),
                subtitle: Text(
                  isTa ? '31°C • பகுதி மேகமூட்டம்' : '31°C • Partly Cloudy',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFF16834A)),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => NammaDailyServicesScreen(
                        language: widget.language,
                        api: widget.api,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  // ==========================================
  // SCREEN 10: GOVERNMENT SCHEMES SCREEN
  // ==========================================
  Widget _buildGovernmentSchemesScreen(bool isTa) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // PM Kisan Hero Card with Indian Flag & Farmer
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE2EAE4), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero banner with flag and farmer
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    height: 160,
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                      gradient: LinearGradient(
                        colors: [Color(0xFFE3F2FD), Color(0xFFE8F5E9)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    padding: const EdgeInsets.all(20),
                    alignment: Alignment.topLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('🇮🇳', style: TextStyle(fontSize: 24)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF16834A),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                isTa ? 'மத்திய அரசு திட்டம்' : 'Central Govt Scheme',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 16,
                    bottom: 0,
                    child: Image.asset(
                      'assets/backgrounds/03_onboarding.png',
                      height: 135,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),

              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isTa ? 'பிரதம மந்திரி கிசான் சம்மான் நிதி' : 'PM Kisan Samman Nidhi',
                      style: GoogleFonts.poppins(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF172B20),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isTa
                          ? 'விவசாயிகளுக்கு ஆண்டுக்கு ₹6,000 நிதி ஆதரவு'
                          : 'Financial support of ₹6,000/year for farmers',
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => _showSchemeEligibilityDialog(
                        context,
                        'PM Kisan Samman Nidhi',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16834A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isTa ? 'தகுதியை சரிபார்க்கவும்' : 'Check Eligibility ->',
                            style: GoogleFonts.poppins(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Section: Other Schemes
        Text(
          isTa ? 'பிற நலத் திட்டங்கள்' : 'Other Schemes',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B20),
          ),
        ),
        const SizedBox(height: 12),

        // Scheme 1: Ayushman Bharat
        _buildSchemeCard(
          title: isTa ? 'ஆயுஷ்மான் பாரத் மருத்துவ திட்டம்' : 'Ayushman Bharat Healthcare Scheme',
          subtitle: isTa ? 'குடும்பத்திற்கு ₹5 லட்சம் வரை மருத்துவக் காப்பீடு' : '₹5 Lakh free health cover per family',
          icon: Icons.health_and_safety_rounded,
          iconColor: const Color(0xFF0288D1),
          iconBg: const Color(0xFFE1F5FE),
          onTap: () => _showSchemeEligibilityDialog(context, 'Ayushman Bharat Healthcare Scheme'),
        ),
        const SizedBox(height: 10),

        // Scheme 2: Digital India
        _buildSchemeCard(
          title: isTa ? 'டிஜிட்டல் இந்தியா சேவைகள்' : 'Digital India',
          subtitle: isTa ? 'கிராமப்புற இ-சேவை மற்றும் டிஜிட்டல் சான்றிதழ்கள்' : 'Rural digital services and certificates',
          icon: Icons.devices_rounded,
          iconColor: const Color(0xFF16834A),
          iconBg: const Color(0xFFE8F5E9),
          onTap: () => _showSchemeEligibilityDialog(context, 'Digital India Initiatives'),
        ),
        const SizedBox(height: 10),

        // Scheme 3: Startup India
        _buildSchemeCard(
          title: isTa ? 'ஸ்டார்ட்அப் இந்தியா / வேளாண் வணிகம்' : 'Startup India',
          subtitle: isTa ? 'வேளாண் தொழில் முனைவோருக்கான மானிய உதவி' : 'Subsidies and funding for agri-startups',
          icon: Icons.rocket_launch_rounded,
          iconColor: const Color(0xFFFB8C00),
          iconBg: const Color(0xFFFFF3E0),
          onTap: () => _showSchemeEligibilityDialog(context, 'Startup India Agri Incubators'),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildSpecRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF16834A)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF2C3E50),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSchemeCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE8ECE9), width: 1),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF172B20),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 15, color: Color(0xFF16834A)),
            ],
          ),
        ),
      ),
    );
  }
}
