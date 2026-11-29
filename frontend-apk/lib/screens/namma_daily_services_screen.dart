import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'namma_weather_screen.dart';

class NammaDailyServicesScreen extends StatefulWidget {
  const NammaDailyServicesScreen({
    super.key,
    required this.language,
    required this.api,
  });

  final String language;
  final ZenithApiService api;

  @override
  State<NammaDailyServicesScreen> createState() =>
      _NammaDailyServicesScreenState();
}

class _NammaDailyServicesScreenState extends State<NammaDailyServicesScreen> {
  Map<String, dynamic>? _liveWeather;

  @override
  void initState() {
    super.initState();
    _fetchLiveWeather();
  }

  Future<void> _fetchLiveWeather() async {
    try {
      final w = await widget.api.getWeather();
      if (mounted) setState(() => _liveWeather = w);
    } catch (_) {}
  }

  void _showServiceModal(String title, String content) {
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
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF13221A),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              content,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: const Color(0xFF4C6356),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF169C49),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(isTa ? 'சரி' : 'Close'),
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
      backgroundColor: const Color(0xFFF9FFFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF13221A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isTa ? 'தினசரி சேவைகள்' : 'Daily Services',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF13221A),
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(30)),
              child: Image.asset(
                'assets/ui_pack/Airy Paddy Fields with Countryside Hut (1).png',
                height: 170,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.15,
                    children: [
                      _buildColoredTile(
                        emoji: '🎓',
                        title: isTa ? 'கல்வி' : 'Education',
                        bgColor: const Color(0xFFE8F3FF),
                        onTap: () => _showServiceModal(
                          isTa ? 'கல்வி சேவைகள்' : 'Rural Education Services',
                          isTa
                              ? '• அரசு பள்ளி உதவித்தொகை விவரங்கள்\n• பள்ளி மாணவர்களுக்கான இலவச மடிக்கணினி, மிதிவண்டி திட்டங்கள்\n• TNPSC / போட்டித் தேர்வு இலவச வழிகாட்டல்'
                              : '• Govt School Scholarships & Entitlements\n• Free laptop and bicycle scheme guidance\n• Free TNPSC & competitive exam coaching modules',
                        ),
                      ),
                      _buildColoredTile(
                        emoji: '🏛️',
                        title: isTa ? 'பொது சேவைகள்' : 'Public Services',
                        bgColor: const Color(0xFFE6F8EC),
                        onTap: () => _showServiceModal(
                          isTa
                              ? 'பொது இ-சேவை வசதிகள்'
                              : 'Public e-Sevai Services',
                          isTa
                              ? '• பட்டா / சிட்டா நகல் விண்ணப்பம்\n• வருமானம், சாதி மற்றும் பிறப்பிடச் சான்றிதழ்கள்\n• ஸ்மார்ட் ரேஷன் கார்டு முகவரி மாற்றம்'
                              : '• Land Patta & Chitta document downloads\n• Income, Community and Nativity certificates\n• Smart Ration card updates & family member additions',
                        ),
                      ),
                      _buildColoredTile(
                        emoji: '📢',
                        title: isTa ? 'முக்கிய தகவல்' : 'Important Info',
                        bgColor: const Color(0xFFFFF6DC),
                        onTap: () => _showServiceModal(
                          isTa
                              ? 'முக்கிய கிராம அறிவிப்புகள்'
                              : 'Village Public Notice',
                          isTa
                              ? '• கிராம சபை கூட்டம்: இம்மாதம் 26-ஆம் தேதி காலை 10 மணி\n• விவசாய மின் இணைப்பு பராமரிப்பு நேரம்: செவ்வாய் 9 AM - 2 PM\n• கால்நடை இலவச தடுப்பூசி முகாம்'
                              : '• Grama Sabha Meeting: 26th of this month at 10 AM\n• Farm electricity feeder maintenance: Tuesday 9 AM - 2 PM\n• Free livestock deworming & vaccination camp',
                        ),
                      ),
                      _buildColoredTile(
                        emoji: (_liveWeather?['emoji'] ?? '⛅').toString(),
                        title: isTa ? 'வானிலை தகவல்' : 'Weather Info',
                        bgColor: const Color(0xFFE4F7FF),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NammaWeatherScreen(
                              language: widget.language,
                              api: widget.api,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NammaWeatherScreen(
                            language: widget.language,
                            api: widget.api,
                          ),
                        ),
                      ),
                      borderRadius: BorderRadius.circular(99),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: const Color(0xFFE7F2EB)),
                        ),
                        child: Text(
                          _liveWeather != null
                              ? (isTa
                                  ? '${_liveWeather!['location']}: ${_liveWeather!['temperature']} • ${_liveWeather!['condition_ta']} ${_liveWeather!['emoji']}'
                                  : '${_liveWeather!['location']}: ${_liveWeather!['temperature']} • ${_liveWeather!['condition_en']} ${_liveWeather!['emoji']}')
                              : (isTa
                                  ? 'இன்று: 29°C • பகுதி மேகமூட்டம் 🌤️'
                                  : 'Today: 29°C • Partly Cloudy 🌤️'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF4C6356),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColoredTile({
    required String emoji,
    required String title,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE7F2EB)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F4623).withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 34)),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF13221A),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
