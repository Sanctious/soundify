import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import 'favorites_api.dart';
import 'playlists_api.dart';

final favoritesApiProvider = Provider<FavoritesApi>(
  (ref) => FavoritesApi(ref.watch(dioProvider)),
);

final playlistsApiProvider = Provider<PlaylistsApi>(
  (ref) => PlaylistsApi(ref.watch(dioProvider)),
);
