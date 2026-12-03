import 'package:flutter/material.dart';
import '../widgets/namma_components.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class NammaHelplinesScreen extends StatelessWidget {
  const NammaHelplinesScreen({
    super.key,
    required this.language,
  });

  final String language;

  @override
  Widget build(BuildContext context) {
    final isTa = language == 'ta';
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          isTa ? 'உதவி எண்கள்' : 'Emergency Helplines',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: const Color(0xFF172B20)),
        ),
      ),
      body: ScreenBackground(
        asset: 'assets/backgrounds/07_profile.png',
        useSafeArea: false,
        child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildCard('108', isTa ? 'அவசர ஆம்புலன்ஸ் உதவி' : 'Emergency Ambulance', Icons.medical_services_rounded, Colors.red),
          const SizedBox(height: 12),
          _buildCard('1551', isTa ? 'கிசான் உழவர் உதவி மையம்' : 'Kisan Farmer Call Centre', Icons.eco_rounded, Colors.green),
          const SizedBox(height: 12),
          _buildCard('181', isTa ? 'மகளிர் உதவி எண்' : 'Women Helpline TN', Icons.female_rounded, const Color(0xFF0F766E)),
          const SizedBox(height: 12),
          _buildCard('104', isTa ? '24x7 மருத்துவ ஆலோசனை' : 'Medical Advice Helpline', Icons.health_and_safety_rounded, Colors.blue),
        ],
      ),
      ),
    );
  }

  Future<void> _dialNumber(BuildContext context, String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return;
      }
    } catch (_) {}
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            language == 'ta'
                ? 'அழைப்பு எண்: $number'
                : 'Dial helpline: $number',
          ),
        ),
      );
    }
  }

  Widget _buildCard(String number, String title, IconData icon, Color color) {
    return Builder(
      builder: (context) => InkWell(
        onTap: () => _dialNumber(context, number),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE8ECE9)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
                    Text(number, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
                  ],
                ),
              ),
              const Icon(Icons.phone_in_talk_rounded, color: Color(0xFF16834A)),
            ],
          ),
        ),
      ),
    );
  }
}

class NammaProfileScreen extends StatelessWidget {
  const NammaProfileScreen({
    super.key,
    required this.language,
    required this.isOnline,
    required this.user,
    required this.offlineCount,
    required this.onLanguageChanged,
    required this.onSignOut,
    this.onOpenHistory,
    this.onOpenSaved,
  });

  final String language;
  final bool isOnline;
  final Map<String, dynamic> user;
  final int offlineCount;
  final ValueChanged<String> onLanguageChanged;
  final Future<void> Function() onSignOut;
  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenSaved;

  @override
  Widget build(BuildContext context) {
    final isTa = language == 'ta';

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF5),
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFDCFCE7), Color(0xFFE0F2FE)],
            ),
          ),
        ),
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF172B20)),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Text(
          isTa ? 'சுயவிவரம்' : 'Profile',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B20),
          ),
        ),
      ),
      body: ScreenBackground(
        asset: 'assets/backgrounds/07_profile.png',
        useSafeArea: false,
        child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Column(
          children: [
            const SizedBox(height: 10),

            // Portrait Avatar of M Deepika (avatar-deepika.png)
            Center(
              child: Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFDCFCE7),
                  border: Border.all(color: const Color(0xFF16A34A), width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/branding/namma_ai_mascot_transparent.png',
                    width: 92,
                    height: 92,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Name from user profile
            Text(
              (user['full_name'] ?? user['name'] ?? 'M Deepika').toString(),
              style: GoogleFonts.poppins(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF172B20),
              ),
            ),
            const SizedBox(height: 2),

            // Email / phone from user profile
            Text(
              (user['email_or_phone'] ?? user['email'] ?? 'deepika@gmail.com').toString(),
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isOnline ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                isOnline
                    ? (isTa ? 'ஆன்லைன் • $offlineCount ஆஃப்லைன் பதிவுகள்' : 'Online • $offlineCount cached')
                    : (isTa ? 'ஆஃப்லைன் • $offlineCount பதிவுகள்' : 'Offline • $offlineCount cached'),
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: isOnline ? const Color(0xFF16834A) : const Color(0xFFE65100),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // Profile Options Menu (Screen 19 style)
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE8ECE9), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                children: [
                  // 1. My History
                  _buildMenuItem(
                    icon: Icons.history_rounded,
                    label: isTa ? 'என் வரலாறு' : 'My History',
                    onTap: onOpenHistory ?? () {},
                  ),
                  const Divider(height: 1, indent: 56, color: Color(0xFFF0F4F1)),

                  // 2. Saved Info
                  _buildMenuItem(
                    icon: Icons.bookmark_border_rounded,
                    label: isTa ? 'சேமிக்கப்பட்ட தகவல்' : 'Saved Info',
                    onTap: onOpenSaved ?? () {},
                  ),
                  const Divider(height: 1, indent: 56, color: Color(0xFFF0F4F1)),

                  // 3. App Settings
                  _buildMenuItem(
                    icon: Icons.settings_outlined,
                    label: isTa ? 'செயலி அமைப்புகள்' : 'App Settings',
                    onTap: () {
                      _showSettingsDialog(context);
                    },
                  ),
                  const Divider(height: 1, indent: 56, color: Color(0xFFF0F4F1)),

                  // 4. Help & Support
                  _buildMenuItem(
                    icon: Icons.help_outline_rounded,
                    label: isTa ? 'உதவி & ஆதரவு' : 'Help & Support',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isTa
                                ? 'Namma AI ஆதரவு எண்: 1800-425-1551 (இலவசம்)'
                                : 'Namma AI Toll-Free Support: 1800-425-1551',
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 56, color: Color(0xFFF0F4F1)),

                  // 5. About Namma AI
                  _buildMenuItem(
                    icon: Icons.info_outline_rounded,
                    label: isTa ? 'Namma AI பற்றி' : 'About Namma AI',
                    onTap: () {
                      _showAboutDialog(context);
                    },
                  ),
                  const Divider(height: 1, indent: 56, color: Color(0xFFF0F4F1)),

                  // 6. Logout (in red)
                  _buildMenuItem(
                    icon: Icons.logout_rounded,
                    label: isTa ? 'வெளியேறு' : 'Logout',
                    isDestructive: true,
                    onTap: onSignOut,
                  ),
                ],
              ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Namma AI • Ask • Learn • Grow',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF12803C),
              ),
            ),
            const SizedBox(height: 84),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? const Color(0xFFE53935) : const Color(0xFF172B20),
        size: 22,
      ),
      title: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
          color: isDestructive ? const Color(0xFFE53935) : const Color(0xFF172B20),
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14,
        color: isDestructive ? const Color(0xFFE53935) : Colors.grey.shade400,
      ),
      onTap: onTap,
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('App Settings', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Language / மொழி'),
              subtitle: Text(language == 'ta' ? 'தமிழ்' : 'English'),
              trailing: const Icon(Icons.language_rounded, color: Color(0xFF16834A)),
              onTap: () {
                onLanguageChanged(language == 'ta' ? 'en' : 'ta');
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Done', style: TextStyle(color: Color(0xFF16834A))),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Namma AI', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: const Color(0xFF16834A))),
        content: Text(
          'Version 2.0.0\nRural Accessible Multimodal AI Assistant powered by Google Gemini and Offline Local SQLite engine.',
          style: GoogleFonts.poppins(fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK', style: TextStyle(color: Color(0xFF16834A))),
          ),
        ],
      ),
    );
  }
}
