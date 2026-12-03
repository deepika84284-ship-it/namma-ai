import 'api_service.dart';
import 'local_db_service.dart';

/// Unified data service for Namma AI.
/// Uses the Python FastAPI backend (ZenithApiService) with local SQLite
/// caching (LocalDbService) for offline resilience.
class NammaDataService {
  NammaDataService({
    required this.api,
    required this.localDb,
  });

  final ZenithApiService api;
  final LocalDbService localDb;

  // ----------------------------------------------------------
  // PROFILES
  // ----------------------------------------------------------
  Future<Map<String, dynamic>?> syncProfile({
    String? fullName,
    String? emailOrPhone,
    String? village,
    String? language,
    String? avatarUrl,
  }) async {
    try {
      final res = await api.updateProfile(
        name: fullName,
        village: village,
        language: language,
      );
      await localDb.saveJson('profile_cache', res);
      return res;
    } catch (_) {
      final cached = await localDb.loadJson('profile_cache');
      if (cached is Map) return Map<String, dynamic>.from(cached);
    }
    return null;
  }

  Future<Map<String, dynamic>?> fetchProfile() async {
    try {
      final res = await api.getProfile();
      await localDb.saveJson('profile_cache', res);
      return res;
    } catch (_) {
      final cached = await localDb.loadJson('profile_cache');
      if (cached is Map) return Map<String, dynamic>.from(cached);
    }
    return null;
  }

  // ----------------------------------------------------------
  // SCHEMES
  // ----------------------------------------------------------
  Future<List<Map<String, dynamic>>> fetchSchemes() async {
    try {
      final res = await api.getNammaSchemes();
      final list = (res['schemes'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (list.isNotEmpty) {
        await localDb.saveJson('schemes', list);
        return list;
      }
    } catch (_) {}

    final cached = await localDb.loadJson('schemes');
    if (cached is List) {
      return cached.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }

  // ----------------------------------------------------------
  // CHAT HISTORY
  // ----------------------------------------------------------
  Future<List<Map<String, dynamic>>> fetchChatHistory() async {
    try {
      final res = await api.getHistory();
      final list = (res['history'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (list.isNotEmpty) return list;
    } catch (_) {}

    return localDb.loadChatHistory();
  }

  Future<void> saveChatMessage({
    required String queryText,
    required String responseText,
    bool isVoice = false,
    String language = 'ta',
    String category = 'general',
  }) async {
    await localDb.saveChatItem({
      'query_text': queryText,
      'response_text': responseText,
      'is_voice': isVoice ? 1 : 0,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<bool> deleteChatHistoryItem(dynamic id) async {
    if (id is int) {
      try {
        await api.deleteHistoryItem(id);
        return true;
      } catch (_) {}
    }
    return false;
  }

  Future<void> clearChatHistory() async {
    await localDb.clearChatHistory();
    try {
      await api.clearHistory();
    } catch (_) {}
  }

  // ----------------------------------------------------------
  // SAVED INFO
  // ----------------------------------------------------------
  Future<List<Map<String, dynamic>>> fetchSavedItems() async {
    try {
      final res = await api.getSavedItems();
      final list = ((res['saved_items'] ?? res['items']) as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (list.isNotEmpty) {
        await localDb.saveJson('saved_info_cache', list);
        return list;
      }
    } catch (_) {}

    final cached = await localDb.loadJson('saved_info_cache');
    if (cached is List) {
      return cached.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }

  Future<bool> saveInfoItem({
    required String title,
    String? titleTa,
    required String category,
    required String content,
    String? sourceUrl,
  }) async {
    try {
      await api.saveItem(
        itemType: category,
        title: title,
        content: content,
      );
    } catch (_) {}

    final cached = await localDb.loadJson('saved_info_cache');
    final list = cached is List
        ? cached.map((e) => Map<String, dynamic>.from(e as Map)).toList()
        : <Map<String, dynamic>>[];
    list.insert(0, {
      'id': 'local_${DateTime.now().millisecondsSinceEpoch}',
      'title': title,
      'title_ta': titleTa ?? title,
      'category': category,
      'content': content,
      'created_at': DateTime.now().toIso8601String(),
    });
    await localDb.saveJson('saved_info_cache', list);
    return true;
  }

  Future<void> deleteSavedItem(dynamic id) async {
    if (id is int) {
      try {
        await api.deleteSavedItem(id);
      } catch (_) {}
    }
    final cached = await localDb.loadJson('saved_info_cache');
    if (cached is List) {
      final list = cached
          .map((e) => Map<String, dynamic>.from(e as Map))
          .where((e) => e['id'] != id)
          .toList();
      await localDb.saveJson('saved_info_cache', list);
    }
  }

  // ----------------------------------------------------------
  // NOTIFICATIONS
  // ----------------------------------------------------------
  Future<List<Map<String, dynamic>>> fetchNotifications() async {
    try {
      final res = await api.getNotifications();
      final list = (res['notifications'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (list.isNotEmpty) return list;
    } catch (_) {}

    return [];
  }

  Future<void> markAllNotificationsRead() async {
    try {
      await api.markAllNotificationsRead();
    } catch (_) {}
  }
}
