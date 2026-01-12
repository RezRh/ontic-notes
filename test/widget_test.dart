import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ontic_notes/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    // Initialize FFI for tests
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: OnticNotesApp()));

    // Verify that the title is present or basic UI loads
    // Since it's async loading (Project list), likely we see a spinner or empty state
    // Just ensuring no crash on startup
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
