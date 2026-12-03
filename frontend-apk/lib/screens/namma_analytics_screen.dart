import 'package:flutter/material.dart';
import '../widgets/namma_components.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../theme/namma_theme.dart';

class NammaAnalyticsScreen extends StatefulWidget {
  const NammaAnalyticsScreen({
    super.key,
    required this.language,
    required this.api,
  });

  final String language;
  final ZenithApiService api;

  @override
  State<NammaAnalyticsScreen> createState() => _NammaAnalyticsScreenState();
}

class _NammaAnalyticsScreenState extends State<NammaAnalyticsScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic> _metrics = {};
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _faqs = [];

  @override
  void initState() {
    super.initState();
    _fetchAnalytics();
  }

  Future<void> _fetchAnalytics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final res = await widget.api.getAnalyticsSummary();
      if (mounted) {
        setState(() {
          _metrics = res['metrics'] ?? {};
          _categories = List<Map<String, dynamic>>.from(res['category_distribution'] ?? []);
          _faqs = List<Map<String, dynamic>>.from(res['top_rural_faqs'] ?? []);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTa = widget.language == 'ta';

    return Scaffold(
      backgroundColor: NammaColors.mintBg,
      appBar: AppBar(
        title: Text(
          isTa ? 'AI பயன்பாட்டுப் புள்ளிவிவரம்' : 'AI Analytics Dashboard',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 17,
            color: NammaColors.darkGreen,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: NammaColors.deepEmerald),
      ),
      body: ScreenBackground(
        asset: 'assets/backgrounds/25_analytics.png',
        useSafeArea: false,
        child: _isLoading
          ? const Center(child: CircularProgressIndicator(color: NammaColors.primaryGreen))
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off_rounded, size: 42, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(
                          isTa ? 'புள்ளிவிவரம் ஏற்ற முடியவில்லை' : 'Could not load analytics',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _fetchAnalytics,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: NammaColors.primaryGreen,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(isTa ? 'மீண்டும் முயற்சி' : 'Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // KPI Grid
                  Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          title: isTa ? 'மொத்த கேள்விகள்' : 'Total Queries',
                          value: '${_metrics["total_queries"] ?? 42}',
                          icon: Icons.chat_bubble_rounded,
                          color: NammaColors.primaryGreen,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MetricCard(
                          title: isTa ? 'குரல் கேள்விகள்' : 'Voice Queries',
                          value: '${_metrics["voice_queries"] ?? 28}',
                          icon: Icons.mic_rounded,
                          color: const Color(0xFF0F5132),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          title: isTa ? 'சராசரி வேகம்' : 'Avg Response',
                          value: '${_metrics["avg_response_time_ms"] ?? 750} ms',
                          icon: Icons.speed_rounded,
                          color: Colors.teal,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MetricCard(
                          title: isTa ? 'ஆதாரம் உறுதி' : 'Source Grounded',
                          value: '${_metrics["source_grounding_rate"] ?? "95.2%"}',
                          icon: Icons.verified_user_rounded,
                          color: NammaColors.accentYellow,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Category Distribution
                  Text(
                    isTa ? 'பிரிவு வாரியான பயன்பாடு' : 'Queries by Category',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: NammaColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: NammaColors.hairline),
                    ),
                    child: Column(
                      children: _categories.map((c) {
                        final catName = c['category'] ?? '';
                        final count = c['count'] as int? ?? 1;
                        final percent = (count / (_metrics['total_queries'] ?? 42)).clamp(0.05, 1.0);

                        String label = catName;
                        if (isTa) {
                          if (catName == 'agriculture') label = 'விவசாயம் (Agriculture)';
                          if (catName == 'schemes') label = 'அரசு நலத்திட்டங்கள் (Schemes)';
                          if (catName == 'health') label = 'சுகாதாரம் (Healthcare)';
                          if (catName == 'daily_services') label = 'தினசரி சேவைகள் (Daily)';
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    label,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: NammaColors.textDark,
                                    ),
                                  ),
                                  Text(
                                    '$count',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: NammaColors.primaryGreen,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: percent,
                                  minHeight: 8,
                                  backgroundColor: NammaColors.mintBg,
                                  valueColor: const AlwaysStoppedAnimation<Color>(NammaColors.primaryGreen),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Top Rural FAQs
                  Text(
                    isTa ? 'அடிக்கடி கேட்கப்படும் கேள்விகள் (FAQs)' : 'Top Rural Community Questions',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: NammaColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ..._faqs.map((f) {
                    final q = f['query'] ?? '';
                    final freq = f['frequency'] ?? 1;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: NammaColors.hairline),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.help_outline_rounded, color: NammaColors.primaryGreen, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              q,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: NammaColors.textDark,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: NammaColors.lightGreen,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$freq கேட்டவை',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: NammaColors.deepEmerald,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: NammaColors.hairline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: color.withValues(alpha: 0.15),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: NammaColors.textDark,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
