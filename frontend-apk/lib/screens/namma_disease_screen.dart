import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../widgets/namma_components.dart';

class NammaDiseaseScreen extends StatefulWidget {
  const NammaDiseaseScreen({
    super.key,
    required this.language,
    required this.api,
  });

  final String language;
  final ZenithApiService api;

  @override
  State<NammaDiseaseScreen> createState() => _NammaDiseaseScreenState();
}

class _NammaDiseaseScreenState extends State<NammaDiseaseScreen>
    with SingleTickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _cropCtrl = TextEditingController();
  final TextEditingController _symptomCtrl = TextEditingController();

  bool _scanning = false;
  Uint8List? _selectedImageBytes;
  String? _selectedFileName;
  String? _diagnosisResult;
  String? _errorMessage;
  late final AnimationController _laserCtrl;

  @override
  void initState() {
    super.initState();
    _laserCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _laserCtrl.dispose();
    _cropCtrl.dispose();
    _symptomCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final isTa = widget.language == 'ta';
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (bytes.length > 5 * 1024 * 1024) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isTa
                  ? 'படம் 5 MB-ஐ விடக் குறைவாக இருக்க வேண்டும்.'
                  : 'Image must be smaller than 5 MB.',
            ),
            backgroundColor: const Color(0xFFB91C1C),
          ),
        );
        return;
      }
      if (!mounted) return;
      setState(() {
        _selectedImageBytes = bytes;
        _selectedFileName = picked.name;
        _diagnosisResult = null;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isTa
                ? 'படத்தைத் தேர்ந்தெடுக்க முடியவில்லை: $e'
                : 'Could not pick image: $e',
          ),
          backgroundColor: const Color(0xFFB91C1C),
        ),
      );
    }
  }

  void _clearSelectedImage() {
    setState(() {
      _selectedImageBytes = null;
      _selectedFileName = null;
      _diagnosisResult = null;
      _errorMessage = null;
    });
  }

  Future<void> _analyzePlantImage() async {
    if (_scanning) return;
    final isTa = widget.language == 'ta';

    if (_selectedImageBytes == null && _symptomCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isTa
                ? 'முதலில் செடியின் படத்தை எடுக்கவும் அல்லது அறிகுறிகளை உள்ளிடவும்.'
                : 'Please capture/select a plant photo or describe the symptoms first.',
          ),
          backgroundColor: const Color(0xFF0F5132),
        ),
      );
      return;
    }

    setState(() {
      _scanning = true;
      _errorMessage = null;
    });

    try {
      final res = await widget.api.diagnoseCrop(
        cropName: _cropCtrl.text.trim().isNotEmpty
            ? _cropCtrl.text.trim()
            : (isTa ? 'பயிர் / செடி' : 'Plant / Crop'),
        symptom: _symptomCtrl.text.trim().isNotEmpty
            ? _symptomCtrl.text.trim()
            : 'Analyze the uploaded plant leaf image for disease, symptoms, treatment, and prevention.',
        language: widget.language,
        imageBytes: _selectedImageBytes,
        fileName: _selectedFileName,
      );
      final text = (res['diagnosis'] ?? '').toString().trim();
      if (!mounted) return;
      setState(() {
        _scanning = false;
        _diagnosisResult = text.isNotEmpty
            ? text
            : (isTa
                ? 'பகுப்பாய்வு பதில் பெறப்படவில்லை.'
                : 'No diagnosis response received.');
      });
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().contains('503') || e.toString().contains('API')
          ? (isTa
              ? 'AI பயிர் நோய் பகுப்பாய்வு சேவை இப்போது கிடைக்கவில்லை. சேவையக AI விசையைச் சரிபார்க்கவும்.'
              : 'AI diagnosis service is temporarily unavailable ($e).')
          : (isTa
              ? 'படத்தை அனுப்ப முடியவில்லை. இணைய இணைப்பைச் சரிபார்க்கவும்.'
              : 'Upload failed: $e');
      setState(() {
        _scanning = false;
        _errorMessage = msg;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: const Color(0xFFB91C1C),
        ),
      );
    }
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
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF13221A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isTa ? 'பயிர் நோய் கண்டறிதல்' : 'Plant Disease Detection',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF13221A),
          ),
        ),
      ),
      body: ScreenBackground(
        asset: 'assets/backgrounds/18_crop_disease.png',
        useSafeArea: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Photo Preview / Scan Box with Animated Green Laser Line
              Container(
                height: 230,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: const Color(0xFF1B3A1E),
                  border: Border.all(
                    color: const Color(0xFFBBF7D0),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: _selectedImageBytes != null
                            ? Image.memory(
                                _selectedImageBytes!,
                                fit: BoxFit.cover,
                              )
                            : Image.asset(
                                'assets/backgrounds/18_crop_disease.png',
                                fit: BoxFit.cover,
                              ),
                      ),
                      Container(
                        margin: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.78),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      if (_selectedImageBytes == null || _scanning)
                        AnimatedBuilder(
                          animation: _laserCtrl,
                          builder: (context, child) {
                            final topPos = 24.0 + (_laserCtrl.value * 172.0);
                            return Positioned(
                              top: topPos,
                              left: 24,
                              right: 24,
                              child: Container(
                                height: 3,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF4ADE80),
                                  borderRadius: BorderRadius.circular(99),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF4ADE80)
                                          .withValues(alpha: 0.85),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      if (_selectedImageBytes != null && !_scanning)
                        Positioned(
                          top: 12,
                          right: 12,
                          child: InkWell(
                            onTap: _clearSelectedImage,
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.close_rounded,
                                      color: Colors.white, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    isTa ? 'நீக்கு' : 'Remove',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (_scanning)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CircularProgressIndicator(
                                  color: Color(0xFF4ADE80),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  isTa
                                      ? 'படத்தை AI பகுப்பாய்வு செய்கிறது...'
                                      : 'Uploading & analyzing photo...',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Camera + Gallery Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _scanning
                          ? null
                          : () => _pickImage(ImageSource.camera),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF15803D),
                        side: const BorderSide(
                            color: Color(0xFF86EFAC), width: 1.3),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.camera_alt_rounded, size: 20),
                      label: Text(
                        _selectedImageBytes != null
                            ? (isTa ? 'மீண்டும் எடு' : 'Retake')
                            : (isTa ? 'கேமரா' : 'Camera'),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _scanning
                          ? null
                          : () => _pickImage(ImageSource.gallery),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF15803D),
                        side: const BorderSide(
                            color: Color(0xFF86EFAC), width: 1.3),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.photo_library_rounded, size: 20),
                      label: Text(
                        isTa ? 'கேலரி' : 'Gallery',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Optional Crop Name & Symptom Notes
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2EAE4)),
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _cropCtrl,
                      decoration: InputDecoration(
                        hintText: isTa
                            ? 'பயிர் பெயர் (எ.கா: நெல், தக்காளி, வாழை)'
                            : 'Crop name (optional, e.g., Paddy, Tomato)',
                        hintStyle: GoogleFonts.plusJakartaSans(
                            fontSize: 13, color: Colors.grey.shade500),
                        border: InputBorder.none,
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFF0F4F1)),
                    TextField(
                      controller: _symptomCtrl,
                      maxLines: 2,
                      minLines: 1,
                      decoration: InputDecoration(
                        hintText: isTa
                            ? 'அறிகுறிகள் (எ.கா: இலையில் பழுப்பு புள்ளிகள்)'
                            : 'Visible symptoms (optional, e.g., yellow/brown leaf spots)',
                        hintStyle: GoogleFonts.plusJakartaSans(
                            fontSize: 13, color: Colors.grey.shade500),
                        border: InputBorder.none,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Green "Analyze Image" Button
              ElevatedButton.icon(
                onPressed: _scanning ? null : _analyzePlantImage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16834A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.biotech_rounded, size: 22),
                label: Text(
                  _scanning
                      ? (isTa ? 'பகுப்பாய்வு செய்கிறது...' : 'Analyzing...')
                      : (isTa ? 'படத்தை பகுப்பாய்வு செய்' : 'Analyze Image'),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: const Color(0xFFB91C1C),
                      height: 1.45,
                    ),
                  ),
                ),
              ],

              if (_diagnosisResult != null) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: const Color(0xFF86EFAC), width: 1.3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.eco_rounded,
                              color: Color(0xFF16834A), size: 22),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isTa
                                  ? 'AI பயிர் நோய் பகுப்பாய்வு முடிவு'
                                  : 'AI Plant Diagnosis Result',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0F5132),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _diagnosisResult!,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          height: 1.55,
                          color: const Color(0xFF13221A),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isTa
                              ? 'குறிப்பு: இது AI வழிகாட்டுதல் மட்டுமே. தெளிவற்ற படங்களுக்கு அருகிலுள்ள வேளாண்மை அதிகாரி அல்லது KVK நிபுணரை அணுகவும்.'
                              : 'Note: AI guidance only. Consult your local Agricultural Officer or KVK specialist for confirmation before applying chemical treatments.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: const Color(0xFF166534),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (_errorMessage == null) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: const Color(0xFFE2EAE4), width: 1.2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isTa ? 'எப்படி பயன்படுத்துவது:' : 'How it works:',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0F5132),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isTa
                            ? '1. பாதிக்கப்பட்ட இலையின் தெளிவான படத்தை கேமரா அல்லது கேலரியில் இருந்து எடுக்கவும்.\n2. "படத்தை பகுப்பாய்வு செய்" பொத்தானை அழுத்தவும்.\n3. நோய், அறிகுறிகள், சிகிச்சை மற்றும் தடுப்பு முறைகளை AI வழங்கும்.'
                            : '1. Capture or choose a clear photo of the affected leaf.\n2. Tap "Analyze Image" to upload the photo to Namma AI.\n3. Review possible disease, symptoms, treatment, and prevention.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          height: 1.5,
                          color: const Color(0xFF4C6356),
                        ),
                      ),
                    ],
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
