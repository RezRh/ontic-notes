# Ontic Notes

A long-lasting, cross-platform personal knowledge app built with Flutter.

## Features

**Core:**
- 📝 Markdown + Rich Text Hybrid Editor
- 🏷️ Organization with Tags and Search (SQLite based)
- 🔒 Offline-first architecture
- 🌓 Dark/Light Mode

**Advanced (Stubs included):**
- 🤖 AI Assistant (Stubbed in `lib/services/ai_service.dart`)
- 🕸️ Knowledge Graph (Placeholder in `lib/ui/screens/graph_screen.dart`)
- ☁️ Cloud Sync (Stubbed architecture)
- 🔌 Plugin System (Folder structure ready)

## Project Structure

```
lib/
├── models/         # Data models (Note, Settings)
├── services/       # Logic for Storage, AI, Auth
├── state/          # Riverpod providers
├── ui/             
│   ├── screens/    # Full page widgets
│   ├── widgets/    # Reusable components
│   └── theme.dart  # Design system
├── utils/          # Constants and helpers
└── main.dart       # Entry point
```

## Getting Started

1.  **Dependencies:**
    Run `flutter pub get` to install dependencies.

2.  **Code Generation (Optional for future):**
    If you switch to code generation (Freezed), run:
    `dart run build_runner build`

3.  **Run:**
    `flutter run`

## Enabling Optional Features

### AI Integration
Edit `lib/services/ai_service.dart`. Implement `AIService` using your provider of choice (e.g., OpenRouter API).
Then, in `lib/ui/screens/editor_screen.dart`, add a button to call `ref.read(notesProvider.notifier).enhanceNote()`.

### Cloud Sync
Implement a `SyncService` in `lib/services/`.
Monitor `storageServiceProvider` changes and push to backend.

## Architecture Notes
- Unidirectional Data Flow with **Riverpod**.
- **SQLite** for robust offline storage and search.
- **GoRouter** for declarative navigation.
