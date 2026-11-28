import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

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
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
        child: Padding(
          padding: const EdgeInsets.all(22),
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
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.system_update_rounded,
                      color: Color(0xFF15803D),
                      size: 28,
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
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              _isTa ? 'கட்டாய புதுப்பிப்பு' : 'Required Update',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFB91C1C),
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
                            color: const Color(0xFF052E16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'v$_currentVersion  →  v$_latestVersion',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF15803D),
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
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF166534),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _isTa ? 'புதிய மாற்றங்கள்:' : "What's New:",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 140),
                child: SingleChildScrollView(
                  child: Text(
                    _notes,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      height: 1.45,
                      color: const Color(0xFF475569),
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
                        ? const Color(0xFFFEF2F2)
                        : const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _statusMessage!,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _hasError
                          ? const Color(0xFFB91C1C)
                          : const Color(0xFF1D4ED8),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  if (!_forceUpdate) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _launching
                            ? null
                            : () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          _isTa ? 'பின்னர்' : 'Later',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF475569),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _launching ? null : _startUpdate,
                      icon: _launching
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.download_rounded, size: 19),
                      label: Text(
                        _isTa ? 'இப்போது புதுப்பி' : 'Update Now',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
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
