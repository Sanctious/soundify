import 'package:dio/dio.dart';

import '../../../core/network/api_guard.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/models/track.dart';

/// Sort orders accepted by the tracks list endpoint.
enum TrackOrdering {
  newest('-created_at'),
  oldest('created_at'),
  titleAsc('title'),
  titleDesc('-title'),
  shortest('duration'),
  longest('-duration');

  const TrackOrdering(this.value);

  final String value;
}

/// Catalog endpoints: track lists, search, featured tracks and details.
class TracksApi {
  TracksApi(this._dio);

  static const int maxPageSize = 50;
  static const Duration _searchTimeout = Duration(seconds: 40);

  final Dio _dio;

  /// Lists tracks, optionally searching by [query] or filtering by [artist].
  ///
  /// [cancelToken] aborts the request when a newer search supersedes it.
  ///
  /// Searches can be slow on the first lookup of a term because the server
  /// fetches missing results from its upstream source.
  Future<Paginated<Track>> list({
    String? query,
    String? artist,
    TrackOrdering ordering = TrackOrdering.newest,
    int page = 1,
    int pageSize = 20,
    CancelToken? cancelToken,
  }) => guardApi(() async {
    final q = query?.trim();
    final res = await _dio.get<Map<String, dynamic>>(
      '/tracks',
      queryParameters: {
        if (q != null && q.isNotEmpty) 'q': q,
        if (artist != null && artist.isNotEmpty) 'artist': artist,
        'ordering': ordering.value,
        'page': page,
        'page_size': pageSize.clamp(1, maxPageSize),
      },
      options: (q != null && q.isNotEmpty)
          ? Options(receiveTimeout: _searchTimeout)
          : null,
      cancelToken: cancelToken,
    );
    return Paginated.fromJson(res.data!, Track.fromJson);
  });

  /// Lists editor-featured tracks.
  Future<Paginated<Track>> featured({int page = 1, int pageSize = 20}) =>
      guardApi(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/tracks/featured',
          queryParameters: {
            'page': page,
            'page_size': pageSize.clamp(1, maxPageSize),
          },
        );
        return Paginated.fromJson(res.data!, Track.fromJson);
      });

  /// Fetches a single track by [id].
  Future<Track> byId(String id) => guardApi(() async {
    final res = await _dio.get<Map<String, dynamic>>('/tracks/$id');
    return Track.fromJson(res.data!);
  });
}
