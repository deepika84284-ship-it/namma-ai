import 'package:flutter/material.dart';
import '../widgets/namma_components.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../services/local_db_service.dart';
import '../services/supabase_data_service.dart';

class NammaHistoryScreen extends StatefulWidget {
  const NammaHistoryScreen({
    super.key,
    required this.language,
    required this.api,
    this.dataService,
    this.onSelectQuery,
  });

  final String language;
  final ZenithApiService api;
  final NammaDataService? dataService;
  final ValueChanged<String>? onSelectQuery;

  @override
  State<NammaHistoryScreen> createState() => _NammaHistoryScreenState();
}

class _NammaHistoryScreenState extends State<NammaHistoryScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _historyItems = [];
  bool _isLoading = true;
  String _filter = '';

  NammaDataService get _data =>
      widget.dataService ??
      NammaDataService(api: widget.api, localDb: LocalDbService());

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final rows = await _data.fetchChatHistory();
    if (!mounted) return;
    final isTa = widget.language == 'ta';
    setState(() {
      _historyItems = rows.isNotEmpty
          ? rows
              .map((r) => {
                    'id': r['id'] ?? r['query_text'].hashCode,
                    'tag': (r['category'] ?? 'AI').toString(),
                    'title': (r['query_text'] ?? r['title'] ?? '').toString(),
                    'time': (r['created_at'] ?? (isTa ? 'சமீபத்தில்' : 'Recent'))
                        .toString()
                        .split('T')
                        .first,
                  })
              .toList()
          : [
              {
                'id': 1,
                'tag': 'Agri',
                'title': isTa ? 'நெல் சாகுபடி குறிப்புகள்' : 'Paddy cultivation tips',
                'time': isTa ? 'இன்று, 09:30 AM' : 'Today, 09:30 AM',
              },
              {
                'id': 2,
                'tag': 'Govt',
                'title': isTa ? 'அரசு நலத்திட்டங்கள்' : 'Government schemes',
                'time': isTa ? 'நேற்று, 07:15 PM' : 'Yesterday, 07:15 PM',
              },
            ];
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _deleteItem(dynamic id) async {
    await _data.deleteChatHistoryItem(id);
    if (!mounted) return;
    setState(() {
      _historyItems.removeWhere((item) => item['id'] == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.language == 'ta'
              ? 'அரட்டை வரலாற்றிலிருந்து நீக்கப்பட்டது'
              : 'Chat removed from history',
        ),
      ),
    );
  }

  Future<void> _clearAllHistory() async {
    final isTa = widget.language == 'ta';
    await _data.clearChatHistory();
    if (!mounted) return;
    setState(() {
      _historyItems.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isTa ? 'அனைத்து வரலாறும் அழிக்கப்பட்டது' : 'All chat history cleared',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTa = widget.language == 'ta';
    final filtered = _historyItems.where((item) {
      final title = item['title'].toString().toLowerCase();
      return title.contains(_filter.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded,
                    color: Color(0xFF172B20)),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Text(
          isTa ? 'அரட்டை வரலாறு' : 'Chat History',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF172B20),
          ),
        ),
      ),
      body: ScreenBackground(
        asset: 'assets/backgrounds/17_history.png',
        useSafeArea: false,
        scrimOpacity: 0.48,
        child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 90),
        child: Column(
          children: [
            // Search Chats Input Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2EAE4), width: 1.2),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search_rounded, color: Colors.grey, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: isTa
                            ? 'அரட்டைகளைத் தேடுக...'
                            : 'Search chats...',
                        hintStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: Colors.grey.shade400,
                        ),
                        border: InputBorder.none,
                      ),
                      onChanged: (val) => setState(() => _filter = val),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // History List
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF16834A),
                      ),
                    )
                  : filtered.isEmpty
                  ? Center(
                      child: Text(
                        isTa ? 'வரலாறு ஏதுமில்லை' : 'No history found',
                        style: GoogleFonts.plusJakartaSans(color: Colors.grey),
                      ),
                    )
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                                color: const Color(0xFFE8ECE9), width: 1),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCFCE7),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  item['tag'] ?? 'AI',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF15803D),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    if (widget.onSelectQuery != null) {
                                      widget.onSelectQuery!(item['title']);
                                    }
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['title'],
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF172B20),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item['time'],
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.grey,
                                  size: 20,
                                ),
                                onPressed: () => _deleteItem(item['id']),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),

            if (_historyItems.isNotEmpty) ...[
              const SizedBox(height: 12),
              // Soft Red "Clear History" Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _clearAllHistory,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFFFEF2F2),
                    foregroundColor: const Color(0xFFB91C1C),
                    side: const BorderSide(color: Color(0xFFFECACA), width: 1.2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.delete_sweep_rounded, size: 20),
                  label: Text(
                    isTa ? 'வரலாற்றை அழி' : 'Clear History',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      ),
    );
  }
}
