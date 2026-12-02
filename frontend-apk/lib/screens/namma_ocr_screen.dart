import 'package:flutter/material.dart';
import '../widgets/namma_components.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../services/local_db_service.dart';
import 'namma_chat_screen.dart';

class NammaOcrScreen extends StatefulWidget {
  const NammaOcrScreen({
    super.key,
    required this.language,
    required this.api,
  });

  final String language;
  final ZenithApiService api;

  @override
  State<NammaOcrScreen> createState() => _NammaOcrScreenState();
}

class _NammaOcrScreenState extends State<NammaOcrScreen> {
  bool _isProcessing = false;
  String _extractedTitle = 'Government Scheme Application...';
  String _extractedFull =
      'விவசாயிகளுக்கான இலவச மின்சார மானிய விண்ணப்ப படிவம் 2026. தகுதி: தமிழ்நாடு மின்வாரியத்தில் பதிவு பெற்ற விவசாய நில உரிமையாளர்கள். தேவையான ஆவணங்கள்: பட்டா, சிட்டா, ஆதார் அட்டை.';

  void _simulateScan(String type) {
    setState(() => _isProcessing = true);
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _extractedTitle = 'PM Kisan Land Document (Patta)...';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Document scanned successfully from $type')),
        );
      }
    });
  }

  void _showDocumentDetail() {
    final isTa = widget.language == 'ta';
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.document_scanner_rounded, color: Color(0xFF16834A)),
                const SizedBox(width: 8),
                Text(
                  isTa ? 'பிரித்தெடுக்கப்பட்ட உரை' : 'Extracted Text Details',
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              _extractedFull,
              style: GoogleFonts.poppins(fontSize: 14, height: 1.5, color: const Color(0xFF2C3E50)),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16834A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(isTa ? 'சரி' : 'Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTa = widget.language == 'ta';

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, color: Color(0xFF172B20)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isTa ? 'ஆவண ஸ்கேனர்' : 'Document Scanner',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B20),
          ),
        ),
      ),
      body: ScreenBackground(
        asset: 'assets/backgrounds/19_document_ocr.png',
        useSafeArea: false,
        child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero Card: Upload or Scan Document
            Container(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F4F8),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFD6E4EE), width: 1.2),
              ),
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 86,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF90CAF9), width: 1.5),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.description_outlined,
                        color: Color(0xFF1976D2),
                        size: 42,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    isTa ? 'ஆவணத்தை பதிவேற்றவும் அல்லது ஸ்கேன் செய்யவும்' : 'Upload or Scan Document',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF172B20),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 3 Circular Action Buttons: Camera, Gallery, PDF
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildCircularActionButton(
                  icon: Icons.camera_alt_outlined,
                  label: isTa ? 'கேமரா' : 'Camera',
                  onTap: () => _simulateScan('Camera'),
                ),
                _buildCircularActionButton(
                  icon: Icons.photo_library_outlined,
                  label: isTa ? 'கேலரி' : 'Gallery',
                  onTap: () => _simulateScan('Gallery'),
                ),
                _buildCircularActionButton(
                  icon: Icons.picture_as_pdf_outlined,
                  label: 'PDF',
                  onTap: () => _simulateScan('PDF Document'),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Section: Extracted Text
            Text(
              isTa ? 'பிரித்தெடுக்கப்பட்ட உரை' : 'Extracted Text',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF172B20),
              ),
            ),
            const SizedBox(height: 12),

            // Extracted Text Card
            GestureDetector(
              onTap: _showDocumentDetail,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2EAE4), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.description_rounded, color: Color(0xFF16834A), size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _isProcessing
                            ? (isTa ? 'ஸ்கேன் செய்கிறது...' : 'Scanning document...')
                            : _extractedTitle,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF172B20),
                        ),
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 15, color: Colors.grey),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 36),

            // Green "Ask AI" Button -> opens NammaChatScreen with extracted text
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => NammaChatScreen(
                      language: widget.language,
                      isOnline: true,
                      api: widget.api,
                      localDb: LocalDbService(),
                      initialQuery: isTa
                          ? 'இந்த ஆவணத்தை எளிமையாக விளக்கவும்: $_extractedTitle'
                          : 'Explain this document simply: $_extractedTitle',
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16834A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.auto_awesome, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    isTa ? 'AI இடம் கேளுங்கள்' : 'Ask AI',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildCircularActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFBBDEFB), width: 1.2),
            ),
            child: Icon(icon, color: const Color(0xFF1976D2), size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF172B20),
            ),
          ),
        ],
      ),
    );
  }
}
