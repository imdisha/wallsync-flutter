import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:convert';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database?> get database async {
    if (kIsWeb) return null; // Don't use SQLite on web
    if (_database != null) return _database!;
    _database = await _initDB('wallsync.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE cached_data (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        module_name TEXT NOT NULL,
        data TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        UNIQUE(module_name)
      )
    ''');
  }

  Future<void> cacheData(String moduleName, String data) async {
    if (kIsWeb) {
      // Use SharedPreferences on web
      final prefs = await SharedPreferences.getInstance();
      final cacheData = {
        'data': data,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
      await prefs.setString('cache_$moduleName', jsonEncode(cacheData));
    } else {
      // Use SQLite on mobile
      final db = await database;
      await db!.insert(
        'cached_data',
        {
          'module_name': moduleName,
          'data': data,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<String?> getCachedData(String moduleName) async {
    if (kIsWeb) {
      // Use SharedPreferences on web
      final prefs = await SharedPreferences.getInstance();
      final cacheDataString = prefs.getString('cache_$moduleName');

      if (cacheDataString == null) return null;

      try {
        final cacheData = jsonDecode(cacheDataString) as Map<String, dynamic>;
        final timestamp = cacheData['timestamp'] as int;
        final cacheAge = DateTime.now()
            .difference(DateTime.fromMillisecondsSinceEpoch(timestamp));

        // Cache valid for 1 hour
        if (cacheAge.inHours < 1) {
          return cacheData['data'] as String;
        }
      } catch (e) {
        print('Error parsing cached data: $e');
      }

      return null;
    } else {
      // Use SQLite on mobile
      final db = await database;
      final result = await db!.query(
        'cached_data',
        where: 'module_name = ?',
        whereArgs: [moduleName],
      );

      if (result.isEmpty) return null;

      final timestamp = result.first['timestamp'] as int;
      final cacheAge = DateTime.now()
          .difference(DateTime.fromMillisecondsSinceEpoch(timestamp));

      // Cache valid for 1 hour
      if (cacheAge.inHours < 1) {
        return result.first['data'] as String;
      }

      return null;
    }
  }

  Future<void> clearCache() async {
    if (kIsWeb) {
      // Clear SharedPreferences cache on web
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().where((key) => key.startsWith('cache_'));
      for (final key in keys) {
        await prefs.remove(key);
      }
    } else {
      // Clear SQLite cache on mobile
      final db = await database;
      await db!.delete('cached_data');
    }
  }
}
