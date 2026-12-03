import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/namma_theme.dart';
import 'namma_components.dart';

class NammaUpdateDialog extends StatefulWidget {
  const NammaUpdateDialog({
    super.key,
    required this.updateData,
    required this.language,
  });

  final Map<String, dynamic> updateData;
  final String language;

  @override
  State<NammaUpdateDialog> createState() => _NammaUpdateDialogState();
}

class _NammaUpdateDialogState extends State<NammaUpdateDialog> {
  bool _launching = false;
  String? _statusMessage;
  bool _hasError = false;

  bool get _isTa => widget.language == 'ta';
  bool get _forceUpdate => widget.updateData['force_update'] == true;
  String get _currentVersion =>
      (widget.updateData['current_version'] ?? '1.0.0').toString();
  String get _latestVersion =>
      (widget.updateData['latest_version'] ?? '1.0.0').toString();
  String get _apkUrl => (widget.updateData['apk_url'] ?? '').toString().trim();
  String get _fileSize =>
      (widget.updateData['file_size_mb'] ?? '').toString().trim();

  String get _notes {
    final ta = (widget.updateData['release_notes_ta'] ?? '').toString().trim();
    final en = (widget.updateData['release_notes'] ?? '').toString().trim();
    if (_isTa && ta.isNotEmpty) return ta;
    if (en.isNotEmpty) return en;
    return _isTa
        ? 'புதிய வசதிகள் மற்றும் செயல்திறன் மேம்பாடுகள் சேர்க்கப்பட்டுள்ளன.'
        : 'New improvements and bug fixes are ready.';
  }

  Future<void> _startUpdate() async {
    if (_apkUrl.isEmpty) {
      setState(() {
        _hasError = true;
        _statusMessage = _isTa
            ? 'APK பதிவிறக்க இணைப்பு கிடைக்கவில்லை.'
            : 'APK download URL is not available.';
      });
      return;
    }

    setState(() {
      _launching = true;
      _hasError = false;
      _statusMessage = _isTa
          ? 'புதிய APK பதிவிறக்கம் தொடங்குகிறது...'
          : 'Starting APK download...';
    });

    try {
      final uri = Uri.parse(_apkUrl);
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!mounted) return;
      if (opened) {
        setState(() {
          _launching = false;
          _hasError = false;
          _statusMessage = _isTa
              ? 'பதிவிறக்கம் முடிந்ததும் APK-ஐ திறந்து Install செய்யவும்.'
              : 'Once downloaded, open the APK notification to install the update.';
        });
      } else {
        setState(() {
          _launching = false;
          _hasError = true;
          _statusMessage = _isTa
              ? 'பதிவிறக்க இணைப்பை திறக்க முடியவில்லை.'
              : 'Could not open the APK download link.';
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _launching = false;
        _hasError = true;
        _statusMessage = _isTa
            ? 'இணைப்பை திறப்பதில் பிழை ஏற்பட்டது.'
            : 'Failed to launch the download link.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_forceUpdate,
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: SectionCard(
          borderRadius: 24,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: NammaColors.lightGreen,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.system_update_rounded,
                      color: NammaColors.primaryGreen,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_forceUpdate)
                          Container(
                            margin: const EdgeInsets.only(bottom: 4),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: NammaColors.errorBg,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              _isTa ? 'கட்டாய புதுப்பிப்பு' : 'Required Update',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: NammaColors.errorRed,
                              ),
                            ),
                          ),
                        Text(
                          _isTa
                              ? 'புதிய பதிப்பு கிடைக்கிறது!'
                              : 'New Update Available!',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: NammaColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SectionCard(
                borderRadius: 14,
                color: NammaColors.lightGreen,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'v$_currentVersion  →  v$_latestVersion',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: NammaColors.deepEmerald,
                      ),
                    ),
                    if (_fileSize.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '$_fileSize MB',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: NammaColors.primaryGreen,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _isTa ? 'புதிய மாற்றங்கள்:' : "What's New:",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: NammaColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 140),
                child: SingleChildScrollView(
                  child: Text(
                    _notes,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      height: 1.45,
                      color: NammaColors.textMuted,
                    ),
                  ),
                ),
              ),
              if (_statusMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _hasError
                        ? NammaColors.errorBg
                        : const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _statusMessage!,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: _hasError
                          ? NammaColors.errorRed
                          : const Color(0xFF1D4ED8),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  if (!_forceUpdate) ...[
                    Expanded(
                      child: SecondaryButton(
                        label: _isTa ? 'பின்னர்' : 'Later',
                        onPressed:
                            _launching ? null : () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    flex: 2,
                    child: PrimaryButton(
                      label: _isTa ? 'இப்போது புதுப்பி' : 'Update Now',
                      icon: Icons.download_rounded,
                      loading: _launching,
                      onPressed: _startUpdate,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
