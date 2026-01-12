import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/note.dart';
import '../models/note_version.dart';
import 'package:uuid/uuid.dart';
import '../services/storage_service.dart';

import '../services/ai_service.dart';
// import '../services/ollama_service.dart'; // Replaced by local_llm_service
import '../services/local_llm_service.dart';
import '../services/sync_service.dart';

// Service Provider
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

// Supabase Client Provider
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

// AI Settings
enum AIBackend { ollama, embedded }

class AISettings {
  final AIBackend backend;
  final String ollamaModel;
  final String embeddedModelFilename;

  AISettings({
    this.backend = AIBackend.embedded,
    this.ollamaModel = 'qwen:7b',
    this.embeddedModelFilename = '',
  });

  AISettings copyWith({
    AIBackend? backend,
    String? ollamaModel,
    String? embeddedModelFilename,
  }) {
    return AISettings(
      backend: backend ?? this.backend,
      ollamaModel: ollamaModel ?? this.ollamaModel,
      embeddedModelFilename:
          embeddedModelFilename ?? this.embeddedModelFilename,
    );
  }
}

class AISettingsNotifier extends StateNotifier<AISettings> {
  AISettingsNotifier() : super(AISettings());

  void setBackend(AIBackend backend) {
    state = state.copyWith(backend: backend);
  }

  void setOllamaModel(String model) {
    state = state.copyWith(ollamaModel: model);
  }

  void setEmbeddedModel(String filename) {
    state = state.copyWith(embeddedModelFilename: filename);
  }
}

final aiSettingsProvider =
    StateNotifierProvider<AISettingsNotifier, AISettings>((ref) {
      return AISettingsNotifier();
    });

// AI Service Provider
final aiServiceProvider = Provider<AIService>((ref) {
  final settings = ref.watch(aiSettingsProvider);

  switch (settings.backend) {
    case AIBackend.embedded:
      final service = LocalLLMService(useOllama: false);
      if (settings.embeddedModelFilename.isNotEmpty) {
        service.loadEmbeddedModel(settings.embeddedModelFilename);
      }
      return service;
    case AIBackend.ollama:
      return LocalLLMService(useOllama: true, modelName: settings.ollamaModel);
  }
});

// Sync Service Provider
final syncServiceProvider = Provider<SyncService>((ref) {
  final storage = ref.watch(storageServiceProvider);
  // Use Supabase backend if initialized
  // We can't easily check initialization synchronously here, but main ensures it.
  try {
    final client = ref.watch(supabaseClientProvider);
    final backend = SupabaseBackend(client);
    final syncService = SyncService(storage, backend: backend);
    ref.onDispose(() => syncService.dispose());
    return syncService;
  } catch (_) {
    // Fallback if Supabase not ready (e.g. testing)
    final syncService = SyncService(storage);
    ref.onDispose(() => syncService.dispose());
    return syncService;
  }
});

// Settings State
class AppSettings {
  final bool isDarkMode;
  final double fontSize;

  AppSettings({this.isDarkMode = true, this.fontSize = 16.0});

  AppSettings copyWith({bool? isDarkMode, double? fontSize}) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      fontSize: fontSize ?? this.fontSize,
    );
  }
}

class AppSettingsNotifier extends StateNotifier<AppSettings> {
  AppSettingsNotifier() : super(AppSettings());

  void toggleTheme() {
    state = state.copyWith(isDarkMode: !state.isDarkMode);
  }

  void setFontSize(double size) {
    state = state.copyWith(fontSize: size);
  }
}

final appSettingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettings>((ref) {
      return AppSettingsNotifier();
    });

// Notes State
class NotesNotifier extends StateNotifier<AsyncValue<List<Note>>> {
  final StorageService _storage;

  NotesNotifier(this._storage) : super(const AsyncValue.loading()) {
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    try {
      var notes = await _storage.getAllNotes();

      // DEDUPLICATION: Remove notes with identical titles to fix repeating issue
      if (notes.isNotEmpty) {
        final uniqueNotes = <Note>[];
        final seenTitles = <String>{};
        bool deletedAny = false;
        for (final note in notes) {
          if (!seenTitles.contains(note.title)) {
            uniqueNotes.add(note);
            seenTitles.add(note.title);
          } else {
            await _storage.deleteNote(note.id);
            deletedAny = true;
          }
        }
        if (deletedAny) {
          notes = await _storage.getAllNotes();
        }
      }

      if (notes.isEmpty) {
        // Seed sample data for Ontic Notes
        final todoNote = Note(
          title: 'Daily Checklist',
          content: '• Research\n• Moodboard\n• Text Style\n• Color Palette',
          tags: ['work'],
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        );
        final teamNote = Note(
          title: 'Product Sync MOM',
          content:
              'Discussing the feedback from the initial onboarding flow. We need to align on the naming conventions for components...',
          tags: ['team', 'work'],
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
        );
        final designNote = Note(
          title: 'UI Redesign Concept',
          content:
              'Focus on dark mode aesthetics and high-contrast accessibility. Explore vibrant orange as a primary accent color.',
          tags: ['design', 'work'],
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
        );
        final tripNote = Note(
          title: 'Weekend Getaway',
          content:
              'Check travel routes and Airbnb availability for the upcoming family trip.',
          tags: ['personal'],
          isFavorite: true,
          createdAt: DateTime.now().subtract(const Duration(days: 7)),
        );

        await _storage.saveNote(todoNote);
        await _storage.saveNote(teamNote);
        await _storage.saveNote(designNote);
        await _storage.saveNote(tripNote);

        notes = await _storage.getAllNotes();
      }
      state = AsyncValue.data(notes);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addNote(Note note) async {
    await _storage.saveNote(note);
    await _loadNotes();

    // Auto-Tag with AI if enabled?
    // Just an example of using the service:
    // final ai = _ref.read(aiServiceProvider);
    // ...
  }

  Future<void> updateNote(Note note) async {
    await _storage.saveNote(note);
    await _loadNotes();
  }

  Future<void> saveNote(Note note) async {
    // Versioning Logic
    try {
      final existing = await _storage.getNote(note.id);
      if (existing != null && existing.content != note.content) {
        // Content changed, save version
        final versions = await _storage.getNoteVersions(note.id);
        final nextVersion = versions.length + 1;

        final version = NoteVersion(
          id: const Uuid().v4(),
          noteId: note.id,
          versionNumber: nextVersion,
          title: existing.title,
          content: existing.content,
          timestamp: DateTime.now(),
        );
        await _storage.saveVersion(version);
      }
    } catch (_) {
      // Ignore version errors
    }

    await _storage.saveNote(note);
    await _loadNotes();
  }

  Future<void> deleteNote(String id) async {
    await _storage.deleteNote(id);
    await _loadNotes();
  }

  Future<void> search(String query) async {
    if (query.isEmpty) {
      await _loadNotes();
    } else {
      state = const AsyncValue.loading();
      try {
        final notes = await _storage.searchNotes(query);
        state = AsyncValue.data(notes);
      } catch (e, st) {
        state = AsyncValue.error(e, st);
      }
    }
  }
}

final notesProvider =
    StateNotifierProvider<NotesNotifier, AsyncValue<List<Note>>>((ref) {
      final storage = ref.watch(storageServiceProvider);
      return NotesNotifier(storage);
    });

// Single Note Provider Family
final noteProvider = FutureProvider.family<Note?, String>((ref, id) async {
  final storage = ref.watch(storageServiceProvider);
  return storage.getNote(id);
});

// Tags Provider (Derived from Notes)
final tagsProvider = Provider<List<String>>((ref) {
  final notesAsync = ref.watch(notesProvider);
  return notesAsync.when(
    data: (notes) {
      final tags = <String>{};
      for (var note in notes) {
        if (!note.isDeleted && !note.isArchived) {
          tags.addAll(note.tags);
        }
      }
      return tags.toList()..sort();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});
