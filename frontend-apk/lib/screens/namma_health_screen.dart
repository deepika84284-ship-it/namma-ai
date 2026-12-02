import 'package:flutter/material.dart';
import '../widgets/namma_components.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';

class NammaHealthScreen extends StatefulWidget {
  const NammaHealthScreen({
    super.key,
    required this.language,
    required this.api,
  });

  final String language;
  final ZenithApiService api;

  @override
  State<NammaHealthScreen> createState() => _NammaHealthScreenState();
}

class _NammaHealthScreenState extends State<NammaHealthScreen> {
  Future<void> _callEmergency(String number) async {
    final isTa = widget.language == 'ta';
    final uri = Uri(scheme: 'tel', path: number);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return;
      }
    } catch (_) {}
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isTa
              ? 'அவசர ஆம்புலன்ஸ் எண் $number அழைக்கப்படுகிறது...'
              : 'Dialing Emergency Ambulance $number...',
        ),
        backgroundColor: const Color(0xFFE53935),
      ),
    );
  }

  void _showColdDetails() {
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
                const Icon(Icons.medical_services_rounded, color: Color(0xFFE53935)),
                const SizedBox(width: 8),
                Text(
                  isTa ? 'சளி மற்றும் காய்ச்சல் பராமரிப்பு' : 'Common Cold & Fever Care',
                  style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              isTa
                  ? '• வெந்நீர் மற்றும் சீரகத் தண்ணீர் குடிக்கவும்.\n• மிளகு, இஞ்சி, துளசி கஷாயம் பருகவும்.\n• 3 நாட்களுக்கு மேல் காய்ச்சல் தொடர்ந்தால் உடனடியாக அருகிலுள்ள அரசு ஆரம்ப சுகாதார நிலையத்தை (PHC) அணுகவும்.'
                  : '• Drink warm water and herbal tea.\n• Take plenty of rest and steam inhalation.\n• If fever persists for more than 3 days, consult your nearest Primary Health Centre immediately.',
              style: GoogleFonts.poppins(fontSize: 13.5, height: 1.5),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16834A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(isTa ? 'புரிந்தது' : 'Understood'),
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
        title: Row(
          children: [
            const Icon(Icons.favorite_rounded, color: Color(0xFFE53935), size: 22),
            const SizedBox(width: 8),
            Text(
              isTa ? 'சுகாதாரம்' : 'Healthcare',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF172B20),
              ),
            ),
          ],
        ),
      ),
      body: ScreenBackground(
        asset: 'assets/backgrounds/20_health.png',
        useSafeArea: false,
        child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Stethoscope & 3D Heart Hero Banner (healthcare-banner.png)
            Container(
              height: 168,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE2EAE4), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  'assets/backgrounds/20_health.png',
                  width: double.infinity,
                  height: 168,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Health Tips Card with Green Checkmarks
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE2EAE4), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isTa ? 'ஆரோக்கிய குறிப்புகள்' : 'Health Tips',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF172B20),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildTipRow(isTa ? 'சுத்தமான குடிநீரை அருந்தவும்' : 'Drink clean water'),
                  const SizedBox(height: 10),
                  _buildTipRow(isTa ? 'சத்தான உணவை உண்ணுங்கள்' : 'Eat healthy food'),
                  const SizedBox(height: 10),
                  _buildTipRow(isTa ? 'வழக்கமான உடற்பயிற்சி செய்யுங்கள்' : 'Do regular exercise'),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Red Emergency Banner: Emergency? Call 108
            GestureDetector(
              onTap: () => _callEmergency('108'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFFCDD2), width: 1.2),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE53935),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isTa ? 'அவசர உதவிகளுக்கு?' : 'Emergency?',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFE53935),
                            ),
                          ),
                          Text(
                            isTa ? '108 ஐ அழைக்கவும்' : 'Call 108',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFFB71C1C),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.phone_in_talk_rounded, color: Color(0xFFE53935)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Common Cold Symptoms & Care Card with Read More ->
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2EAE4), width: 1.2),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.masks_rounded, color: Color(0xFF1976D2), size: 30),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTa ? 'சாதாரண சளி அறிகுறிகள் & பராமரிப்பு' : 'Common Cold Symptoms & Care',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF172B20),
                          ),
                        ),
                        const SizedBox(height: 4),
                        GestureDetector(
                          onTap: _showColdDetails,
                          child: Text(
                            'Read More ->',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF16834A),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildTipRow(String tip) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            color: Color(0xFFE8F5E9),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_rounded, color: Color(0xFF16834A), size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            tip,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF2C3E50),
            ),
          ),
        ),
      ],
    );
  }
}
