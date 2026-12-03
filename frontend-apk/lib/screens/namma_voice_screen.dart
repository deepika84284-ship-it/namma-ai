import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../services/api_service.dart';
import '../widgets/namma_components.dart';

enum _TtsState { stopped, playing, paused }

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
  int _recordSeconds = 0;
  Timer? _recordTimer;
  String? _voiceError;
  String? _lastQuery;
  String? _lastResponse;
  _TtsState _ttsState = _TtsState.stopped;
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
            _stopRecordTimer();
            setState(() => _listening = false);
          }
        },
        onError: (err) {
          _stopRecordTimer();
          if (mounted) {
            setState(() {
              _listening = false;
              _voiceError = _friendlySpeechError(err.errorMsg);
            });
          }
        },
      );
    } catch (_) {
      _speechReady = false;
    }

    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setVolume(1.0);
      await _tts.setSpeechRate(0.48);
      await _tts.setPitch(1.0);
      _tts.setStartHandler(() {
        if (mounted) setState(() => _ttsState = _TtsState.playing);
      });
      _tts.setCompletionHandler(() {
        if (mounted) setState(() => _ttsState = _TtsState.stopped);
      });
      _tts.setPauseHandler(() {
        if (mounted) setState(() => _ttsState = _TtsState.paused);
      });
      _tts.setContinueHandler(() {
        if (mounted) setState(() => _ttsState = _TtsState.playing);
      });
      _tts.setCancelHandler(() {
        if (mounted) setState(() => _ttsState = _TtsState.stopped);
      });
      _tts.setErrorHandler((msg) {
        if (mounted) {
          setState(() => _ttsState = _TtsState.stopped);
        }
      });
    } catch (_) {}
  }

  String _friendlySpeechError(String code) {
    final isTa = widget.language == 'ta';
    if (code.contains('permission')) {
      return isTa
          ? 'மைக்ரோஃபோன் அனுமதி மறுக்கப்பட்டது. Settings-ல் அனுமதி அளிக்கவும்.'
          : 'Microphone permission denied. Please allow microphone access in Settings.';
    }
    if (code.contains('no_match')) {
      return isTa
          ? 'குரல் தெளிவாகக் கேட்கவில்லை. மீண்டும் பேசவும் அல்லது கீழே தட்டச்சு செய்யவும்.'
          : 'Could not hear clearly. Tap mic to retry or edit text below.';
    }
    return isTa
        ? 'பேச்சு அங்கீகாரப் பிழை ($code). கீழே தட்டச்சு செய்து அனுப்பலாம்.'
        : 'Speech recognition error ($code). You can type or edit below.';
  }

  void _startRecordTimer() {
    _recordTimer?.cancel();
    _recordSeconds = 0;
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _listening) {
        setState(() => _recordSeconds++);
      }
    });
  }

  void _stopRecordTimer() {
    _recordTimer?.cancel();
    _recordTimer = null;
  }

  String _formatDuration(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  void dispose() {
    _stopRecordTimer();
    _waveCtrl.dispose();
    _inputCtrl.dispose();
    try {
      _speech.stop();
    } catch (_) {}
    try {
      _tts.stop();
    } catch (_) {}
    super.dispose();
  }

  Future<void> _speakResponse(String text) async {
    if (text.trim().isEmpty) return;
    final isTa = widget.language == 'ta';
    try {
      final targetLocale = isTa ? 'ta-IN' : 'en-IN';
      dynamic avail = await _tts.isLanguageAvailable(targetLocale);
      if (avail == true || avail == 1) {
        await _tts.setLanguage(targetLocale);
      } else {
        final fallback = isTa ? 'ta' : 'en-US';
        dynamic fbAvail = await _tts.isLanguageAvailable(fallback);
        if (fbAvail == true || fbAvail == 1) {
          await _tts.setLanguage(fallback);
        } else {
          await _tts.setLanguage('en-US');
          if (mounted && isTa) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'தமிழ் TTS குரல் தொகுப்பு சாதனத்தில் இல்லை. இயல்புநிலை குரலில் படிக்கப்படுகிறது.',
                ),
              ),
            );
          }
        }
      }
      setState(() => _ttsState = _TtsState.playing);
      await _tts.speak(text);
    } catch (e) {
      if (mounted) {
        setState(() => _ttsState = _TtsState.stopped);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isTa
                  ? 'குரல் வாசிப்பு கிடைக்கவில்லை: $e'
                  : 'Text-to-Speech unavailable: $e',
            ),
          ),
        );
      }
    }
  }

  Future<void> _pauseOrResumeTts() async {
    try {
      if (_ttsState == _TtsState.playing) {
        await _tts.pause();
        if (mounted) setState(() => _ttsState = _TtsState.paused);
      } else if (_ttsState == _TtsState.paused || _ttsState == _TtsState.stopped) {
        if (_lastResponse != null) {
          await _speakResponse(_lastResponse!);
        }
      }
    } catch (_) {}
  }

  Future<void> _stopTts() async {
    try {
      await _tts.stop();
    } catch (_) {}
    if (mounted) setState(() => _ttsState = _TtsState.stopped);
  }

  Future<void> sendQuery(String text, {bool isVoice = true}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _sending) return;
    if (_listening) {
      await _speech.stop();
      _stopRecordTimer();
      setState(() => _listening = false);
    }
    setState(() {
      _sending = true;
      _voiceError = null;
      _lastQuery = trimmed;
    });
    try {
      final res = await widget.api.askNammaAi(
        queryText: trimmed,
        isVoice: isVoice,
        language: widget.language,
      );
      await widget.onQuerySent();
      final reply = (res['response_text'] ?? res['reply'] ?? '').toString();
      if (!mounted) return;
      _inputCtrl.clear();
      setState(() {
        _lastResponse = reply.isNotEmpty
            ? reply
            : (widget.language == 'ta'
                ? 'பதில் பெறப்படவில்லை.'
                : 'No response received.');
      });
      if (reply.isNotEmpty) {
        await _speakResponse(reply);
      }
    } catch (e) {
      if (!mounted) return;
      final isTa = widget.language == 'ta';
      final msg = e.toString().contains('503') || e.toString().contains('API')
          ? (isTa
              ? 'AI சேவை இப்போது கிடைக்கவில்லை. சேவையக AI விசையைச் சரிபார்க்கவும்.'
              : 'AI service unavailable: $e')
          : (isTa
              ? 'கேள்வியை அனுப்ப முடியவில்லை. இணைய இணைப்பைச் சரிபார்க்கவும்.'
              : 'Could not complete voice query: $e');
      setState(() => _voiceError = msg);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _toggleMic() async {
    HapticFeedback.heavyImpact();
    final isTa = widget.language == 'ta';

    if (_listening) {
      try {
        await _speech.stop();
      } catch (_) {}
      _stopRecordTimer();
      setState(() => _listening = false);
      return;
    }

    await _stopTts();
    setState(() => _voiceError = null);

    if (!_speechReady) {
      try {
        _speechReady = await _speech.initialize(
          onStatus: (status) {
            if ((status == 'done' || status == 'notListening') && mounted) {
              _stopRecordTimer();
              setState(() => _listening = false);
            }
          },
          onError: (err) {
            _stopRecordTimer();
            if (mounted) {
              setState(() {
                _listening = false;
                _voiceError = _friendlySpeechError(err.errorMsg);
              });
            }
          },
        );
      } catch (_) {
        _speechReady = false;
      }
    }

    if (!_speechReady) {
      final msg = isTa
          ? 'மைக்ரோஃபோன் அனுமதி அல்லது Google பேச்சு சேவை கிடைக்கவில்லை. கீழே தட்டச்சு செய்து அனுப்பலாம்.'
          : 'Microphone permission denied or speech service unavailable. You can type your question below.';
      setState(() => _voiceError = msg);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
      return;
    }

    setState(() => _listening = true);
    _startRecordTimer();
    final localeId = isTa ? 'ta_IN' : 'en_IN';

    try {
      await _speech.listen(
        localeId: localeId,
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.confirmation,
          partialResults: true,
        ),
        onResult: (result) {
          if (!mounted) return;
          setState(() {
            _inputCtrl.text = result.recognizedWords;
            _inputCtrl.selection = TextSelection.fromPosition(
              TextPosition(offset: _inputCtrl.text.length),
            );
          });
          if (result.finalResult) {
            _stopRecordTimer();
            setState(() => _listening = false);
          }
        },
      );
    } catch (e) {
      _stopRecordTimer();
      if (mounted) {
        setState(() {
          _listening = false;
          _voiceError = isTa
              ? 'பதிவு தொடங்க முடியவில்லை: $e'
              : 'Could not start recording: $e';
        });
      }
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
                icon: const Icon(Icons.arrow_back_rounded,
                    color: Color(0xFF172B20)),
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
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  children: [
                    const SizedBox(height: 12),

                    // Big Glowing Green Mic Orb with Concentric Rings
                    Center(
                      child: GestureDetector(
                        onTap: _toggleMic,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 158,
                              height: 158,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: (_listening
                                        ? const Color(0xFFDC2626)
                                        : const Color(0xFF16834A))
                                    .withValues(alpha: 0.08),
                              ),
                            ),
                            Container(
                              width: 130,
                              height: 130,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: (_listening
                                        ? const Color(0xFFDC2626)
                                        : const Color(0xFF16834A))
                                    .withValues(alpha: 0.16),
                              ),
                            ),
                            Container(
                              width: 98,
                              height: 98,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: _listening
                                      ? const [
                                          Color(0xFFEF4444),
                                          Color(0xFFDC2626),
                                        ]
                                      : const [
                                          Color(0xFF22C55E),
                                          Color(0xFF16834A),
                                        ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: (_listening
                                            ? const Color(0xFFDC2626)
                                            : const Color(0xFF16834A))
                                        .withValues(alpha: 0.45),
                                    blurRadius: 24,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Icon(
                                _listening
                                    ? Icons.stop_rounded
                                    : Icons.mic_rounded,
                                color: Colors.white,
                                size: 46,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    Text(
                      _listening
                          ? (isTa ? 'பேசிக்கொண்டிருக்கிறீர்கள்...' : 'Listening...')
                          : (isTa ? 'பேச தட்டவும்' : 'Tap to Speak'),
                      style: GoogleFonts.poppins(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF172B20),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isTa ? '(தமிழ் அல்லது ஆங்கிலத்தில் பேசவும்)' : '(Speak in Tamil or English)',
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Animated Green Equalizer Waveform Bars
                    AnimatedBuilder(
                      animation: _waveCtrl,
                      builder: (context, child) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(24, (index) {
                            final double waveFactor = _listening
                                ? (math.sin((_waveCtrl.value * 2 * math.pi) +
                                            (index * 0.4)) +
                                        1) /
                                    2
                                : 0.25;
                            final double barHeight = 8 + (waveFactor * 34);
                            return Container(
                              width: 3.5,
                              height: barHeight,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 2.2),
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

                    const SizedBox(height: 20),

                    // Status Pill with live recording duration
                    GestureDetector(
                      onTap: _toggleMic,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: _listening
                              ? const Color(0xFFFEE2E2)
                              : const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: _listening
                                ? const Color(0xFFFCA5A5)
                                : const Color(0xFFC8E6C9),
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _listening
                                  ? Icons.graphic_eq_rounded
                                  : Icons.mic_none_rounded,
                              color: _listening
                                  ? const Color(0xFFDC2626)
                                  : const Color(0xFF16834A),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _listening
                                  ? (isTa
                                      ? '● பதிவு ${_formatDuration(_recordSeconds)} (நிறுத்த தட்டவும்)'
                                      : '● Recording ${_formatDuration(_recordSeconds)} (Tap to stop)')
                                  : (isTa
                                      ? 'பேச மைக்கைத் தட்டவும்'
                                      : 'Tap Mic to Start'),
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: _listening
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFF16834A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Editable Recognized Speech / Input Box + Send Button
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFDCE7DF)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _inputCtrl,
                              maxLines: 3,
                              minLines: 1,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (val) =>
                                  sendQuery(val, isVoice: true),
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF172B20),
                              ),
                              decoration: InputDecoration(
                                hintText: isTa
                                    ? 'பேசிய உரை இங்கே தெரியும் (திருத்தி அனுப்பலாம்)...'
                                    : 'Recognized speech appears here (edit before sending)...',
                                hintStyle: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  color: Colors.grey.shade500,
                                ),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: _sending
                                ? null
                                : () => sendQuery(_inputCtrl.text, isVoice: true),
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0xFF16834A),
                              foregroundColor: Colors.white,
                            ),
                            icon: _sending
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.send_rounded, size: 19),
                          ),
                        ],
                      ),
                    ),

                    if (_voiceError != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: Text(
                          _voiceError!,
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            color: const Color(0xFFB91C1C),
                          ),
                        ),
                      ),
                    ],

                    if (_lastResponse != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFBBF7D0)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_lastQuery != null) ...[
                              Text(
                                '${isTa ? 'கேள்வி' : 'You'}: $_lastQuery',
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF15803D),
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                            Text(
                              _lastResponse!,
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                height: 1.5,
                                color: const Color(0xFF172B20),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: _pauseOrResumeTts,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0288D1),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  icon: Icon(
                                    _ttsState == _TtsState.playing
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    _ttsState == _TtsState.playing
                                        ? (isTa ? 'இடைநிறுத்து' : 'Pause')
                                        : _ttsState == _TtsState.paused
                                            ? (isTa ? 'தொடர்' : 'Resume')
                                            : (isTa ? 'கேட்க' : 'Play'),
                                    style: GoogleFonts.poppins(fontSize: 12),
                                  ),
                                ),
                                if (_ttsState != _TtsState.stopped)
                                  OutlinedButton.icon(
                                    onPressed: _stopTts,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFFDC2626),
                                      side: const BorderSide(
                                          color: Color(0xFFFCA5A5)),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    icon: const Icon(Icons.stop_rounded,
                                        size: 18),
                                    label: Text(
                                      isTa ? 'நிறுத்து' : 'Stop',
                                      style: GoogleFonts.poppins(fontSize: 12),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 40),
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
