import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import 'tracks_api.dart';

final tracksApiProvider = Provider<TracksApi>(
  (ref) => TracksApi(ref.watch(dioProvider)),
);
