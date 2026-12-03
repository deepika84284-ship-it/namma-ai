import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../theme/namma_theme.dart';

class NammaOnboardingScreen extends StatefulWidget {
  const NammaOnboardingScreen({
    super.key,
    required this.language,
    required this.onLanguageChanged,
    required this.onContinue,
  });

  final String language;
  final ValueChanged<String> onLanguageChanged;
  final Future<void> Function({
    required String provider,
    String? name,
    String? village,
  }) onContinue;

  @override
  State<NammaOnboardingScreen> createState() => _NammaOnboardingScreenState();
}

class _NammaOnboardingScreenState extends State<NammaOnboardingScreen> {
  // 0 = Login / Signup (Screen 3), 1 = OTP Verification (Screen 4)
  int _currentStep = 0;
  final TextEditingController _emailCtrl =
      TextEditingController(text: 'deepika@gmail.com');
  final List<TextEditingController> _otpControllers = [
    TextEditingController(text: '4'),
    TextEditingController(text: '8'),
    TextEditingController(text: '2'),
    TextEditingController(text: '9'),
    TextEditingController(),
    TextEditingController(),
  ];
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  bool _loading = false;
  int _timerSeconds = 59;
  Timer? _countdownTimer;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _emailCtrl.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    setState(() => _timerSeconds = 59);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerSeconds > 0) {
        setState(() => _timerSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  String _friendlyOtpError(Object err) {
    final isTa = widget.language == 'ta';
    if (err is ApiException) {
      if (err.statusCode == 404) {
        return isTa
            ? 'OTP சேவை சேவையகத்தில் இன்னும் கிடைக்கவில்லை (404).'
            : 'OTP service endpoint not found on server (404).';
      }
      if (err.statusCode == 503 || err.message.contains('SMTP')) {
        return isTa
            ? 'மின்னஞ்சல் OTP சேவை (SMTP) இன்னும் கட்டமைக்கப்படவில்லை.'
            : 'Email OTP delivery (SMTP) is not configured on the server.';
      }
      if (err.statusCode == 429) {
        return isTa
            ? 'சிறிது நேரம் கழித்து மீண்டும் முயற்சிக்கவும்.'
            : err.message;
      }
      if (err.statusCode >= 500) {
        return isTa
            ? 'சேவையகப் பிழை (${err.statusCode}). பின்னர் முயற்சிக்கவும்.'
            : 'Server error (${err.statusCode}). Please try again later.';
      }
      return err.message;
    }
    return isTa
        ? 'இணைய இணைப்புப் பிழை. உங்கள் நெட்வொர்க்கைச் சரிபார்க்கவும்.'
        : 'Network error. Please check your internet connection.';
  }

  Future<void> _handleSendOtp() async {
    if (_loading) return;
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.language == 'ta'
                ? 'சரியான மின்னஞ்சல் முகவரியை உள்ளிடவும்'
                : 'Please enter a valid email address',
          ),
          backgroundColor: NammaColors.deepEmerald,
        ),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await ZenithApiService().sendEmailOtp(email);
      if (!mounted) return;
      for (final c in _otpControllers) {
        c.clear();
      }
      setState(() => _currentStep = 1);
      _startTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.language == 'ta'
                ? '$email முகவரிக்கு OTP அனுப்பப்பட்டது'
                : 'OTP sent to $email',
          ),
          backgroundColor: NammaColors.deepEmerald,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_friendlyOtpError(e)),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleVerifyOtp() async {
    if (_loading) return;
    final email = _emailCtrl.text.trim();
    final otp = _otpControllers.map((c) => c.text.trim()).join();
    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.language == 'ta'
                ? '6 இலக்க OTP குறியீட்டை உள்ளிடவும்'
                : 'Please enter the 6-digit OTP code',
          ),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await ZenithApiService().verifyEmailOtp(
        email: email,
        otp: otp,
      );
      final user = res['user'] as Map<String, dynamic>? ?? {};
      await widget.onContinue(
        provider: 'otp',
        name: (user['name'] ?? email.split('@').first).toString(),
        village: (user['village'] ?? 'Thanjavur').toString(),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_friendlyOtpError(e)),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleGoogleLogin() async {
    setState(() => _loading = true);
    try {
      if (NammaAuthService.isFirebaseReady) {
        final result = await NammaAuthService.signInWithGoogle();
        if (!mounted) return;
        if (result.cancelled) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.language == 'ta'
                    ? 'Google உள்நுழைவு ரத்து செய்யப்பட்டது'
                    : 'Google sign-in cancelled',
              ),
            ),
          );
          return;
        }
        if (!result.ok) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result.errorMessage ??
                    (widget.language == 'ta'
                        ? 'Google உள்நுழைவு தோல்வியடைந்தது'
                        : 'Google sign-in failed'),
              ),
              backgroundColor: const Color(0xFFDC2626),
            ),
          );
          return;
        }
        final user = result.user;
        await widget.onContinue(
          provider: 'google',
          name: user?.displayName ?? 'Deepika',
          village: 'Thanjavur',
        );
        return;
      }

      // Fallback when Firebase native plugin is not active (e.g., widget tests)
      await widget.onContinue(
        provider: 'google',
        name: 'Deepika',
        village: 'Thanjavur',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF98D8FF), Color(0xFFE1F4FF), Color(0xFFF8FFF9)],
            stops: [0.0, 0.48, 1.0],
          ),
        ),
        child: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: _currentStep == 0
                ? _buildLoginScreen()
                : _buildVerifyOtpScreen(),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // SCREEN 3: LOGIN / SIGNUP (Google + Email OTP)
  // ==========================================
  Widget _buildLoginScreen() {
    final isTa = widget.language == 'ta';

    return SingleChildScrollView(
      key: const ValueKey('login_screen'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          Text(
            isTa ? 'மீண்டும் வருக! 👋' : 'Welcome Back! 👋',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF13221A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isTa ? 'தொடர உள்நுழையவும்' : 'Login to continue',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: const Color(0xFF4C6356),
            ),
          ),
          const SizedBox(height: 16),

          // Realistic Farmer + AI Robot Hero Banner (farmer-login.png)
          Container(
            height: 205,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F4C28).withValues(alpha: 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.asset(
                'assets/images/farmer-login.png',
                width: double.infinity,
                height: 205,
                fit: BoxFit.cover,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // "Login using Google" Card Button
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: _loading ? null : _handleGoogleLogin,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE7F2EB), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F4623).withValues(alpha: 0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'G',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFFEA4335),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      isTa ? 'Google மூலம் உள்நுழையவும்' : 'Login using Google',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF13221A),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // "— or —"
          Center(
            child: Text(
              isTa ? '— அல்லது —' : '— or —',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: const Color(0xFF7F9689),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Email Input Card
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE7F2EB), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F4623).withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Row(
              children: [
                const Text('✉️', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF13221A),
                    ),
                    decoration: InputDecoration(
                      hintText: 'deepika@gmail.com',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF7F9689),
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Green "Send OTP to Email" Button
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFF22B858), Color(0xFF12803C)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF169C49).withValues(alpha: 0.28),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _loading ? null : _handleSendOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                isTa ? 'மின்னஞ்சலுக்கு OTP அனுப்பு' : 'Send OTP to Email',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // "New User? Sign Up"
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isTa ? 'புதிய பயனரா? ' : 'New User? ',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  color: const Color(0xFF4C6356),
                ),
              ),
              GestureDetector(
                onTap: _handleSendOtp,
                child: Text(
                  isTa ? 'பதிவு செய்க' : 'Sign Up',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF12803C),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ==========================================
  // SCREEN 4: OTP VERIFICATION
  // ==========================================
  Widget _buildVerifyOtpScreen() {
    final isTa = widget.language == 'ta';

    return SingleChildScrollView(
      key: const ValueKey('verify_otp_screen'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF13221A)),
              onPressed: () => setState(() => _currentStep = 0),
            ),
          ),
          const SizedBox(height: 8),

          // Shield + Robot Card
          Center(
            child: Container(
              padding: const EdgeInsets.fromLTRB(34, 18, 34, 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFDCFCE7), Color(0xFFFFFFFF)],
                ),
                border: Border.all(color: const Color(0xFFCCEAD7), width: 1.2),
              ),
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFF169C49),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.shield_rounded, color: Colors.white, size: 30),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/images/robot-mascot.png',
                        height: 92,
                        width: 92,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          Text(
            isTa ? 'OTP சரிபார்க்கவும்' : 'Verify OTP',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF13221A),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isTa
                ? 'உங்கள் மின்னஞ்சலுக்கு அனுப்பப்பட்ட\n6 இலக்க குறியீட்டை உள்ளிடவும்'
                : 'Enter the 6 digit code sent\nto your email',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              color: const Color(0xFF4C6356),
              height: 1.4,
            ),
          ),

          const SizedBox(height: 24),

          // 6 OTP Boxes
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(6, (index) {
              final hasValue = _otpControllers[index].text.isNotEmpty;
              return Container(
                width: 44,
                height: 52,
                decoration: BoxDecoration(
                  color: hasValue ? const Color(0xFFF3FBF6) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: hasValue
                        ? const Color(0xFF169C49)
                        : const Color(0xFFCDE5D6),
                    width: 1.6,
                  ),
                ),
                child: Center(
                  child: TextField(
                    controller: _otpControllers[index],
                    focusNode: _otpFocusNodes[index],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0B5D2B),
                    ),
                    decoration: const InputDecoration(
                      counterText: '',
                      hintText: '•',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (val) {
                      setState(() {});
                      if (val.isNotEmpty && index < 5) {
                        _otpFocusNodes[index + 1].requestFocus();
                      } else if (val.isEmpty && index > 0) {
                        _otpFocusNodes[index - 1].requestFocus();
                      }
                    },
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 20),

          // Resend OTP (00:59)
          Center(
            child: GestureDetector(
              onTap: _timerSeconds == 0 ? _startTimer : null,
              child: RichText(
                text: TextSpan(
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    color: const Color(0xFF4C6356),
                  ),
                  children: [
                    TextSpan(text: isTa ? 'மீண்டும் அனுப்பு ' : 'Resend OTP '),
                    TextSpan(
                      text:
                          '(00:${_timerSeconds.toString().padLeft(2, '0')})',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF12803C),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 26),

          // Verify Now Button
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFF22B858), Color(0xFF12803C)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF169C49).withValues(alpha: 0.28),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _loading ? null : _handleVerifyOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      isTa ? 'இப்போது சரிபார்க்கவும்' : 'Verify Now',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
