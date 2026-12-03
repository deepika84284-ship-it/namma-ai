import 'package:flutter/material.dart';
import '../widgets/namma_components.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../services/local_db_service.dart';
import '../services/supabase_data_service.dart';
import 'namma_voice_screen.dart';

class NammaChatScreen extends StatefulWidget {
  const NammaChatScreen({
    super.key,
    required this.language,
    required this.isOnline,
    required this.api,
    required this.localDb,
    this.dataService,
    this.initialQuery,
  });

  final String language;
  final bool isOnline;
  final ZenithApiService api;
  final LocalDbService localDb;
  final NammaDataService? dataService;
  final String? initialQuery;

  @override
  State<NammaChatScreen> createState() => _NammaChatScreenState();
}

class _NammaChatScreenState extends State<NammaChatScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final FlutterTts _tts = FlutterTts();
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;
  int? _speakingIndex;

  @override
  void initState() {
    super.initState();
    _initTts();
    _loadInitialMessages();
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _sendMessage(widget.initialQuery!);
    }
  }

  Future<void> _initTts() async {
    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setVolume(1.0);
      await _tts.setSpeechRate(0.48);
      await _tts.setLanguage(widget.language == 'ta' ? 'ta-IN' : 'en-IN');
      _tts.setCompletionHandler(() {
        if (mounted) setState(() => _speakingIndex = null);
      });
      _tts.setErrorHandler((_) {
        if (mounted) setState(() => _speakingIndex = null);
      });
    } catch (_) {}
  }

  void _loadInitialMessages() {
    final isTa = widget.language == 'ta';
    // Match Screen 6 reference: AI Greeting and sample Paddy cultivation query
    _messages.add({
      'isUser': false,
      'text': isTa ? 'வணக்கம்! எப்படி உங்களுக்கு உதவலாம்?' : 'Hello! How can I assist you today?',
      'bullets': <String>[],
      'sources': '',
    });
    _messages.add({
      'isUser': true,
      'text': isTa ? 'நெல் சாகுபடி பற்றி சொல்லுங்கள்.' : 'Tell me about paddy cultivation.',
      'bullets': <String>[],
      'sources': '',
    });
    _messages.add({
      'isUser': false,
      'text': isTa ? 'நெல் சாகுபடிக்கு தேவையானவை:' : 'Paddy cultivation requires:',
      'bullets': isTa
          ? [
              'தரமான சான்று பெற்ற விதைகள்',
              'சரியான நீர் மேலாண்மை (5-10 செ.மீ)',
              'சீரான உர பயன்பாடு (இயற்கை + யூரியா)',
            ]
          : [
              'Good quality certified seeds',
              'Proper water management (5–10 cm)',
              'Balanced fertilizers (Organic + Urea)',
            ],
      'sources': isTa ? 'அரசு வேளாண் துறை போர்டல்' : 'Govt. Agri Portal',
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    _tts.stop();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _speakText(int index, String text) async {
    if (_speakingIndex == index) {
      await _tts.stop();
      setState(() => _speakingIndex = null);
      return;
    }
    setState(() => _speakingIndex = index);
    try {
      final targetLocale = widget.language == 'ta' ? 'ta-IN' : 'en-IN';
      dynamic avail = await _tts.isLanguageAvailable(targetLocale);
      if (avail == true || avail == 1) {
        await _tts.setLanguage(targetLocale);
      } else {
        await _tts.setLanguage('en-US');
      }
      await _tts.speak(text);
    } catch (e) {
      if (mounted) {
        setState(() => _speakingIndex = null);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Audio playback unavailable: $e')),
        );
      }
    }
  }

  Future<void> _sendMessage(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    _ctrl.clear();

    setState(() {
      _messages.add({
        'isUser': true,
        'text': clean,
        'bullets': <String>[],
        'sources': '',
      });
      _isLoading = true;
    });
    _scrollToBottom();

    String replyText = '';
    List<String> bullets = [];
    String sources = 'Govt. Agri Portal';

    if (widget.isOnline) {
      try {
        final res = await widget.api.askNammaAi(
          queryText: clean,
          language: widget.language,
          responseLength: 'simple',
        );
        replyText = res['response_text'] ?? res['reply'] ?? '';
        if (res['sources'] is List && (res['sources'] as List).isNotEmpty) {
          sources = (res['sources'] as List).join(', ');
        }
        // Extract bullet points if response contains lines starting with - or *
        final lines = replyText.split('\n');
        for (var line in lines) {
          final trimmed = line.trim();
          if (trimmed.startsWith('•') || trimmed.startsWith('-') || trimmed.startsWith('*')) {
            bullets.add(trimmed.replaceFirst(RegExp(r'^[•\-\*]\s*'), ''));
          }
        }
      } catch (e) {
        replyText = widget.language == 'ta'
            ? 'மன்னிக்கவும், AI சேவையை இணைக்க முடியவில்லை.'
            : 'Sorry, could not connect to AI service.';
      }
    } else {
      replyText = widget.language == 'ta'
          ? 'ஆஃப்லைன் முறை: நெல் பயிர் மற்றும் அரசு திட்டங்கள் பற்றிய சேமிக்கப்பட்ட தகவல்கள் கிடைக்கின்றன.'
          : 'Offline Mode: Saved crop guidance and welfare schemes are available.';
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
        _messages.add({
          'isUser': false,
          'text': replyText,
          'bullets': bullets,
          'sources': sources,
        });
      });
      _scrollToBottom();
    }

    final dataService = widget.dataService ??
        NammaDataService(api: widget.api, localDb: widget.localDb);
    await dataService.saveChatMessage(
      queryText: clean,
      responseText: replyText,
      isVoice: false,
      language: widget.language,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTa = widget.language == 'ta';

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16834A),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                isTa ? 'AI அரட்டை உதவியாளர்' : 'AI Chat Assistant',
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                widget.isOnline ? 'Online' : 'Offline',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.eco_rounded, color: Color(0xFFC8E6C9)),
            onPressed: () {},
          ),
        ],
      ),
      body: ScreenBackground(
        asset: 'assets/backgrounds/16_ai_chat.png',
        useSafeArea: false,
        child: Column(
        children: [
          // Chat Messages List
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final bool isUser = msg['isUser'] == true;
                return isUser
                    ? _buildUserBubble(msg['text'] ?? '')
                    : _buildAiResponseCard(index, msg);
              },
            ),
          ),

          if (_isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF16834A),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isTa ? 'Namma AI சிந்திக்கிறது...' : 'Namma AI is thinking...',
                    style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),

          // Quick-Question Chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              children: (isTa
                      ? [
                          'நெல் உரம் எப்போது இட வேண்டும்?',
                          'PM-KISAN தகுதி என்ன?',
                          'இன்றைய வானிலை?',
                          '108 அவசர உதவி',
                        ]
                      : [
                          'When to apply paddy fertilizer?',
                          'PM-KISAN eligibility?',
                          'Today weather report?',
                          '108 Emergency help',
                        ])
                  .map(
                    (q) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        backgroundColor: const Color(0xFFDCFCE7),
                        side: const BorderSide(color: Color(0xFFBBF7D0)),
                        label: Text(
                          q,
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0B5328),
                          ),
                        ),
                        onPressed: () => _sendMessage(q),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          // Bottom Message Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F4F1),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: TextField(
                        controller: _ctrl,
                        decoration: InputDecoration(
                          hintText: isTa
                              ? 'தமிழ் அல்லது ஆங்கிலத்தில் கேளுங்கள்...'
                              : 'Ask in Tamil or English...',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 13.5,
                            color: Colors.grey.shade500,
                          ),
                          border: InputBorder.none,
                        ),
                        onSubmitted: (val) => _sendMessage(val),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      if (_ctrl.text.trim().isNotEmpty) {
                        _sendMessage(_ctrl.text);
                      }
                    },
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Color(0xFF16834A),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => NammaVoiceScreen(
                          language: widget.language,
                          api: widget.api,
                          queries: const [],
                          onQuerySent: () async {},
                        ),
                      ),
                    ),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Color(0xFFDCFCE7),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.mic_rounded,
                        color: Color(0xFF15803D),
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  // User Query Bubble (Screen 6 style)
  Widget _buildUserBubble(String text) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16, left: 40),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFE3F2FD),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(4),
          ),
          border: Border.all(color: const Color(0xFFBBDEFB), width: 1),
        ),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF0D47A1),
          ),
        ),
      ),
    );
  }

  // AI Response Card with Robot Avatar, Bullets, Sources, Audio Play, Thumbs Up/Down
  Widget _buildAiResponseCard(int index, Map<String, dynamic> msg) {
    final text = msg['text'] ?? '';
    final List<String> bullets = List<String>.from(msg['bullets'] ?? []);
    final String sources = msg['sources'] ?? '';
    final bool isSpeaking = _speakingIndex == index;

    return Container(
      margin: const EdgeInsets.only(bottom: 18, right: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2EAE4), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/animations/namma_ai_handshake_loading.gif',
                height: 38,
                width: 38,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF172B20),
                  ),
                ),
              ),
            ],
          ),

          if (bullets.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...bullets.map(
              (b) => Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '• ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF16834A),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        b,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          color: const Color(0xFF2C3E50),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 10),

          // Read More -> Link
          Text(
            'Read More ->',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF16834A),
            ),
          ),

          if (sources.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Sources: $sources',
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                color: Colors.grey.shade500,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],

          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF0F4F1)),
          const SizedBox(height: 10),

          // Action buttons: Blue Audio Play button, Thumbs up, Thumbs down, Copy
          Row(
            children: [
              // Blue play audio button
              GestureDetector(
                onTap: () => _speakText(index, '$text ${bullets.join(". ")}'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0288D1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSpeaking ? Icons.stop_rounded : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isSpeaking ? 'Stop' : 'Listen',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // Thumbs up
              IconButton(
                icon: const Icon(Icons.thumb_up_alt_outlined, size: 20, color: Color(0xFF607274)),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Feedback recorded! 👍')),
                  );
                },
              ),

              // Thumbs down
              IconButton(
                icon: const Icon(Icons.thumb_down_alt_outlined, size: 20, color: Color(0xFF607274)),
                onPressed: () {
                  HapticFeedback.lightImpact();
                },
              ),

              // Regenerate
              IconButton(
                icon: const Icon(Icons.refresh_rounded, size: 20, color: Color(0xFF607274)),
                onPressed: () {
                  _sendMessage(
                    widget.language == 'ta'
                        ? 'நெல் சாகுபடி பற்றி சுருக்கமாக மீண்டும் சொல்லுங்கள்'
                        : 'Regenerate paddy cultivation summary',
                  );
                },
              ),

              // Copy
              IconButton(
                icon: const Icon(Icons.copy_rounded, size: 20, color: Color(0xFF607274)),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: '$text\n${bullets.join("\n")}'));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Copied to clipboard!')),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
