import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Fake HTTP adapter that records requests and replies with canned JSON.
class RecordingAdapter implements HttpClientAdapter {
  RecordingAdapter(this.reply);

  final ({int status, Object? body}) Function(RequestOptions options) reply;
  final List<RequestOptions> requests = [];
  final List<Object?> bodies = [];

  RequestOptions get last => requests.last;
  Object? get lastBody => bodies.last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final raw = requestStream == null
        ? null
        : await utf8.decoder.bind(requestStream.map((c) => c.toList())).join();
    bodies.add(raw == null || raw.isEmpty ? null : jsonDecode(raw));
    final r = reply(options);
    return ResponseBody.fromString(
      r.body == null ? '' : jsonEncode(r.body),
      r.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Creates a [Dio] backed by [adapter].
Dio fakeDio(RecordingAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://test'))..httpClientAdapter = adapter;

/// Builds a server-shaped track payload.
Map<String, dynamic> trackJson(String id, {int? position}) => {
  'id': id,
  'title': 'Title $id',
  'artist': 'Artist',
  'album': 'Album',
  'cover_url': 'https://example.com/$id.jpg',
  'duration': 200,
  'stream_url': 'https://example.com/$id/stream/',
  'position': ?position,
};

/// Wraps [results] in the paginated envelope.
Map<String, dynamic> page(List<Object> results, {String? next}) => {
  'count': results.length,
  'next': next,
  'previous': null,
  'results': results,
};
