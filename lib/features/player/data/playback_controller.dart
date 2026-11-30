import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../../core/config/app_config.dart';
import '../../../shared/models/track.dart';

/// Position, buffered position and duration of the current track.
class PositionData {
  const PositionData(this.position, this.buffered, this.duration);

  final Duration position;
  final Duration buffered;
  final Duration duration;

  /// Playback progress clamped to 0..1.
  double get progress => duration.inMilliseconds == 0
      ? 0
      : (position.inMilliseconds / duration.inMilliseconds).clamp(0, 1);
}

/// Owns the single [AudioPlayer] and its queue of [Track]s.
///
/// Playback runs in the audio_service background service, so it continues
/// with the app closed and is controllable from the media notification.
class PlaybackController {
  PlaybackController([AudioPlayer? player]) : player = player ?? AudioPlayer();

  final AudioPlayer player;
  List<Track> _queue = const [];

  /// Initializes the background service; call once before `runApp`.
  static Future<void> initBackground() => JustAudioBackground.init(
    androidNotificationChannelId: 'ir.soundify.app.playback',
    androidNotificationChannelName: 'پخش موسیقی',
    androidNotificationIcon: 'drawable/ic_stat_soundify',
    androidStopForegroundOnPause: true,
  );

  /// Configures audio focus so calls and unplugged headphones pause playback.
  Future<void> configureSession() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
  }

  List<Track> get queue => _queue;

  /// Track currently loaded, or null when nothing is queued.
  Track? get current {
    final index = player.currentIndex;
    return (index == null || index >= _queue.length) ? null : _queue[index];
  }

  /// Emits the current track whenever the queue position changes.
  Stream<Track?> get currentStream =>
      player.sequenceStateStream.map((_) => current).distinct();

  /// Emits position updates combined with buffering and duration.
  Stream<PositionData> get positionStream => player.positionStream.map(
    (p) => PositionData(
      p,
      player.bufferedPosition,
      player.duration ?? current?.duration ?? Duration.zero,
    ),
  );

  /// Replaces the queue with [tracks] and starts playing at [index].
  ///
  /// Tapping the already playing track of the same queue only resumes it.
  Future<void> playQueue(List<Track> tracks, int index) async {
    if (tracks.isEmpty) return;
    final sameQueue =
        tracks.length == _queue.length &&
        Iterable<int>.generate(tracks.length)
            .every((i) => tracks[i].id == _queue[i].id);
    if (sameQueue && player.currentIndex == index) {
      if (!player.playing) unawaited(player.play());
      return;
    }

    _queue = List.unmodifiable(tracks);
    if (sameQueue) {
      await player.seek(Duration.zero, index: index);
    } else {
      await player.setAudioSources(
        _queue.map(_sourceFor).toList(),
        initialIndex: index,
      );
    }
    unawaited(player.play());
  }

  /// Plays or pauses the current track.
  Future<void> togglePlay() => player.playing ? player.pause() : player.play();

  /// Skips to the next track when one exists.
  Future<void> next() =>
      player.hasNext ? player.seekToNext() : Future<void>.value();

  /// Restarts the track after 3 seconds of playback, otherwise goes back one.
  Future<void> previous() {
    if (player.position > const Duration(seconds: 3) || !player.hasPrevious) {
      return player.seek(Duration.zero);
    }
    return player.seekToPrevious();
  }

  /// Seeks within the current track.
  Future<void> seek(Duration position) => player.seek(position);

  /// Stops playback and clears the queue.
  Future<void> stop() async {
    await player.stop();
    await player.clearAudioSources();
    _queue = const [];
  }

  /// Releases the player.
  Future<void> dispose() => player.dispose();

  AudioSource _sourceFor(Track track) {
    final url = track.streamUrl.isNotEmpty
        ? track.streamUrl
        : '${AppConfig.baseUrl}/tracks/${track.id}/stream/';
    return AudioSource.uri(
      Uri.parse(url),
      tag: MediaItem(
        id: track.id,
        title: track.title,
        artist: track.artist,
        album: track.album,
        duration: track.duration,
        artUri: track.coverUrl.isEmpty ? null : Uri.parse(track.coverUrl),
      ),
    );
  }
}
