import 'package:flutter/material.dart';
import '../widgets/namma_components.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../services/local_db_service.dart';
import '../services/supabase_data_service.dart';

class NammaNotificationsScreen extends StatefulWidget {
  const NammaNotificationsScreen({
    super.key,
    required this.language,
    required this.api,
    this.dataService,
  });

  final String language;
  final ZenithApiService api;
  final NammaDataService? dataService;

  @override
  State<NammaNotificationsScreen> createState() =>
      _NammaNotificationsScreenState();
}

class _NammaNotificationsScreenState extends State<NammaNotificationsScreen> {
  bool _unread = true;
  List<Map<String, dynamic>> _notifications = [];

  NammaDataService get _data =>
      widget.dataService ??
      NammaDataService(api: widget.api, localDb: LocalDbService());

  @override
  void initState() {
    super.initState();
    _notifications = _defaultNotifications();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final rows = await _data.fetchNotifications();
    if (!mounted || rows.isEmpty) return;
    setState(() {
      _notifications = rows.map((r) {
        return {
          'title': (r['title'] ?? 'Update').toString(),
          'title_ta': (r['title_ta'] ?? r['title'] ?? 'அறிவிப்பு').toString(),
          'subtitle': (r['body'] ?? r['subtitle'] ?? '').toString(),
          'subtitle_ta':
              (r['body_ta'] ?? r['body'] ?? r['subtitle_ta'] ?? '').toString(),
          'icon': Icons.notifications_active_outlined,
          'iconColor': const Color(0xFF16834A),
          'iconBg': const Color(0xFFE8F5E9),
        };
      }).toList();
      _unread = rows.any((r) => r['is_read'] == false);
    });
  }

  List<Map<String, dynamic>> _defaultNotifications() => [
    {
      'title': 'New Scheme Update',
      'title_ta': 'புதிய திட்ட அறிவிப்பு',
      'subtitle': 'Check latest details • Today 10:00 AM',
      'subtitle_ta': 'சமீபத்திய விவரங்களைச் சரிபார்க்கவும் • இன்று 10:00 AM',
      'icon': Icons.wb_sunny_outlined,
      'iconColor': const Color(0xFFFB8C00),
      'iconBg': const Color(0xFFFFF3E0),
    },
    {
      'title': 'Weather Alert',
      'title_ta': 'வானிலை எச்சரிக்கை',
      'subtitle': 'Heavy Rain Expected • Today 08:30 AM',
      'subtitle_ta': 'கனமழை எதிர்பார்க்கப்படுகிறது • இன்று 08:30 AM',
      'icon': Icons.cloud_outlined,
      'iconColor': const Color(0xFF0288D1),
      'iconBg': const Color(0xFFE1F5FE),
    },
    {
      'title': 'AI Response Ready',
      'title_ta': 'AI பதில் தயார்',
      'subtitle': 'View your answer • Yesterday',
      'subtitle_ta': 'உங்கள் பதிலைப் பார்க்கவும் • நேற்று',
      'icon': Icons.smart_toy_outlined,
      'iconColor': const Color(0xFF16834A),
      'iconBg': const Color(0xFFE8F5E9),
    },
  ];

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
          isTa ? 'அறிவிப்புகள்' : 'Notifications',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF13221A),
          ),
        ),
      ),
      body: ScreenBackground(
        asset: 'assets/backgrounds/24_notifications.png',
        useSafeArea: false,
        child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Opacity(
              opacity: 0.9,
              child: Image.asset(
                'assets/backgrounds/06_home.png',
                height: 140,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              children: [
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _notifications.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final notif = _notifications[index];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: const Color(0xFFE7F2EB), width: 1),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: notif['iconBg'] as Color,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              notif['icon'] as IconData,
                              color: notif['iconColor'] as Color,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isTa ? notif['title_ta'] : notif['title'],
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF13221A),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isTa
                                      ? notif['subtitle_ta']
                                      : notif['subtitle'],
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: const Color(0xFF4C6356),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_unread && index < 2)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFF16A34A),
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
                // Soft Green "Mark All as Read" Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () async {
                      setState(() => _unread = false);
                      await _data.markAllNotificationsRead();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isTa
                                ? 'அனைத்து அறிவிப்புகளும் படிக்கப்பட்டதாக குறிக்கப்பட்டன'
                                : 'All notifications marked as read',
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFFE7F8ED),
                      foregroundColor: const Color(0xFF0B5D2B),
                      side: const BorderSide(
                          color: Color(0xFFCCE9D7), width: 1.2),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _unread
                          ? (isTa
                              ? 'அனைத்தையும் படித்ததாகக் குறிக்கவும்'
                              : 'Mark All as Read')
                          : (isTa
                              ? 'அனைத்தும் படிக்கப்பட்டது ✓'
                              : 'All Notifications Read ✓'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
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
    );
  }
}
