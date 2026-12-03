import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

class ZenithApiService {
  ZenithApiService({String? baseUrl}) : baseUrl = baseUrl ?? _defaultBaseUrl();

  final String baseUrl;
  String? _accessToken;

  static String _defaultBaseUrl() {
    const envUrl = String.fromEnvironment('API_BASE_URL');
    if (envUrl.isNotEmpty) return envUrl;
    if (kIsWeb) return 'https://deepika84284-ship-it-namma-ai-wthl.vercel.app';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'https://deepika84284-ship-it-namma-ai-wthl.vercel.app';
    }
    return 'https://deepika84284-ship-it-namma-ai-wthl.vercel.app';
  }

  Map<String, String> _headers({bool jsonBody = false}) => {
        if (jsonBody) 'Content-Type': 'application/json',
        if (_accessToken != null) 'Authorization': 'Bearer $_accessToken',
      };

  Map<String, dynamic> _handleResponse(http.Response res) {
    dynamic decoded = {};
    if (res.body.isNotEmpty) {
      try {
        decoded = jsonDecode(res.body);
      } catch (_) {
        decoded = {'detail': res.body};
      }
    }
    if (res.statusCode >= 400) {
      final rawDetail = decoded is Map && decoded['detail'] != null
          ? decoded['detail'].toString()
          : '';
      String message;
      if (res.statusCode == 404) {
        message = rawDetail.isNotEmpty && rawDetail != 'Not Found'
            ? rawDetail
            : 'Requested service endpoint is unavailable (404).';
      } else if (res.statusCode == 503) {
        message = rawDetail.isNotEmpty
            ? rawDetail
            : 'Service temporarily unavailable (503).';
      } else if (res.statusCode >= 500) {
        message = rawDetail.isNotEmpty
            ? rawDetail
            : 'Server error (${res.statusCode}). Please try again.';
      } else {
        message = rawDetail.isNotEmpty
            ? rawDetail
            : 'Request failed (${res.statusCode})';
      }
      throw ApiException(res.statusCode, message);
    }
    return decoded as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final res = await http
        .get(Uri.parse('$baseUrl$path'), headers: _headers())
        .timeout(const Duration(seconds: 8));
    return _handleResponse(res);
  }

  Future<Map<String, dynamic>> _post(String path, [Map<String, dynamic>? body]) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl$path'),
          headers: _headers(jsonBody: true),
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(const Duration(seconds: 20));
    return _handleResponse(res);
  }

  Future<Map<String, dynamic>> _patch(String path, Map<String, dynamic> body) async {
    final res = await http
        .patch(
          Uri.parse('$baseUrl$path'),
          headers: _headers(jsonBody: true),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 8));
    return _handleResponse(res);
  }

  Future<Map<String, dynamic>> _delete(String path) async {
    final res = await http
        .delete(Uri.parse('$baseUrl$path'), headers: _headers())
        .timeout(const Duration(seconds: 8));
    return _handleResponse(res);
  }

  // Health Check
  Future<Map<String, dynamic>> getServerHealth() => _get('/health');

  // /api/auth
  Future<Map<String, dynamic>> nammaGoogleSignIn({
    String provider = 'google',
    String? idToken,
    String? name,
    String? village,
  }) async {
    final res = await _post('/api/auth/google', {
      'provider': provider,
      if (idToken != null && idToken.isNotEmpty) 'id_token': idToken,
      if (name != null && name.isNotEmpty) 'name': name,
      if (village != null && village.isNotEmpty) 'village': village,
    });
    _accessToken = res['access_token'] as String?;
    return res;
  }

  Future<Map<String, dynamic>> registerUser({
    required String name,
    required String emailOrPhone,
    required String password,
    String village = 'Thanjavur',
    String language = 'ta',
  }) async {
    final res = await _post('/api/auth/register', {
      'name': name,
      'email_or_phone': emailOrPhone,
      'password': password,
      'village': village,
      'language': language,
    });
    _accessToken = res['access_token'] as String?;
    return res;
  }

  Future<Map<String, dynamic>> loginUser({
    required String emailOrPhone,
    required String password,
  }) async {
    final res = await _post('/api/auth/login', {
      'email_or_phone': emailOrPhone,
      'password': password,
    });
    _accessToken = res['access_token'] as String?;
    return res;
  }

  Future<Map<String, dynamic>> nammaSignOut() async {
    final res = await _post('/api/auth/logout');
    _accessToken = null;
    return res;
  }

  // /api/profile
  Future<Map<String, dynamic>> getProfile() => _get('/api/profile');

  Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? village,
    String? language,
  }) =>
      _patch('/api/profile', {
        if (name != null) 'name': name,
        if (village != null) 'village': village,
        if (language != null) 'language': language,
      });

  Future<Map<String, dynamic>> updateNammaLanguage(String language) =>
      _patch('/api/profile/language', {'language': language});

  // /api/chat & /api/voice
  Future<Map<String, dynamic>> askNammaAi({
    required String queryText,
    bool isVoice = false,
    String language = 'ta',
    String? category,
    String responseLength = 'simple',
  }) {
    if (isVoice) {
      return _post('/api/voice/query', {
        'transcript': queryText,
        'language': language,
        'response_length': responseLength,
      });
    }
    return _post('/api/chat', {
      'query_text': queryText,
      'language': language,
      'response_length': responseLength,
      if (category != null) 'category': category,
    });
  }

  // /api/history
  Future<Map<String, dynamic>> getHistory() => _get('/api/history');

  Future<Map<String, dynamic>> deleteHistoryItem(int id) => _delete('/api/history/$id');

  Future<Map<String, dynamic>> clearHistory() => _delete('/api/history');

  // /api/agriculture
  Future<Map<String, dynamic>> getNammaAgriculture() => _get('/api/agriculture');

  Future<Map<String, dynamic>> diagnoseCrop({
    required String cropName,
    required String symptom,
    String language = 'ta',
    List<int>? imageBytes,
    String? fileName,
  }) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/api/agriculture/diagnose'));
    if (_accessToken != null) {
      req.headers['Authorization'] = 'Bearer $_accessToken';
    }
    req.fields['crop_name'] = cropName;
    req.fields['symptom'] = symptom;
    req.fields['language'] = language;
    if (imageBytes != null && imageBytes.isNotEmpty) {
      req.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: fileName ?? 'plant_leaf.jpg',
        ),
      );
    }
    final streamed = await req.send().timeout(const Duration(seconds: 30));
    final res = await http.Response.fromStream(streamed);
    return _handleResponse(res);
  }

  // /api/schemes
  Future<Map<String, dynamic>> getNammaSchemes({
    String? query,
    String? category,
  }) {
    final params = <String, String>{};
    if (query != null && query.isNotEmpty) params['q'] = query;
    if (category != null && category.isNotEmpty) params['category'] = category;
    final qs = params.isEmpty
        ? ''
        : '?${params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';
    return _get('/api/schemes$qs');
  }

  Future<Map<String, dynamic>> toggleSchemeOffline(int schemeId) =>
      _post('/api/schemes/$schemeId/toggle-offline');

  Future<Map<String, dynamic>> recommendSchemes({
    String? farmerType,
    double? landSizeAcres,
    String? gender,
    String language = 'ta',
  }) =>
      _post('/api/schemes/recommend', {
        if (farmerType != null) 'farmer_type': farmerType,
        if (landSizeAcres != null) 'land_size_acres': landSizeAcres,
        if (gender != null) 'gender': gender,
        'language': language,
      });

  // /api/ocr (Document Scanner & Understanding)
  Future<Map<String, dynamic>> scanDocument({
    required List<int> fileBytes,
    required String fileName,
    String docType = 'general',
    String language = 'ta',
  }) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/api/ocr/scan'));
    if (_accessToken != null) {
      req.headers['Authorization'] = 'Bearer $_accessToken';
    }
    req.fields['doc_type'] = docType;
    req.fields['language'] = language;
    req.files.add(http.MultipartFile.fromBytes('file', fileBytes, filename: fileName));
    final streamed = await req.send().timeout(const Duration(seconds: 25));
    final res = await http.Response.fromStream(streamed);
    return _handleResponse(res);
  }

  Future<Map<String, dynamic>> askAboutDocument({
    required int docId,
    required String question,
    String language = 'ta',
  }) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/api/ocr/ask'));
    if (_accessToken != null) {
      req.headers['Authorization'] = 'Bearer $_accessToken';
    }
    req.fields['doc_id'] = docId.toString();
    req.fields['question'] = question;
    req.fields['language'] = language;
    final streamed = await req.send().timeout(const Duration(seconds: 20));
    final res = await http.Response.fromStream(streamed);
    return _handleResponse(res);
  }

  // /api/saved
  Future<Map<String, dynamic>> getSavedItems([String? itemType]) {
    final path = itemType != null ? '/api/saved?item_type=$itemType' : '/api/saved';
    return _get(path);
  }

  Future<Map<String, dynamic>> saveItem({
    required String itemType,
    required String title,
    required String content,
    String metaData = '{}',
  }) =>
      _post('/api/saved', {
        'item_type': itemType,
        'title': title,
        'content': content,
        'meta_data': metaData,
      });

  Future<Map<String, dynamic>> deleteSavedItem(int itemId) => _delete('/api/saved/$itemId');

  // /api/notifications
  Future<Map<String, dynamic>> getNotifications() => _get('/api/notifications');

  Future<Map<String, dynamic>> markNotificationRead(int id) =>
      _patch('/api/notifications/$id/read', {});

  Future<Map<String, dynamic>> markAllNotificationsRead() =>
      _post('/api/notifications/read-all');

  // /api/analytics
  Future<Map<String, dynamic>> getAnalyticsSummary() => _get('/api/analytics');

  // /api/location
  Future<Map<String, dynamic>> getNearbyServices({String? category, double? lat, double? lon}) {
    final params = <String, String>{};
    if (category != null) params['category'] = category;
    if (lat != null) params['lat'] = lat.toString();
    if (lon != null) params['lon'] = lon.toString();
    final qs = params.isEmpty
        ? ''
        : '?${params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';
    return _get('/api/location/nearby$qs');
  }

  // /api/offline
  Future<Map<String, dynamic>> syncOfflineData({
    required List<Map<String, dynamic>> queries,
  }) =>
      _post('/api/offline/sync', {
        'client_timestamp': DateTime.now().toIso8601String(),
        'queries': queries,
      });

  // /api/health & /api/services/daily
  Future<Map<String, dynamic>> getHealthInfo() => _get('/api/health');

  Future<Map<String, dynamic>> getDailyServices() => _get('/api/services/daily');

  // /api/weather
  Future<Map<String, dynamic>> getWeather({
    String city = 'Thanjavur',
    double? lat,
    double? lon,
  }) {
    final params = <String, String>{'city': city};
    if (lat != null) params['lat'] = lat.toString();
    if (lon != null) params['lon'] = lon.toString();
    final qs =
        '?${params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';
    return _get('/api/weather$qs');
  }

  // /api/auth/otp
  Future<Map<String, dynamic>> sendEmailOtp(String email) =>
      _post('/api/auth/otp/send', {'email': email});

  Future<Map<String, dynamic>> verifyEmailOtp({
    required String email,
    required String otp,
    String? name,
    String? village,
  }) async {
    final res = await _post('/api/auth/otp/verify', {
      'email': email,
      'otp': otp,
      if (name != null) 'name': name,
      if (village != null) 'village': village,
    });
    _accessToken = res['access_token'] as String?;
    return res;
  }

  // /api/agriculture/recommend
  Future<Map<String, dynamic>> recommendCrops({
    required String soilType,
    String location = 'Thanjavur',
    String season = 'Kuruvai',
    String waterAvailability = 'Moderate',
    String language = 'ta',
  }) =>
      _post('/api/agriculture/recommend', {
        'soil_type': soilType,
        'location': location,
        'season': season,
        'water_availability': waterAvailability,
        'language': language,
      });

  // /api/app/update
  Future<Map<String, dynamic>> checkAppUpdate({
    required String currentVersion,
    required int versionCode,
    String platform = 'android',
  }) {
    final qs =
        '?current_version=${Uri.encodeComponent(currentVersion)}&version_code=$versionCode&platform=${Uri.encodeComponent(platform)}';
    return _get('/api/app/update$qs');
  }
}
