import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../theme/namma_theme.dart';
import '../widgets/namma_components.dart';

class NammaWeatherScreen extends StatefulWidget {
  const NammaWeatherScreen({
    super.key,
    required this.language,
    required this.api,
    this.initialCity = 'Thanjavur',
  });

  final String language;
  final ZenithApiService api;
  final String initialCity;

  @override
  State<NammaWeatherScreen> createState() => _NammaWeatherScreenState();
}

class _NammaWeatherScreenState extends State<NammaWeatherScreen> {
  final TextEditingController _cityCtrl = TextEditingController();
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _weather;
  late String _activeCity;

  static const List<String> _quickCities = [
    'Thanjavur',
    'Madurai',
    'Coimbatore',
    'Trichy',
    'Salem',
    'Chennai',
  ];

  bool get _isTa => widget.language == 'ta';

  @override
  void initState() {
    super.initState();
    _activeCity = widget.initialCity;
    _cityCtrl.text = _activeCity;
    _loadWeather(_activeCity);
  }

  @override
  void dispose() {
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadWeather(String city) async {
    final target = city.trim().isEmpty ? 'Thanjavur' : city.trim();
    setState(() {
      _loading = true;
      _error = null;
      _activeCity = target;
    });
    try {
      final res = await widget.api.getWeather(city: target);
      if (!mounted) return;
      setState(() {
        _weather = res;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = _isTa
            ? 'வானிலை தகவலைப் பெற முடியவில்லை. இணைய இணைப்பை சரிபார்க்கவும்.'
            : 'Unable to fetch live weather. Please check your connection.';
      });
    }
  }

  String _formatDate(String isoDate) {
    final parts = isoDate.split('-');
    if (parts.length != 3) return isoDate;
    return '${parts[2]}/${parts[1]}';
  }

  @override
  Widget build(BuildContext context) {
    final w = _weather;
    final forecast = (w?['forecast'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    return Scaffold(
      backgroundColor: NammaColors.mintBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: NammaColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isTa ? 'நேரடி வானிலை தகவல்' : 'Live Weather & Forecast',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: NammaColors.textDark,
          ),
        ),
        actions: [
          IconButton(
            tooltip: _isTa ? 'புதுப்பி' : 'Refresh',
            icon: const Icon(Icons.refresh_rounded, color: NammaColors.primaryGreen),
            onPressed: () => _loadWeather(_activeCity),
          ),
        ],
      ),
      body: ScreenBackground(
        asset: 'assets/backgrounds/08_agriculture.png',
        child: RefreshIndicator(
        color: NammaColors.primaryGreen,
        onRefresh: () => _loadWeather(_activeCity),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
          children: [
            // Search bar
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityCtrl,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _loadWeather,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: NammaColors.textDark,
                    ),
                    decoration: InputDecoration(
                      hintText: _isTa
                          ? 'ஊர் / மாவட்டம் தேடுங்கள் (எ.கா. தஞ்சாவூர்)'
                          : 'Search village or city (e.g. Thanjavur)',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: NammaColors.textMuted,
                      ),
                      prefixIcon: const Icon(
                        Icons.location_on_outlined,
                        color: NammaColors.primaryGreen,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: NammaColors.hairline),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: NammaColors.hairline),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: NammaColors.primaryGreen,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () => _loadWeather(_cityCtrl.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: NammaColors.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Icon(Icons.search_rounded, size: 22),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Quick city chips
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _quickCities.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final city = _quickCities[idx];
                  final selected =
                      city.toLowerCase() == _activeCity.toLowerCase();
                  return ChoiceChip(
                    label: Text(
                      city,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : NammaColors.textDark,
                      ),
                    ),
                    selected: selected,
                    selectedColor: NammaColors.primaryGreen,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: selected
                          ? NammaColors.primaryGreen
                          : NammaColors.hairline,
                    ),
                    onSelected: (_) {
                      _cityCtrl.text = city;
                      _loadWeather(city);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            if (_loading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: SectionCard(
                  child: Center(
                    child: LoadingState(
                      label: _isTa
                          ? 'வானிலை தகவல் ஏற்றப்படுகிறது...'
                          : 'Loading live weather...',
                      compact: true,
                    ),
                  ),
                ),
              )
            else if (_error != null && w == null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: NammaColors.hairline),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 42,
                      color: NammaColors.textMuted,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: NammaColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => _loadWeather(_activeCity),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NammaColors.primaryGreen,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(_isTa ? 'மீண்டும் முயற்சி' : 'Retry'),
                    ),
                  ],
                ),
              )
            else if (w != null) ...[
              // Hero weather card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: NammaColors.primaryGreen,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: NammaColors.deepEmerald, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              (w['location'] ?? _activeCity).toString(),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            w['live'] == true
                                ? (_isTa ? 'நேரடி' : 'LIVE')
                                : (_isTa ? 'ஆஃப்லைன்' : 'CACHED'),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          (w['emoji'] ?? '⛅').toString(),
                          style: const TextStyle(fontSize: 52),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (w['temperature'] ?? '${w['temp_c']}°C').toString(),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 40,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.05,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _isTa
                                    ? (w['condition_ta'] ?? w['condition'] ?? '')
                                        .toString()
                                    : (w['condition_en'] ?? w['condition'] ?? '')
                                        .toString(),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white.withValues(alpha: 0.95),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _MetricItem(
                            icon: Icons.water_drop_rounded,
                            label: _isTa ? 'ஈரப்பதம்' : 'Humidity',
                            value: '${w['humidity_percent'] ?? '--'}%',
                          ),
                          _MetricItem(
                            icon: Icons.air_rounded,
                            label: _isTa ? 'காற்று' : 'Wind',
                            value: '${w['wind_kmh'] ?? '--'} km/h',
                          ),
                          _MetricItem(
                            icon: Icons.umbrella_rounded,
                            label: _isTa ? 'மழை' : 'Rain',
                            value: '${w['rain_chance'] ?? 0}%',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Farming advisory card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: NammaColors.lightGreen,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.eco_rounded,
                      color: NammaColors.primaryGreen,
                      size: 24,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isTa
                                ? 'விவசாய வானிலை ஆலோசனை'
                                : 'Farming Weather Advisory',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: NammaColors.deepEmerald,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            (_isTa
                                    ? w['farming_tip_ta']
                                    : w['farming_tip_en'])
                                .toString(),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              height: 1.45,
                              color: NammaColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 5-Day Forecast
              if (forecast.isNotEmpty) ...[
                Text(
                  _isTa ? '5 நாள் முன்னறிப்பு' : '5-Day Forecast',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: NammaColors.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                ...forecast.map(
                  (day) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: NammaColors.hairline),
                      boxShadow: NammaShadows.card,
                    ),
                    child: Row(
                      children: [
                        Text(
                          (day['emoji'] ?? '⛅').toString(),
                          style: const TextStyle(fontSize: 26),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _formatDate((day['date'] ?? '').toString()),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: NammaColors.textDark,
                                ),
                              ),
                              Text(
                                _isTa
                                    ? (day['condition_ta'] ?? '').toString()
                                    : (day['condition_en'] ?? '').toString(),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: NammaColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0F2FE),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '💧 ${day['rain_chance'] ?? 0}%',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0369A1),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${(day['temp_max_c'] as num?)?.round() ?? '--'}° / ${(day['temp_min_c'] as num?)?.round() ?? '--'}°',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: NammaColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  const _MetricItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 18),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }
}
