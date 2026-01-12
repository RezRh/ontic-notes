import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/note.dart';
import '../models/note_version.dart';

class StorageService {
  static const String _dbName = 'ontic_notes.db';
  static const String _tableName = 'notes';

  Database? _db;
  final List<Note> _webMockNotes = []; // Simple in-memory for web testing

  Future<void> init() async {
    if (kIsWeb) {
      debugPrint("STORAGE: Web detected. Using in-memory storage.");
      return;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName(
            id TEXT PRIMARY KEY,
            title TEXT,
            content TEXT,
            tags TEXT, 
            createdAt TEXT,
            updatedAt TEXT,
            isArchived INTEGER,
            isFavorite INTEGER,
            isDeleted INTEGER,
            isEncrypted INTEGER,
            type INTEGER
          )
          ''');
        await db.execute('''
          CREATE TABLE versions(
            id TEXT PRIMARY KEY,
            noteId TEXT,
            versionNumber INTEGER,
            title TEXT,
            content TEXT,
            timestamp TEXT
          )
          ''');
      },
    );
  }

  // ... (existing methods)

  Future<void> saveVersion(NoteVersion version) async {
    if (kIsWeb) return; // No version history in simple web mock for now
    if (_db == null) await init();

    await _db!.insert(
      'versions',
      version.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<NoteVersion>> getNoteVersions(String noteId) async {
    if (kIsWeb) return [];
    if (_db == null) await init();

    final maps = await _db!.query(
      'versions',
      where: 'noteId = ?',
      whereArgs: [noteId],
      orderBy: 'versionNumber DESC',
    );

    return maps.map((e) => NoteVersion.fromMap(e)).toList();
  }

  // ... (rest of class)

  Future<List<Note>> getAllNotes() async {
    if (kIsWeb) return _webMockNotes.where((n) => !n.isDeleted).toList();

    if (_db == null) await init();
    final maps = await _db!.query(
      _tableName,
      where: 'isDeleted = 0',
      orderBy: 'updatedAt DESC',
    );
    return maps.map((e) {
      final mutableMap = Map<String, dynamic>.from(e);
      if (mutableMap['tags'] is String) {
        try {
          mutableMap['tags'] = jsonDecode(mutableMap['tags']);
        } catch (_) {
          mutableMap['tags'] = [];
        }
      }
      return Note.fromMap(mutableMap);
    }).toList();
  }

  Future<Note?> getNote(String id) async {
    if (kIsWeb) {
      try {
        return _webMockNotes.firstWhere((n) => n.id == id);
      } catch (_) {
        return null;
      }
    }

    if (_db == null) await init();
    final maps = await _db!.query(_tableName, where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      final mutableMap = Map<String, dynamic>.from(maps.first);
      if (mutableMap['tags'] is String) {
        try {
          mutableMap['tags'] = jsonDecode(mutableMap['tags']);
        } catch (_) {
          mutableMap['tags'] = [];
        }
      }
      return Note.fromMap(mutableMap);
    }
    return null;
  }

  final _updateController = StreamController<void>.broadcast();
  Stream<void> get onDatabaseChange => _updateController.stream;

  Future<void> saveNote(Note note) async {
    if (kIsWeb) {
      final index = _webMockNotes.indexWhere((n) => n.id == note.id);
      if (index != -1) {
        _webMockNotes[index] = note;
      } else {
        _webMockNotes.add(note);
      }
      _updateController.add(null);
      return;
    }

    if (_db == null) await init();
    final map = note.toMap();
    map['tags'] = jsonEncode(note.tags);

    await _db!.insert(
      _tableName,
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _updateController.add(null);
  }

  Future<void> deleteNote(String id) async {
    final note = await getNote(id);
    if (note != null) {
      await saveNote(note.copyWith(isDeleted: true));
    }
  }

  Future<void> permanentlyDeleteNote(String id) async {
    if (kIsWeb) {
      _webMockNotes.removeWhere((n) => n.id == id);
      _updateController.add(null);
      return;
    }

    if (_db == null) await init();
    await _db!.delete(_tableName, where: 'id = ?', whereArgs: [id]);
    _updateController.add(null);
  }

  void dispose() {
    _updateController.close();
  }

  Future<List<Note>> searchNotes(String query) async {
    if (kIsWeb) {
      return _webMockNotes
          .where(
            (n) =>
                !n.isDeleted &&
                (n.title.toLowerCase().contains(query.toLowerCase()) ||
                    n.content.toLowerCase().contains(query.toLowerCase())),
          )
          .toList();
    }

    if (_db == null) await init();
    final maps = await _db!.query(
      _tableName,
      where: '(title LIKE ? OR content LIKE ?) AND isDeleted = 0',
      whereArgs: ['%$query%', '%$query%'],
    );
    return maps.map((e) {
      final mutableMap = Map<String, dynamic>.from(e);
      if (mutableMap['tags'] is String) {
        try {
          mutableMap['tags'] = jsonDecode(mutableMap['tags']);
        } catch (_) {
          mutableMap['tags'] = [];
        }
      }
      return Note.fromMap(mutableMap);
    }).toList();
  }
}
