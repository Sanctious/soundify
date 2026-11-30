import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/providers.dart';
import 'core/storage/app_preferences.dart';
import 'features/player/data/playback_controller.dart';

/// Starts the audio service, loads preferences and launches the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PlaybackController.initBackground();
  final prefs = await AppPreferences.load();
  runApp(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [appPreferencesProvider.overrideWithValue(prefs)],
      child: const SoundifyApp(),
    ),
  );
}
