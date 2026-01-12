import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/note.dart';
import 'storage_service.dart';

/// Abstract Backend Interface
abstract class CloudBackend {
  Future<void> pushNotes(List<Note> notes);
  Future<List<Note>> pullNotes(DateTime since);
}

/// Supabase Backend Implementation
class SupabaseBackend implements CloudBackend {
  final SupabaseClient _client;

  SupabaseBackend(this._client);

  @override
  Future<void> pushNotes(List<Note> notes) async {
    if (notes.isEmpty) return;

    final data = notes.map((n) {
      return {
        'id': n.id,
        'title': n.title,
        'content': n.content,
        'tags': n.tags,
        'created_at': n.createdAt.toIso8601String(),
        'updated_at': n.updatedAt.toIso8601String(),
        'is_archived': n.isArchived,
        'is_favorite': n.isFavorite,
        'is_deleted': n.isDeleted,
        'is_encrypted': n.isEncrypted,
        'type': n.type.index, // Send int to DB
      };
    }).toList();

    await _client.from('notes').upsert(data);
    debugPrint("CLOUD: Pushed ${notes.length} notes to Supabase.");
  }

  @override
  Future<List<Note>> pullNotes(DateTime since) async {
    final response = await _client
        .from('notes')
        .select()
        .gt('updated_at', since.toIso8601String());

    final List<dynamic> data = response as List<dynamic>;
    if (data.isEmpty) return [];

    return data.map((map) {
      return Note(
        id: map['id'],
        title: map['title'],
        content: map['content'],
        tags: List<String>.from(map['tags'] ?? []),
        createdAt: DateTime.parse(map['created_at']),
        updatedAt: DateTime.parse(map['updated_at']),
        isArchived: map['is_archived'] ?? false,
        isFavorite: map['is_favorite'] ?? false,
        isDeleted: map['is_deleted'] ?? false,
        isEncrypted: map['is_encrypted'] ?? false,
        type: NoteType.values[map['type'] ?? 0], // Convert int back to Enum
      );
    }).toList();
  }
}

/// Mock Supabase Backend
class MockSupabaseBackend implements CloudBackend {
  @override
  Future<void> pushNotes(List<Note> notes) async {
    await Future.delayed(const Duration(seconds: 1));
    debugPrint("CLOUD: Pushed ${notes.length} notes to Supabase.");
  }

  @override
  Future<List<Note>> pullNotes(DateTime since) async {
    await Future.delayed(const Duration(seconds: 1));
    debugPrint("CLOUD: Checked for updates since $since.");
    return [];
  }
}

class SyncService {
  final StorageService _storage;
  final CloudBackend _backend;
  DateTime _lastSyncTime = DateTime.fromMillisecondsSinceEpoch(0);

  StreamSubscription? _dbSubscription;
  Timer? _debounceTimer;
  bool _isSyncing = false;
  bool _enabled = true; // Toggleable

  SyncService(this._storage, {CloudBackend? backend})
    : _backend = backend ?? MockSupabaseBackend() {
    _init();
  }

  void _init() {
    // Listen for local changes
    _dbSubscription = _storage.onDatabaseChange.listen((_) {
      _triggerSync();
    });

    // Initial sync
    _triggerSync();
  }

  void _triggerSync() {
    if (!_enabled) return;

    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(seconds: 2), () {
      sync();
    });
  }

  Future<void> sync() async {
    if (_isSyncing) return;

    // Check connectivity (skip on web generally unless we want offline-first web)
    if (!kIsWeb) {
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult.contains(ConnectivityResult.none)) {
        debugPrint("SYNC: No internet connection. Skipping.");
        return;
      }
    }

    _isSyncing = true;
    try {
      // 1. Get local changes (naive: all notes updated after lastSync)
      final allNotes = await _storage.getAllNotes();
      final changedNotes = allNotes
          .where((n) => n.updatedAt.isAfter(_lastSyncTime))
          .toList();

      if (changedNotes.isNotEmpty) {
        debugPrint(
          "SYNC: Found ${changedNotes.length} local changes. Pushing...",
        );
        await _backend.pushNotes(changedNotes);
      }

      // 2. Pull remote changes
      final remoteNotes = await _backend.pullNotes(_lastSyncTime);
      if (remoteNotes.isNotEmpty) {
        for (var note in remoteNotes) {
          await _storage.saveNote(note);
        }
      }

      _lastSyncTime = DateTime.now();
      debugPrint("SYNC: Synchronization complete.");
    } catch (e) {
      debugPrint("SYNC: Error during sync: $e");
    } finally {
      _isSyncing = false;
    }
  }

  void enable(bool value) {
    _enabled = value;
    if (value) _triggerSync();
  }

  void dispose() {
    _dbSubscription?.cancel();
    _debounceTimer?.cancel();
  }
}
