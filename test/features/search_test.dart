import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/features/catalog/data/catalog_providers.dart';
import 'package:soundify/features/catalog/data/tracks_api.dart';
import 'package:soundify/features/search/presentation/search_providers.dart';
import 'package:soundify/shared/models/paginated.dart';
import 'package:soundify/shared/models/track.dart';

/// Tracks API stand-in whose responses complete only when the test allows.
class ControlledTracksApi extends TracksApi {
  ControlledTracksApi() : super(Dio());

  final Map<String, Completer<Paginated<Track>>> pending = {};
  final Map<String, CancelToken?> tokens = {};

  @override
  Future<Paginated<Track>> list({
    String? query,
    String? artist,
    TrackOrdering ordering = TrackOrdering.newest,
    int page = 1,
    int pageSize = 20,
    CancelToken? cancelToken,
  }) {
    final completer = Completer<Paginated<Track>>();
    pending[query!] = completer;
    tokens[query] = cancelToken;
    return completer.future;
  }

  /// Completes the request for [query] with one track named after it.
  void reply(String query) => pending[query]!.complete(
    Paginated(
      count: 1,
      results: [
        Track(
          id: query,
          title: query,
          artist: '',
          album: '',
          coverUrl: '',
          duration: Duration.zero,
          streamUrl: '',
        ),
      ],
    ),
  );
}

void main() {
  test('query commits only after typing pauses for 400 ms', () {
    fakeAsync((async) {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(searchQueryProvider.notifier);

      notifier.onInput('c');
      async.elapse(const Duration(milliseconds: 200));
      notifier.onInput('co');
      async.elapse(const Duration(milliseconds: 200));
      notifier.onInput('col ');
      async.elapse(const Duration(milliseconds: 399));
      expect(container.read(searchQueryProvider), '');

      async.elapse(const Duration(milliseconds: 1));
      expect(container.read(searchQueryProvider), 'col');
    });
  });

  test('submit commits immediately and clearing resets the query', () {
    fakeAsync((async) {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(searchQueryProvider.notifier);

      notifier.onInput('abc');
      notifier.submit('abc');
      expect(container.read(searchQueryProvider), 'abc');
      notifier.onInput('');
      expect(container.read(searchQueryProvider), '');
    });
  });

  test('a newer query cancels the older request and wins', () async {
    final api = ControlledTracksApi();
    final container = ProviderContainer(
      overrides: [tracksApiProvider.overrideWithValue(api)],
    );
    addTearDown(container.dispose);
    final sub = container.listen(searchResultsProvider, (_, _) {});
    addTearDown(sub.close);

    container.read(searchQueryProvider.notifier).submit('old');
    await Future<void>.delayed(Duration.zero);
    container.read(searchQueryProvider.notifier).submit('new');
    await Future<void>.delayed(Duration.zero);

    expect(api.tokens['old']!.isCancelled, isTrue);
    expect(api.tokens['new']!.isCancelled, isFalse);

    api.reply('new');
    api.reply('old');
    final result = await container.read(searchResultsProvider.future);
    expect(result.items.single.id, 'new');
  });
}
