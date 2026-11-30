import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../shared/models/track.dart';
import '../../auth/presentation/session_controller.dart';
import '../data/playback_controller.dart';

final playbackControllerProvider = Provider<PlaybackController>((ref) {
  final controller = PlaybackController();
  controller.configureSession();
  ref.listen(sessionControllerProvider, (previous, next) {
    if (next.status == SessionStatus.unauthenticated) controller.stop();
  });
  ref.onDispose(controller.dispose);
  return controller;
});

final currentTrackProvider = StreamProvider<Track?>(
  (ref) => ref.watch(playbackControllerProvider).currentStream,
);

final playerStateProvider = StreamProvider<PlayerState>(
  (ref) => ref.watch(playbackControllerProvider).player.playerStateStream,
);

final positionDataProvider = StreamProvider<PositionData>(
  (ref) => ref.watch(playbackControllerProvider).positionStream,
);

final playbackErrorProvider = StreamProvider<PlayerException>(
  (ref) => ref.watch(playbackControllerProvider).player.errorStream,
);
