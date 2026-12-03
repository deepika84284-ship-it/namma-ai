import 'package:flutter/foundation.dart';
import 'api_service.dart';
import 'auth_service.dart';
import 'local_db_service.dart';
import 'supabase_service.dart';

/// Unified data service for Namma AI.
/// Uses Supabase for user-owned tables (profiles, chat_history, saved_info,
/// schemes, notifications) with graceful fallback to FastAPI & local SQLite.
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
    final client = NammaSupabaseService.clientOrNull;
    final uid = NammaAuthService.currentUserId;
    if (client != null && uid != null) {
      try {
        final payload = <String, dynamic>{
          'id': uid,
          if (fullName != null && fullName.isNotEmpty) 'full_name': fullName,
          if (emailOrPhone != null && emailOrPhone.isNotEmpty)
            'email_or_phone': emailOrPhone,
          if (village != null && village.isNotEmpty) 'village': village,
          if (language != null && language.isNotEmpty) 'language': language,
          if (avatarUrl != null && avatarUrl.isNotEmpty)
            'avatar_url': avatarUrl,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        };
        final rows = await client
            .from('profiles')
            .upsert(payload, onConflict: 'id')
            .select()
            .limit(1);
        if (rows.isNotEmpty) {
          return Map<String, dynamic>.from(rows.first);
        }
      } catch (e) {
        debugPrint('Supabase profile upsert skipped: $e');
      }
    }
    return null;
  }

  Future<Map<String, dynamic>?> fetchProfile() async {
    final client = NammaSupabaseService.clientOrNull;
    final uid = NammaAuthService.currentUserId;
    if (client != null && uid != null) {
      try {
        final rows = await client
            .from('profiles')
            .select()
            .eq('id', uid)
            .limit(1);
        if (rows.isNotEmpty) {
          return Map<String, dynamic>.from(rows.first);
        }
      } catch (e) {
        debugPrint('Supabase profile fetch skipped: $e');
      }
    }
    return null;
  }

  // ----------------------------------------------------------
  // SCHEMES (Publicly readable)
  // ----------------------------------------------------------
  Future<List<Map<String, dynamic>>> fetchSchemes() async {
    final client = NammaSupabaseService.clientOrNull;
    if (client != null) {
      try {
        final rows = await client
            .from('schemes')
            .select()
            .order('is_featured', ascending: false)
            .order('created_at', ascending: false);
        if (rows.isNotEmpty) {
          final list = rows.map((e) => Map<String, dynamic>.from(e)).toList();
          await localDb.saveJson('schemes', list);
          return list;
        }
      } catch (e) {
        debugPrint('Supabase schemes fetch skipped: $e');
      }
    }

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
    final client = NammaSupabaseService.clientOrNull;
    final uid = NammaAuthService.currentUserId;
    if (client != null && uid != null) {
      try {
        final rows = await client
            .from('chat_history')
            .select()
            .eq('user_id', uid)
            .order('created_at', ascending: false)
            .limit(50);
        return rows.map((e) => Map<String, dynamic>.from(e)).toList();
      } catch (e) {
        debugPrint('Supabase chat_history fetch skipped: $e');
      }
    }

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

    final client = NammaSupabaseService.clientOrNull;
    final uid = NammaAuthService.currentUserId;
    if (client != null && uid != null) {
      try {
        await client.from('chat_history').insert({
          'user_id': uid,
          'query_text': queryText,
          'response_text': responseText,
          'category': category,
          'language': language,
          'is_voice': isVoice,
          'source': 'ai',
        });
      } catch (e) {
        debugPrint('Supabase chat_history insert skipped: $e');
      }
    }
  }

  Future<bool> deleteChatHistoryItem(dynamic id) async {
    final client = NammaSupabaseService.clientOrNull;
    final uid = NammaAuthService.currentUserId;
    if (client != null && uid != null && id is String) {
      try {
        await client
            .from('chat_history')
            .delete()
            .eq('id', id)
            .eq('user_id', uid);
        return true;
      } catch (e) {
        debugPrint('Supabase chat_history delete failed: $e');
      }
    }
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
    final client = NammaSupabaseService.clientOrNull;
    final uid = NammaAuthService.currentUserId;
    if (client != null && uid != null) {
      try {
        await client.from('chat_history').delete().eq('user_id', uid);
      } catch (e) {
        debugPrint('Supabase chat_history clear skipped: $e');
      }
    }
    try {
      await api.clearHistory();
    } catch (_) {}
  }

  // ----------------------------------------------------------
  // SAVED INFO
  // ----------------------------------------------------------
  Future<List<Map<String, dynamic>>> fetchSavedItems() async {
    final client = NammaSupabaseService.clientOrNull;
    final uid = NammaAuthService.currentUserId;
    if (client != null && uid != null) {
      try {
        final rows = await client
            .from('saved_info')
            .select()
            .eq('user_id', uid)
            .order('created_at', ascending: false);
        final list = rows.map((e) => Map<String, dynamic>.from(e)).toList();
        await localDb.saveJson('saved_info_cache', list);
        return list;
      } catch (e) {
        debugPrint('Supabase saved_info fetch skipped: $e');
      }
    }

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
    bool savedAnywhere = false;
    final client = NammaSupabaseService.clientOrNull;
    final uid = NammaAuthService.currentUserId;
    if (client != null && uid != null) {
      try {
        await client.from('saved_info').insert({
          'user_id': uid,
          'title': title,
          if (titleTa != null) 'title_ta': titleTa,
          'category': category,
          'content': content,
          if (sourceUrl != null) 'source_url': sourceUrl,
        });
        savedAnywhere = true;
      } catch (e) {
        debugPrint('Supabase saved_info insert failed: $e');
      }
    }

    try {
      await api.saveItem(
        itemType: category,
        title: title,
        content: content,
      );
      savedAnywhere = true;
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
    return savedAnywhere || true;
  }

  Future<void> deleteSavedItem(dynamic id) async {
    final client = NammaSupabaseService.clientOrNull;
    final uid = NammaAuthService.currentUserId;
    if (client != null && uid != null && id is String && !id.startsWith('local_')) {
      try {
        await client
            .from('saved_info')
            .delete()
            .eq('id', id)
            .eq('user_id', uid);
      } catch (e) {
        debugPrint('Supabase saved_info delete skipped: $e');
      }
    }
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
    final client = NammaSupabaseService.clientOrNull;
    final uid = NammaAuthService.currentUserId;
    if (client != null && uid != null) {
      try {
        final rows = await client
            .from('notifications')
            .select()
            .order('created_at', ascending: false)
            .limit(30);
        if (rows.isNotEmpty) {
          return rows.map((e) => Map<String, dynamic>.from(e)).toList();
        }
      } catch (e) {
        debugPrint('Supabase notifications fetch skipped: $e');
      }
    }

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
    final client = NammaSupabaseService.clientOrNull;
    final uid = NammaAuthService.currentUserId;
    if (client != null && uid != null) {
      try {
        await client
            .from('notifications')
            .update({'is_read': true}).eq('user_id', uid);
      } catch (e) {
        debugPrint('Supabase notifications update skipped: $e');
      }
    }
    try {
      await api.markAllNotificationsRead();
    } catch (_) {}
  }
}
