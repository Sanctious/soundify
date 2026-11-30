# Local patches

Vendored from `just_audio_background` 0.0.1-beta.17 (MIT) and used through
`dependency_overrides` in the app's `pubspec.yaml`.

- Notification controls are always previous / play-pause / next; the Stop
  button is removed (pausing and dismissing the notification still stop).
- Previous restarts the track after 3 seconds or on the first track, matching
  the in-app player.
