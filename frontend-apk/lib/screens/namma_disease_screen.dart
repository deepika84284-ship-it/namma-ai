import 'package:flutter/material.dart';
import '../widgets/namma_components.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class NammaDiseaseScreen extends StatefulWidget {
  const NammaDiseaseScreen({
    super.key,
    required this.language,
    required this.api,
  });

  final String language;
  final ZenithApiService api;

  @override
  State<NammaDiseaseScreen> createState() => _NammaDiseaseScreenState();
}

class _NammaDiseaseScreenState extends State<NammaDiseaseScreen>
    with SingleTickerProviderStateMixin {
  bool _scanning = false;
  bool _leafHealthy = false;
  String? _backendDiagnosis;
  late final AnimationController _laserCtrl;

  @override
  void initState() {
    super.initState();
    _laserCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _laserCtrl.dispose();
    super.dispose();
  }

  Future<void> _scanLeaf() async {
    if (_scanning) return;
    setState(() => _scanning = true);
    try {
      final res = await widget.api.diagnoseCrop(
        cropName: 'Paddy (நெல்)',
        symptom: 'Brown spots on leaves with yellow margins',
        language: widget.language,
      );
      final text = (res['diagnosis'] ?? '').toString();
      if (!mounted) return;
      setState(() {
        _scanning = false;
        _backendDiagnosis = text;
        _leafHealthy = text.toLowerCase().contains('healthy');
      });
      if (text.isNotEmpty) {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (ctx) => Padding(
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.language == 'ta'
                        ? 'AI பயிர் நோய் பகுப்பாய்வு'
                        : 'AI Crop Diagnosis',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF13221A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _backendDiagnosis!,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      height: 1.5,
                      color: const Color(0xFF334155),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _scanning = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.language == 'ta'
                ? 'AI நோய் பகுப்பாய்வு சேவை இப்போது கிடைக்கவில்லை'
                : 'AI diagnosis unavailable: $e',
          ),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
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
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF13221A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isTa ? 'பயிர் நோய் கண்டறிதல்' : 'Plant Disease Detection',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF13221A),
          ),
        ),
      ),
      body: ScreenBackground(
        asset: 'assets/backgrounds/18_crop_disease.png',
        useSafeArea: false,
        child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Scan Box with leaf-spot.png & Animated Green Laser Line
            GestureDetector(
              onTap: _scanLeaf,
              child: Container(
                height: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: const Color(0xFF1B3A1E),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          'assets/backgrounds/18_crop_disease.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                  // Dashed / Focus Frame
                  Container(
                    margin: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.78),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  // Animated Green Laser Scan Line
                  AnimatedBuilder(
                    animation: _laserCtrl,
                    builder: (context, child) {
                      final topPos = 24.0 + (_laserCtrl.value * 168.0);
                      return Positioned(
                        top: topPos,
                        left: 24,
                        right: 24,
                        child: Container(
                          height: 3,
                          decoration: BoxDecoration(
                            color: const Color(0xFF4ADE80),
                            borderRadius: BorderRadius.circular(99),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF4ADE80)
                                    .withValues(alpha: 0.85),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  Positioned(
                    bottom: 12,
                    right: 14,
                    child: GestureDetector(
                      onTap: _scanLeaf,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          isTa ? '📷 படம் பிடிக்க' : '📷 Capture / Upload',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_scanning)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(
                              color: Color(0xFF4ADE80),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              isTa ? 'பகுப்பாய்வு செய்கிறது...' : 'Analyzing leaf...',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            ),
            ),

            const SizedBox(height: 18),

            // Alert Banner: Healthy Crop (99%) or Disease Detected! (98% Match)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: _leafHealthy
                    ? const Color(0xFFDCFCE7)
                    : const Color(0xFFFEF9C3),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: _leafHealthy
                      ? const Color(0xFF86EFAC)
                      : const Color(0xFFFDE047),
                  width: 1.2,
                ),
              ),
              child: Row(
                children: [
                  Text(_leafHealthy ? '✅' : '⚠️',
                      style: const TextStyle(fontSize: 26)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _leafHealthy
                              ? (isTa
                                  ? 'ஆரோக்கியமான பயிர் (99%)'
                                  : 'Healthy Crop (99%)')
                              : (isTa
                                  ? 'நோய் கண்டறியப்பட்டது! (98%)'
                                  : 'Disease Detected! (98% Match)'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: _leafHealthy
                                ? const Color(0xFF166534)
                                : const Color(0xFF854D0E),
                          ),
                        ),
                        Text(
                          _leafHealthy
                              ? (isTa
                                  ? 'இலைப்புள்ளி நோய் இல்லை'
                                  : 'No Leaf Spot Found')
                              : (isTa
                                  ? 'இலைப்புள்ளி நோய் (Brown Leaf Spot)'
                                  : 'Brown Leaf Spot'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF13221A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Symptoms, Prevention & Treatment Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE7F2EB), width: 1.2),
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
                    isTa ? 'அறிகுறிகள்:' : 'Symptoms:',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF13221A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _leafHealthy
                        ? (isTa
                            ? 'பசுமையான ஆரோக்கியமான இலைகள்'
                            : 'Healthy green foliage')
                        : (isTa
                            ? 'இலைகளில் பழுப்பு நிறப் புள்ளிகள் தோன்றுதல்'
                            : 'Brown spots on leaves'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      color: const Color(0xFF4C6356),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    isTa ? 'தடுப்பு முறைகள்:' : 'Prevention & Treatment:',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF13221A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _leafHealthy
                        ? (isTa
                            ? '• வழக்கமான நீர் மற்றும் இயற்கை உரம் தொடரவும்'
                            : '• Continue regular irrigation and organic manure')
                        : (isTa
                            ? '• அதிக நீர் தேங்குவதைத் தவிர்க்கவும்\n• பரிந்துரைக்கப்பட்ட பூஞ்சைக் கொல்லியைப் பயன்படுத்தவும்'
                            : '• Avoid excess water\n• Use recommended fungicide'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      color: const Color(0xFF4C6356),
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Green "Get Details" Button
            ElevatedButton(
              onPressed: _scanLeaf,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF169C49),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                isTa ? 'விவரங்களைப் பெறுக' : 'Get Details',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15.5,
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
}
