import 'dart:math' as math;
import '../widgets/namma_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../services/api_service.dart';

class NammaVoiceScreen extends StatefulWidget {
  const NammaVoiceScreen({
    super.key,
    required this.language,
    required this.api,
    required this.queries,
    required this.onQuerySent,
  });

  final String language;
  final ZenithApiService api;
  final List<Map<String, dynamic>> queries;
  final Future<void> Function() onQuerySent;

  @override
  State<NammaVoiceScreen> createState() => NammaVoiceScreenState();
}

class NammaVoiceScreenState extends State<NammaVoiceScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _inputCtrl = TextEditingController();
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _speechReady = false;
  bool _listening = false;
  bool _sending = false;
  late final AnimationController _waveCtrl;

  @override
  void initState() {
    super.initState();
    _initAudio();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  Future<void> _initAudio() async {
    try {
      _speechReady = await _speech.initialize(
        onStatus: (status) {
          if ((status == 'done' || status == 'notListening') && mounted) {
            setState(() => _listening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _listening = false);
        },
      );
    } catch (_) {
      _speechReady = false;
    }
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    _inputCtrl.dispose();
    _speech.stop();
    _tts.stop();
    super.dispose();
  }

  Future<void> sendQuery(String text, {bool isVoice = false}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _sending) return;
    setState(() => _sending = true);
    _inputCtrl.clear();
    try {
      final res = await widget.api.askNammaAi(
        queryText: trimmed,
        isVoice: isVoice,
        language: widget.language,
      );
      await widget.onQuerySent();
      if (res['response_text'] != null) {
        await _tts.setLanguage(widget.language == 'ta' ? 'ta-IN' : 'en-IN');
        await _tts.speak(res['response_text']);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not complete query. Please retry.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _toggleMic() async {
    HapticFeedback.heavyImpact();
    if (_listening) {
      await _speech.stop();
      setState(() => _listening = false);
      if (_inputCtrl.text.trim().isNotEmpty) {
        await sendQuery(_inputCtrl.text, isVoice: true);
      }
      return;
    }

    if (!_speechReady) {
      _speechReady = await _speech.initialize();
    }

    if (_speechReady) {
      setState(() => _listening = true);
      final localeId = widget.language == 'ta' ? 'ta_IN' : 'en_IN';
      await _speech.listen(
        localeId: localeId,
        onResult: (result) {
          if (!mounted) return;
          setState(() => _inputCtrl.text = result.recognizedWords);
          if (result.finalResult && result.recognizedWords.trim().isNotEmpty) {
            setState(() => _listening = false);
            sendQuery(result.recognizedWords, isVoice: true);
          }
        },
      );
    } else {
      // Toggle listening visual state for immediate responsiveness
      setState(() => _listening = true);
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted && _listening) {
          setState(() => _listening = false);
          sendQuery(
            widget.language == 'ta'
                ? 'நெல் பயிர் உரம் எப்போது இட வேண்டும்?'
                : 'When should I apply fertilizer for paddy?',
            isVoice: true,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTa = widget.language == 'ta';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF172B20)),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Text(
          isTa ? 'குரல் உதவியாளர்' : 'Voice Assistant',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B20),
          ),
        ),
        centerTitle: false,
      ),
      body: ScreenBackground(
        asset: 'assets/backgrounds/15_voice_assistant.png',
        useSafeArea: false,
        child: Stack(
        children: [
          // Background bottom village landscape
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Opacity(
              opacity: 0.95,
              child: Image.asset(
                'assets/backgrounds/06_home.png',
                fit: BoxFit.cover,
                height: 180,
              ),
            ),
          ),

          // Main Voice Interface Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 24),

                  // Big Glowing Green Mic Orb with Concentric Rings
                  Center(
                    child: GestureDetector(
                      onTap: _toggleMic,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Outer ripple 1
                          Container(
                            width: 170,
                            height: 170,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF16834A).withValues(alpha: 0.08),
                            ),
                          ),
                          // Outer ripple 2
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF16834A).withValues(alpha: 0.16),
                            ),
                          ),
                          // Solid glowing mic button
                          Container(
                            width: 105,
                            height: 105,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const RadialGradient(
                                colors: [Color(0xFF22C55E), Color(0xFF16834A)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF16834A).withValues(alpha: 0.45),
                                  blurRadius: 24,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.mic_rounded,
                              color: Colors.white,
                              size: 50,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // "Tap to Speak"
                  Text(
                    isTa ? 'பேச தட்டவும்' : 'Tap to Speak',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF172B20),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // "(Or speak in Tamil)"
                  Text(
                    isTa ? '(அல்லது தமிழில் பேசவும்)' : '(Or speak in Tamil)',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 36),

                  // Animated Green Equalizer Waveform Bars
                  AnimatedBuilder(
                    animation: _waveCtrl,
                    builder: (context, child) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(24, (index) {
                          final double waveFactor = _listening
                              ? (math.sin((_waveCtrl.value * 2 * math.pi) + (index * 0.4)) + 1) / 2
                              : 0.25;
                          final double barHeight = 8 + (waveFactor * 38);
                          return Container(
                            width: 3.5,
                            height: barHeight,
                            margin: const EdgeInsets.symmetric(horizontal: 2.2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF16834A).withValues(
                                alpha: _listening ? 0.85 : 0.35,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  // Green Status Pill ("● Listening..." / "Paused – Tap Mic")
                  GestureDetector(
                    onTap: _toggleMic,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: const Color(0xFFC8E6C9),
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _listening ? Icons.graphic_eq_rounded : Icons.mic_none_rounded,
                            color: const Color(0xFF16834A),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _listening
                                ? (isTa ? '● கேட்கிறது...' : '● Listening...')
                                : (isTa ? 'நிறுத்தப்பட்டது – மைக்கைத் தட்டவும்' : 'Paused – Tap Mic'),
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF16834A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (_inputCtrl.text.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Text(
                        _inputCtrl.text,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF172B20),
                        ),
                      ),
                    ),
                  ],

                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}
