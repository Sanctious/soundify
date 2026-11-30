import 'package:dio/dio.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_guard.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/models/track.dart';

/// Endpoints for the signed-in user's liked tracks.
class FavoritesApi {
  FavoritesApi(this._dio);

  final Dio _dio;

  /// Lists liked tracks, most recently added first.
  Future<Paginated<Track>> list({int page = 1, int pageSize = 20}) =>
      guardApi(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/favorites',
          queryParameters: {'page': page, 'page_size': pageSize.clamp(1, 50)},
        );
        return Paginated.fromJson(
          res.data!,
          (json) => Track.fromJson(json, isFavorite: true),
        );
      });

  /// Likes [trackId]; liking an already liked track succeeds.
  Future<void> add(String trackId) async {
    try {
      await guardApi(
        () => _dio.post<dynamic>('/favorites', data: {'track_id': trackId}),
      );
    } on AppException catch (e) {
      if (e.code != 'already_favorited') rethrow;
    }
  }

  /// Removes [trackId] from the liked tracks.
  Future<void> remove(String trackId) =>
      guardApi(() => _dio.delete<dynamic>('/favorites/$trackId'));
}
