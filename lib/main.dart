import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'state/providers.dart';
import 'ui/theme.dart';
import 'ui/router.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Desktop SQLite Support
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://ihzhzldeiaptrtybakfg.supabase.co',
    anonKey: 'sb_publishable_7fDwst6iU9bj3rWr1jc6Uw_XndtUa1t',
  );

  runApp(const ProviderScope(child: OnticNotesApp()));
}

class OnticNotesApp extends ConsumerWidget {
  const OnticNotesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Initialize Sync Service to start background worker
    ref.watch(syncServiceProvider);

    return MaterialApp.router(
      title: 'Ontic Notes',
      theme: AppTheme.darkTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark, // Always dark for Pinotes
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
