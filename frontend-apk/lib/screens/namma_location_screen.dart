import 'package:flutter/material.dart';
import '../widgets/namma_components.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class NammaLocationScreen extends StatefulWidget {
  const NammaLocationScreen({
    super.key,
    required this.language,
    required this.api,
  });

  final String language;
  final ZenithApiService api;

  @override
  State<NammaLocationScreen> createState() => _NammaLocationScreenState();
}

class _NammaLocationScreenState extends State<NammaLocationScreen> {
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
          isTa ? 'அருகிலுள்ள சேவைகள்' : 'Nearby Services',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B20),
          ),
        ),
      ),
      body: ScreenBackground(
        asset: 'assets/backgrounds/22_nearby_centers.png',
        useSafeArea: false,
        child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Map Graphic Card with Road Grid & Location Pins
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: const Color(0xFFE8F0E9),
                border: Border.all(color: const Color(0xFFD0DFD3), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    // Grid Roads Canvas simulation
                    CustomPaint(
                      size: const Size(double.infinity, 200),
                      painter: _MapGridPainter(),
                    ),
                    // Red Location Pin (Agri Store)
                    const Positioned(
                      top: 45,
                      left: 70,
                      child: Icon(
                        Icons.location_on_rounded,
                        color: Color(0xFFE53935),
                        size: 34,
                      ),
                    ),
                    // Blue User Location Orb
                    Positioned(
                      bottom: 50,
                      right: 90,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1976D2).withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                        ),
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            color: Color(0xFF1976D2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.my_location_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Section: Nearby Services
            Text(
              isTa ? 'அருகிலுள்ள சேவைகள்' : 'Nearby Services',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF172B20),
              ),
            ),
            const SizedBox(height: 14),

            // 1. Agri Store (1.2 km)
            _buildNearbyTile(
              title: isTa ? 'வேளாண் இடுபொருள் கடை' : 'Agri Store',
              distance: '1.2 km',
              icon: Icons.eco_rounded,
              iconColor: const Color(0xFF16834A),
              iconBg: const Color(0xFFE8F5E9),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Agri Store • Thanjavur Main Road (1.2 km)')),
                );
              },
            ),
            const SizedBox(height: 10),

            // 2. Health Center (2.4 km)
            _buildNearbyTile(
              title: isTa ? 'அரசு ஆரம்ப சுகாதார நிலையம்' : 'Health Center',
              distance: '2.4 km',
              icon: Icons.favorite_rounded,
              iconColor: const Color(0xFFE53935),
              iconBg: const Color(0xFFFFEBEE),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Primary Health Centre (PHC) • 2.4 km')),
                );
              },
            ),
            const SizedBox(height: 10),

            // 3. Ration Shop (3.1 km)
            _buildNearbyTile(
              title: isTa ? 'நியாயவிலைக் கடை (ரேஷன்)' : 'Ration Shop',
              distance: '3.1 km',
              icon: Icons.store_rounded,
              iconColor: const Color(0xFF1976D2),
              iconBg: const Color(0xFFE3F2FD),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fair Price Ration Shop No. 12 • 3.1 km')),
                );
              },
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildNearbyTile({
    required String title,
    required String distance,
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF172B20),
                  ),
                ),
              ),
              Text(
                distance,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(0, size.height * 0.3);
    path.lineTo(size.width * 0.4, size.height * 0.3);
    path.lineTo(size.width * 0.6, size.height * 0.7);
    path.lineTo(size.width, size.height * 0.7);

    path.moveTo(size.width * 0.4, 0);
    path.lineTo(size.width * 0.4, size.height);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
