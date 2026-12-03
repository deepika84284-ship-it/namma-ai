import 'package:flutter/material.dart';
import '../widgets/namma_components.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../services/local_db_service.dart';
import '../services/supabase_data_service.dart';

class NammaSavedScreen extends StatefulWidget {
  const NammaSavedScreen({
    super.key,
    required this.language,
    required this.api,
    this.dataService,
  });

  final String language;
  final ZenithApiService api;
  final NammaDataService? dataService;

  @override
  State<NammaSavedScreen> createState() => _NammaSavedScreenState();
}

class _NammaSavedScreenState extends State<NammaSavedScreen> {
  String _activeFilter = 'All';
  bool _isLoading = true;
  List<Map<String, dynamic>> _items = [];

  NammaDataService get _data =>
      widget.dataService ??
      NammaDataService(api: widget.api, localDb: LocalDbService());

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    setState(() => _isLoading = true);
    final fetched = await _data.fetchSavedItems();
    if (!mounted) return;
    setState(() {
      _items = fetched.isNotEmpty ? fetched : _defaultOfflineItems();
      _isLoading = false;
    });
  }

  List<Map<String, dynamic>> _defaultOfflineItems() {
    final isTa = widget.language == 'ta';
    return [
      {
        'id': 'default_1',
        'title': isTa ? 'இயற்கை விவசாயக் குறிப்புகள்' : 'Organic Farming Tips',
        'date': isTa ? 'ஆஃப்லைன் வழிகாட்டி' : 'Offline Guide',
        'category': 'Agriculture',
      },
      {
        'id': 'default_2',
        'title': isTa ? 'PM கிசான் திட்டம்' : 'PM Kisan Scheme',
        'date': isTa ? 'ஆஃப்லைன் வழிகாட்டி' : 'Offline Guide',
        'category': 'Schemes',
      },
      {
        'id': 'default_3',
        'title': isTa ? 'சுகாதாரக் குறிப்புகள்' : 'Health Tips',
        'date': isTa ? 'ஆஃப்லைன் வழிகாட்டி' : 'Offline Guide',
        'category': 'Health',
      },
    ];
  }

  Future<void> _deleteItem(dynamic id) async {
    await _data.deleteSavedItem(id);
    if (!mounted) return;
    setState(() {
      _items.removeWhere((e) => e['id'] == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.language == 'ta'
              ? 'சேமிக்கப்பட்ட தகவல் நீக்கப்பட்டது'
              : 'Saved item removed',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTa = widget.language == 'ta';

    final List<Map<String, dynamic>> items = _items.map((raw) {
      final cat = (raw['category'] ?? 'Agriculture').toString();
      IconData icon = Icons.eco_rounded;
      Color iconColor = const Color(0xFF16834A);
      Color iconBg = const Color(0xFFE8F5E9);
      if (cat == 'Schemes') {
        icon = Icons.account_balance_rounded;
        iconColor = const Color(0xFF0F766E);
        iconBg = const Color(0xFFCCFBF1);
      } else if (cat == 'Health') {
        icon = Icons.favorite_rounded;
        iconColor = const Color(0xFF15803D);
        iconBg = const Color(0xFFDCFCE7);
      }
      return {
        ...raw,
        'title': isTa ? (raw['title_ta'] ?? raw['title'] ?? '') : (raw['title'] ?? ''),
        'date': (raw['date'] ??
                (raw['created_at'] != null
                    ? raw['created_at'].toString().split('T').first
                    : (isTa ? 'சேமிக்கப்பட்டது' : 'Saved')))
            .toString(),
        'category': cat,
        'icon': icon,
        'iconColor': iconColor,
        'iconBg': iconBg,
      };
    }).toList();

    final filtered = _activeFilter == 'All'
        ? items
        : items.where((i) => i['category'] == _activeFilter).toList();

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
          isTa ? 'சேமிக்கப்பட்ட தகவல்' : 'Saved Information',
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
        child: Stack(
        children: [
          // Bottom rural landscape
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Opacity(
              opacity: 0.9,
              child: Image.asset(
                'assets/backgrounds/06_home.png',
                fit: BoxFit.cover,
                height: 140,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Filter Chips Row: All, Agriculture, Schemes (Overflow-safe)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('All', isTa ? 'அனைத்தும்' : 'All'),
                      const SizedBox(width: 10),
                      _buildFilterChip('Agriculture', isTa ? 'விவசாயம்' : 'Agriculture'),
                      const SizedBox(width: 10),
                      _buildFilterChip('Schemes', isTa ? 'திட்டங்கள்' : 'Schemes'),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Saved Cards List
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                              color: Color(0xFF16834A)))
                      : filtered.isEmpty
                          ? Center(
                              child: Text(
                                isTa
                                    ? 'சேமிக்கப்பட்ட தகவல்கள் இல்லை'
                                    : 'No saved items yet',
                                style: GoogleFonts.poppins(
                                    color: Colors.grey.shade600),
                              ),
                            )
                          : ListView.separated(
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final item = filtered[index];
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                        color: const Color(0xFFE8ECE9),
                                        width: 1),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.02),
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
                                          color: item['iconBg'] as Color,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: Icon(
                                          item['icon'] as IconData,
                                          color: item['iconColor'] as Color,
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item['title'].toString(),
                                              style: GoogleFonts.poppins(
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.w600,
                                                color:
                                                    const Color(0xFF172B20),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              item['date'].toString(),
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                color: Colors.grey.shade500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            color: Colors.grey,
                                            size: 20),
                                        onPressed: () =>
                                            _deleteItem(item['id']),
                                      ),
                                    ],
                                  ),
                                );
                              },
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

  Widget _buildFilterChip(String key, String label) {
    final bool isSelected = _activeFilter == key;
    return GestureDetector(
      onTap: () => setState(() => _activeFilter = key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF16834A) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF16834A) : const Color(0xFFE2EAE4),
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF172B20),
          ),
        ),
      ),
    );
  }
}
