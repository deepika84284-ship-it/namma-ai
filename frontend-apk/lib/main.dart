import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/namma_agri_schemes_screen.dart';
import 'screens/namma_chat_screen.dart';
import 'screens/namma_daily_services_screen.dart';
import 'screens/namma_disease_screen.dart';
import 'screens/namma_explore_screen.dart';
import 'screens/namma_health_screen.dart';
import 'screens/namma_helplines_profile_screens.dart';
import 'screens/namma_history_screen.dart';
import 'screens/namma_home_screen.dart';
import 'screens/namma_language_screen.dart';
import 'screens/namma_location_screen.dart';
import 'screens/namma_notifications_screen.dart';
import 'screens/namma_ocr_screen.dart';
import 'screens/namma_offline_screen.dart';
import 'screens/namma_onboarding_screen.dart';
import 'screens/namma_saved_screen.dart';
import 'screens/namma_splash_screen.dart';
import 'screens/namma_voice_screen.dart';
import 'screens/namma_weather_screen.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/fcm_service.dart';
import 'services/local_db_service.dart';
import 'services/supabase_data_service.dart';
import 'services/supabase_service.dart';
import 'widgets/app_update_dialog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NammaSupabaseService.initialize();
  await NammaFcmService.initialize();
  runApp(const NammaAiApp());
}

class NammaAiApp extends StatefulWidget {
  const NammaAiApp({
    super.key,
    this.showSplash = true,
    this.initialLoggedIn = false,
  });

  final bool showSplash;
  final bool initialLoggedIn;

  @override
  State<NammaAiApp> createState() => _NammaAiAppState();
}

class _NammaAiAppState extends State<NammaAiApp> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ZenithApiService _api = ZenithApiService();
  final LocalDbService _localDb = LocalDbService();
  late final NammaDataService _dataService =
      NammaDataService(api: _api, localDb: _localDb);
  final GlobalKey<NammaVoiceScreenState> _voiceKey = GlobalKey();

  static const String _appVersion = '1.0.0';
  static const int _appVersionCode = 1;

  late bool _showSplash;
  bool _languageSelected = false;
  late bool _loggedIn;
  bool _isOnline = false;
  int _tabIndex = 0; // 0 = Home, 1 = Explore, 2 = History, 3 = Profile
  String _language = 'ta';
  Map<String, dynamic>? _pendingUpdate;
  bool _updateDialogShown = false;

  Map<String, dynamic> _homeData = {
    'user': {'name': 'Deepika', 'village': 'Thanjavur', 'logged_in': false},
    'greeting_ta': 'வணக்கம் தீபிகா!',
    'greeting_en': 'Hello Deepika!',
    'weather': {'location': 'Thanjavur', 'temp_c': 31},
    'offline_cached_count': 5,
    'quick_prompts': [
      'நெல் பயிர் பூச்சி கட்டுப்பாடு',
      'PM-KISAN திட்டம் தகுதி என்ன?',
      'இன்றைய வானிலை அறிக்கை',
      'அருகிலுள்ள உழவர் சந்தை விலை',
    ],
    'recent_queries': [],
  };

  List<Map<String, dynamic>> _queries = [
    {
      'id': 1,
      'query_text': 'நெல் பயிரில் இலை சுருட்டுப் புழு தாக்குதலுக்கு என்ன செய்வது?',
      'response_text':
          'நெல் இலை சுருட்டுப் புழுவைக் கட்டுப்படுத்த, ஏக்கருக்கு 400 மி.லி வேப்ப எண்ணெய் (Neem Oil 3%) தெளிக்கவும்.',
      'is_voice': 1,
    },
  ];
  Map<String, dynamic> _agriData = {
    'crops': [
      {
        'id': 1,
        'crop_name': 'Paddy (Kuruvai)',
        'crop_ta': 'நெல் (குறுவை)',
        'stage': 'Vegetative Stage',
        'advisory':
            'Maintain 2–3 cm standing water. Watch for leaf folder moths after evening rain.',
        'alert_level': 'Moderate',
      },
      {
        'id': 2,
        'crop_name': 'Banana (Poovan)',
        'crop_ta': 'வாழை (பூவன்)',
        'stage': 'Bunch Emergence',
        'advisory': 'Apply potash fertilizer and prop stems against gusty winds.',
        'alert_level': 'Low',
      },
    ],
  };
  List<Map<String, dynamic>> _schemes = [
    {
      'id': 1,
      'title': 'PM-KISAN Samman Nidhi',
      'title_ta': 'பிரதம மந்திரி கிசான் சம்மான் நிதி',
      'category': 'Agriculture',
      'benefit': '₹6,000 / year (₹2,000 in 3 installments)',
      'eligibility': 'Small & marginal landholding farmer families',
      'saved_offline': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _showSplash = widget.showSplash;
    final fbUser = NammaAuthService.currentUser;
    _loggedIn = widget.initialLoggedIn || fbUser != null;
    if (fbUser != null) {
      _languageSelected = true;
      _homeData = {
        ..._homeData,
        'user': {
          'name': fbUser.displayName ?? 'Deepika',
          'full_name': fbUser.displayName ?? 'Deepika',
          'email': fbUser.email ?? '',
          'email_or_phone': fbUser.email ?? '',
          'village': 'Thanjavur',
          'logged_in': true,
        },
      };
    }
    if (_showSplash) {
      Future.delayed(const Duration(milliseconds: 2200), () {
        if (mounted) {
          setState(() => _showSplash = false);
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _maybeShowUpdateDialog());
        }
      });
    }
    _checkForAppUpdate();
    _refreshAll();
  }

  Future<void> _checkForAppUpdate() async {
    try {
      final res = await _api.checkAppUpdate(
        currentVersion: _appVersion,
        versionCode: _appVersionCode,
      );
      if (!mounted) return;
      if (res['update_available'] == true &&
          (res['apk_url'] ?? '').toString().trim().isNotEmpty) {
        _pendingUpdate = res;
        if (!_showSplash) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _maybeShowUpdateDialog());
        }
      }
    } catch (_) {}
  }

  void _maybeShowUpdateDialog() {
    if (!mounted ||
        _showSplash ||
        _updateDialogShown ||
        _pendingUpdate == null) {
      return;
    }
    final ctx = _navKey.currentContext;
    if (ctx == null) return;
    _updateDialogShown = true;
    final updateData = _pendingUpdate!;
    showDialog<void>(
      context: ctx,
      barrierDismissible: updateData['force_update'] != true,
      builder: (_) => NammaUpdateDialog(
        updateData: updateData,
        language: _language,
      ),
    );
  }

  Future<void> _refreshAll() async {
    try {
      final cachedAgri = await _localDb.loadJson('agri');
      final cachedSchemes = await _localDb.loadJson('schemes');
      final cachedHistory = await _localDb.loadChatHistory();
      if (mounted &&
          (cachedAgri != null ||
              cachedSchemes != null ||
              cachedHistory.isNotEmpty)) {
        setState(() {
          if (cachedAgri is Map<String, dynamic>) _agriData = cachedAgri;
          if (cachedSchemes is List) {
            _schemes = cachedSchemes.cast<Map<String, dynamic>>();
          }
          if (cachedHistory.isNotEmpty) _queries = cachedHistory;
        });
      }
    } catch (_) {}

    try {
      final results = await Future.wait([
        _api.getProfile(),
        _api.getHistory(),
        _api.getNammaAgriculture(),
        _api.getNammaSchemes(),
      ]);
      if (!mounted) return;
      final profile = results[0];
      final history = (results[1]['history'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      final agri = results[2];
      final schemes = (results[3]['schemes'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();

      await _localDb.saveJson('agri', agri);
      await _localDb.saveJson('schemes', schemes);

      setState(() {
        _isOnline = true;
        _homeData = {
          ..._homeData,
          'user': profile,
          'offline_cached_count': profile['offline_cached_count'] ?? 2,
        };
        _language = (profile['language'] as String?) ?? _language;
        _queries = history;
        _agriData = agri;
        _schemes = schemes;
      });
    } catch (_) {
      if (mounted) setState(() => _isOnline = false);
    }
  }

  Future<void> _changeLanguage(String lang) async {
    HapticFeedback.selectionClick();
    setState(() => _language = lang);
    await _dataService.syncProfile(language: lang);
    try {
      await _api.updateNammaLanguage(lang);
    } catch (_) {}
  }

  Future<void> _handleSignIn({
    required String provider,
    String? name,
    String? village,
  }) async {
    final fbUser = NammaAuthService.currentUser;
    final resolvedName = fbUser?.displayName ?? name ?? 'Deepika';
    final resolvedEmail = fbUser?.email ?? '';
    await _dataService.syncProfile(
      fullName: resolvedName,
      emailOrPhone: resolvedEmail.isNotEmpty ? resolvedEmail : null,
      village: village ?? 'Thanjavur',
      language: _language,
      avatarUrl: fbUser?.photoURL,
    );
    await NammaFcmService.saveTokenToSupabase();
    try {
      await _api.nammaGoogleSignIn(
        provider: provider,
        name: resolvedName,
        village: village,
      );
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _loggedIn = true;
      _homeData = {
        ..._homeData,
        'user': {
          ...(_homeData['user'] as Map<String, dynamic>? ?? {}),
          'name': resolvedName,
          'full_name': resolvedName,
          if (resolvedEmail.isNotEmpty) 'email': resolvedEmail,
          if (resolvedEmail.isNotEmpty) 'email_or_phone': resolvedEmail,
          'village': village ?? 'Thanjavur',
          'logged_in': true,
        },
      };
    });
    await _refreshAll();
  }

  void _openChatWithQuery(String prompt) {
    _navKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => NammaChatScreen(
          language: _language,
          isOnline: _isOnline,
          api: _api,
          localDb: _localDb,
          initialQuery: prompt,
        ),
      ),
    );
  }

  void _openRouteByKey(String key) {
    switch (key) {
      case 'home':
        setState(() => _tabIndex = 0);
        break;
      case 'explore':
        setState(() => _tabIndex = 1);
        break;
      case 'history':
        setState(() => _tabIndex = 2);
        break;
      case 'profile':
        setState(() => _tabIndex = 3);
        break;
      case 'chat':
        _navKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => NammaChatScreen(
              language: _language,
              isOnline: _isOnline,
              api: _api,
              localDb: _localDb,
              dataService: _dataService,
            ),
          ),
        );
        break;
      case 'voice':
        _navKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => NammaVoiceScreen(
              key: _voiceKey,
              language: _language,
              api: _api,
              queries: _queries,
              onQuerySent: _refreshAll,
            ),
          ),
        );
        break;
      case 'agri':
        _navKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => NammaAgriSchemesScreen(
              language: _language,
              api: _api,
              agriData: _agriData,
              schemes: _schemes,
              initialSegment: 0,
              onRefresh: _refreshAll,
            ),
          ),
        );
        break;
      case 'disease':
        _navKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => NammaDiseaseScreen(
              language: _language,
              api: _api,
            ),
          ),
        );
        break;
      case 'schemes':
        _navKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => NammaAgriSchemesScreen(
              language: _language,
              api: _api,
              agriData: _agriData,
              schemes: _schemes,
              initialSegment: 1,
              onRefresh: _refreshAll,
            ),
          ),
        );
        break;
      case 'health':
        _navKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => NammaHealthScreen(
              language: _language,
              api: _api,
            ),
          ),
        );
        break;
      case 'daily':
        _navKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => NammaDailyServicesScreen(
              language: _language,
              api: _api,
            ),
          ),
        );
        break;
      case 'offline':
        _navKey.currentState?.push(
          MaterialPageRoute(
            builder: (ctx) => NammaOfflineScreen(
              language: _language,
              isOnline: _isOnline,
              api: _api,
              localDb: _localDb,
              onOpenAgri: () {
                Navigator.pop(ctx);
                _openRouteByKey('agri');
              },
              onOpenSchemes: () {
                Navigator.pop(ctx);
                _openRouteByKey('schemes');
              },
            ),
          ),
        );
        break;
      case 'ocr':
        _navKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => NammaOcrScreen(
              language: _language,
              api: _api,
            ),
          ),
        );
        break;
      case 'nearby':
        _navKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => NammaLocationScreen(
              language: _language,
              api: _api,
            ),
          ),
        );
        break;
      case 'saved':
        _navKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => NammaSavedScreen(
              language: _language,
              api: _api,
              dataService: _dataService,
            ),
          ),
        );
        break;
      case 'notifications':
        _navKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => NammaNotificationsScreen(
              language: _language,
              api: _api,
              dataService: _dataService,
            ),
          ),
        );
        break;
      case 'weather':
        _navKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => NammaWeatherScreen(
              language: _language,
              api: _api,
            ),
          ),
        );
        break;
      case 'language':
        _navKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => NammaLanguageScreen(
              currentLanguage: _language,
              onLanguageSelected: _changeLanguage,
            ),
          ),
        );
        break;
      case 'logout':
        NammaAuthService.signOut();
        setState(() => _loggedIn = false);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _homeData['user'] as Map<String, dynamic>? ?? {};
    final offlineCount = (_homeData['offline_cached_count'] as int?) ?? 5;

    return MaterialApp(
      navigatorKey: _navKey,
      title: 'Namma AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7FAF5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF16A34A),
          surface: const Color(0xFFF7FAF5),
        ),
      ),
      home: _showSplash
          ? const NammaSplashScreen()
          : !_languageSelected
              ? NammaLanguageScreen(
                  currentLanguage: _language,
                  onLanguageSelected: _changeLanguage,
                  onContinue: () => setState(() => _languageSelected = true),
                )
              : !_loggedIn
                  ? NammaOnboardingScreen(
                      language: _language,
                      onLanguageChanged: _changeLanguage,
                      onContinue: _handleSignIn,
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final isDesktop = constraints.maxWidth >= 768;

                        final mainContent = Stack(
                          children: [
                            SafeArea(
                              bottom: false,
                              child: IndexedStack(
                                index: _tabIndex,
                                children: [
                                  // TAB 0: HOME DASHBOARD (Screen 5)
                                  NammaHomeScreen(
                                    language: _language,
                                    isOnline: _isOnline,
                                    data: _homeData,
                                    onLanguageChanged: _changeLanguage,
                                    onQuickAsk: _openChatWithQuery,
                                    onOpenDrawer: isDesktop
                                        ? null
                                        : () => _scaffoldKey.currentState
                                            ?.openDrawer(),
                                    onOpenChat: () => _openRouteByKey('chat'),
                                    onOpenAgri: () => _openRouteByKey('agri'),
                                    onOpenSchemes: () =>
                                        _openRouteByKey('schemes'),
                                    onOpenHealth: () =>
                                        _openRouteByKey('health'),
                                    onOpenDailyServices: () =>
                                        _openRouteByKey('daily'),
                                    onOpenVoice: () => _openRouteByKey('voice'),
                                    onOpenNotifications: () =>
                                        _openRouteByKey('notifications'),
                                    onOpenOcr: () => _openRouteByKey('ocr'),
                                    onOpenOfflineCenter: () =>
                                        _openRouteByKey('offline'),
                                    onOpenLocation: () =>
                                        _openRouteByKey('nearby'),
                                    onOpenSaved: () => _openRouteByKey('saved'),
                                    onOpenDisease: () =>
                                        _openRouteByKey('disease'),
                                    onOpenHelplines: () =>
                                        setState(() => _tabIndex = 2),
                                    onOpenProfile: () =>
                                        setState(() => _tabIndex = 3),
                                  ),

                                  // TAB 1: MEESHO-STYLE EXPLORE RAIL
                                  NammaExploreScreen(
                                    language: _language,
                                    onOpenScreen: _openRouteByKey,
                                  ),

                                  // TAB 2: CHAT HISTORY (Screen 14)
                                  NammaHistoryScreen(
                                    language: _language,
                                    api: _api,
                                    dataService: _dataService,
                                    onSelectQuery: _openChatWithQuery,
                                  ),

                                  // TAB 3: PROFILE (Screen 19)
                                  NammaProfileScreen(
                                    language: _language,
                                    isOnline: _isOnline,
                                    user: user,
                                    offlineCount: offlineCount,
                                    onLanguageChanged: _changeLanguage,
                                    onOpenHistory: () =>
                                        setState(() => _tabIndex = 2),
                                    onOpenSaved: () =>
                                        _openRouteByKey('saved'),
                                    onSignOut: () async {
                                      await NammaAuthService.signOut();
                                      try {
                                        await _api.nammaSignOut();
                                      } catch (_) {}
                                      if (mounted) {
                                        setState(() => _loggedIn = false);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),

                            // 4-Tab Bottom Navigation Bar on Mobile
                            if (!isDesktop)
                              Positioned(
                                left: 14,
                                right: 14,
                                bottom:
                                    MediaQuery.of(context).padding.bottom + 10,
                                child: _FourTabBottomNav(
                                  currentIndex: _tabIndex,
                                  language: _language,
                                  onTap: (i) {
                                    HapticFeedback.selectionClick();
                                    setState(() => _tabIndex = i);
                                  },
                                ),
                              ),
                          ],
                        );

                        return Scaffold(
                          key: _scaffoldKey,
                          backgroundColor: const Color(0xFFF7FAF5),
                          drawer: isDesktop
                              ? null
                              : Drawer(
                                  child: _NammaSidebarPanel(
                                    language: _language,
                                    onSelect: (key) {
                                      Navigator.of(context).pop();
                                      _openRouteByKey(key);
                                    },
                                  ),
                                ),
                          body: isDesktop
                              ? Row(
                                  children: [
                                    SizedBox(
                                      width: 260,
                                      child: _NammaSidebarPanel(
                                        language: _language,
                                        onSelect: _openRouteByKey,
                                      ),
                                    ),
                                    const VerticalDivider(
                                      width: 1,
                                      color: Color(0xFFE2EAE4),
                                    ),
                                    Expanded(child: mainContent),
                                  ],
                                )
                              : mainContent,
                        );
                      },
                    ),
    );
  }
}

class _NammaSidebarPanel extends StatelessWidget {
  const _NammaSidebarPanel({
    required this.language,
    required this.onSelect,
  });

  final String language;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final isTa = language == 'ta';
    final items = [
      ('home', Icons.home_rounded, isTa ? 'முகப்பு' : 'Home'),
      ('explore', Icons.grid_view_rounded, isTa ? 'பிரிவுகள்' : 'Explore All'),
      ('chat', Icons.chat_bubble_rounded, isTa ? 'AI அரட்டை' : 'AI Chat'),
      ('voice', Icons.mic_rounded, isTa ? 'குரல் உதவி' : 'Voice Assistant'),
      ('agri', Icons.eco_rounded, isTa ? 'விவசாய தகவல்' : 'Agriculture Info'),
      ('disease', Icons.center_focus_strong_rounded,
          isTa ? 'பயிர் நோய் ஸ்கேன்' : 'Plant Disease Scan'),
      ('schemes', Icons.account_balance_rounded,
          isTa ? 'அரசு திட்டங்கள்' : 'Government Schemes'),
      ('health', Icons.favorite_rounded, isTa ? 'சுகாதாரம்' : 'Healthcare'),
      ('daily', Icons.calendar_month_rounded,
          isTa ? 'தினசரி சேவைகள்' : 'Daily Services'),
      ('offline', Icons.wifi_off_rounded,
          isTa ? 'ஆஃப்லைன் தகவல்' : 'Offline Info'),
      ('history', Icons.history_rounded,
          isTa ? 'அரட்டை வரலாறு' : 'Chat History'),
      ('ocr', Icons.document_scanner_rounded,
          isTa ? 'ஆவண ஸ்கேனர்' : 'Document Scanner'),
      ('nearby', Icons.location_on_rounded,
          isTa ? 'அருகில் சேவைகள்' : 'Nearby Services'),
      ('saved', Icons.bookmark_rounded,
          isTa ? 'சேமிக்கப்பட்டவை' : 'Saved Info'),
      ('notifications', Icons.notifications_rounded,
          isTa ? 'அறிவிப்புகள்' : 'Notifications'),
      ('profile', Icons.person_rounded, isTa ? 'சுயவிவரம்' : 'Profile'),
      ('language', Icons.language_rounded,
          isTa ? 'மொழி தேர்வு' : 'Language Selection'),
      ('logout', Icons.logout_rounded, isTa ? 'வெளியேறு' : 'Logout'),
    ];

    return Material(
      color: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF15803D), Color(0xFF16A34A)],
                ),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/robot-mascot.png',
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Namma AI',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Ask • Learn • Grow',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: items.length,
                itemBuilder: (context, idx) {
                  final item = items[idx];
                  final isLogout = item.$1 == 'logout';
                  return ListTile(
                    dense: true,
                    leading: Icon(
                      item.$2,
                      size: 20,
                      color: isLogout
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF15803D),
                    ),
                    title: Text(
                      item.$3,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isLogout
                            ? const Color(0xFFDC2626)
                            : const Color(0xFF0F2419),
                      ),
                    ),
                    onTap: () => onSelect(item.$1),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FourTabBottomNav extends StatelessWidget {
  const _FourTabBottomNav({
    required this.currentIndex,
    required this.language,
    required this.onTap,
  });

  final int currentIndex;
  final String language;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final isTa = language == 'ta';
    final items = [
      (Icons.home_rounded, Icons.home_outlined, isTa ? 'முகப்பு' : 'Home'),
      (
        Icons.grid_view_rounded,
        Icons.grid_view_outlined,
        isTa ? 'பிரிவுகள்' : 'Explore'
      ),
      (
        Icons.history_rounded,
        Icons.history_rounded,
        isTa ? 'வரலாறு' : 'History'
      ),
      (
        Icons.person_rounded,
        Icons.person_outline_rounded,
        isTa ? 'சுயவிவரம்' : 'Profile'
      ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE2EAE4), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (i) {
          final selected = i == currentIndex;
          final item = items[i];
          return Expanded(
            child: InkWell(
              onTap: () => onTap(i),
              borderRadius: BorderRadius.circular(18),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                decoration: BoxDecoration(
                  color:
                      selected ? const Color(0xFFE8F5E9) : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      selected ? item.$1 : item.$2,
                      size: 22,
                      color: selected
                          ? const Color(0xFF16834A)
                          : Colors.grey.shade400,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.$3,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.5,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected
                            ? const Color(0xFF16834A)
                            : Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
