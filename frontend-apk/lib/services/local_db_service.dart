import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class LocalDbService {
  Database? _db;

  Future<Database?> _getDb() async {
    if (kIsWeb) return null;
    if (_db != null) return _db;
    try {
      final dbPath = await getDatabasesPath();
      _db = await openDatabase(
        p.join(dbPath, 'namma_ai_offline.db'),
        version: 1,
        onCreate: (db, _) async {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS cached_kv (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE IF NOT EXISTS offline_history (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              query_text TEXT NOT NULL,
              response_text TEXT NOT NULL,
              is_voice INTEGER NOT NULL DEFAULT 0,
              created_at TEXT NOT NULL
            )
          ''');
        },
      );
      return _db;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveJson(String key, Object value) async {
    final db = await _getDb();
    if (db == null) return;
    await db.insert(
      'cached_kv',
      {'key': key, 'value': jsonEncode(value)},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<dynamic> loadJson(String key) async {
    final db = await _getDb();
    if (db == null) return null;
    final rows = await db.query('cached_kv', where: 'key = ?', whereArgs: [key]);
    if (rows.isEmpty) return null;
    return jsonDecode(rows.first['value'] as String);
  }

  Future<void> saveChatItem(Map<String, dynamic> item) async {
    final db = await _getDb();
    if (db == null) return;
    await db.insert('offline_history', {
      'query_text': item['query_text'] ?? '',
      'response_text': item['response_text'] ?? '',
      'is_voice': item['is_voice'] ?? 0,
      'created_at': item['created_at'] ?? DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> loadChatHistory() async {
    final db = await _getDb();
    if (db == null) return [];
    final rows = await db.query('offline_history', orderBy: 'id DESC', limit: 30);
    return rows.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> clearChatHistory() async {
    final db = await _getDb();
    if (db == null) return;
    await db.delete('offline_history');
  }

  Future<int> getOfflineHistoryCount() async {
    final db = await _getDb();
    if (db == null) return 0;
    final res = await db.rawQuery('SELECT COUNT(*) as count FROM offline_history');
    return Sqflite.firstIntValue(res) ?? 0;
  }
}
