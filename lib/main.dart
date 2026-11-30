import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/providers.dart';
import 'core/storage/app_preferences.dart';

/// Loads preferences and launches the app inside a Riverpod scope.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await AppPreferences.load();
  runApp(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [appPreferencesProvider.overrideWithValue(prefs)],
      child: const SoundifyApp(),
    ),
  );
}
