import 'package:go_router/go_router.dart';
import 'screens/home_screen.dart';
import 'screens/editor_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/graph_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/search_screen.dart';
import 'screens/export_screen.dart';
import 'screens/template_picker_screen.dart';
import 'screens/archive_screen.dart';

import 'screens/version_history_screen.dart';

final router = GoRouter(
  initialLocation: '/onboarding',
  routes: [
    // Onboarding / Splash
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),

    // Home Dashboard
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),

    // Note Editor
    GoRoute(
      path: '/note/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return EditorScreen(noteId: id);
      },
    ),

    // Version History
    GoRoute(
      path: '/versions/:noteId',
      builder: (context, state) {
        final noteId = state.pathParameters['noteId']!;
        return VersionHistoryScreen(noteId: noteId);
      },
    ),

    // Settings
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),

    // Graph View
    GoRoute(path: '/graph', builder: (context, state) => const GraphScreen()),

    // Search
    GoRoute(path: '/search', builder: (context, state) => const SearchScreen()),

    // Export
    GoRoute(path: '/export', builder: (context, state) => const ExportScreen()),

    // Template Picker
    GoRoute(
      path: '/templates',
      builder: (context, state) => const TemplatePickerScreen(),
    ),

    // Archive
    GoRoute(
      path: '/archive',
      builder: (context, state) => const ArchiveScreen(),
    ),
  ],
);
