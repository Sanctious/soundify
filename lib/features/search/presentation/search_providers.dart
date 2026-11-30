import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/providers.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/models/track.dart';
import '../../../shared/state/paged_controller.dart';
import '../../catalog/data/catalog_providers.dart';

/// Debounced search query committed for fetching results.
class SearchQueryController extends Notifier<String> {
  Timer? _debounce;

  @override
  String build() {
    ref.onDispose(() => _debounce?.cancel());
    return '';
  }

  /// Commits [text] once typing pauses for [AppConfig.searchDebounce].
  void onInput(String text) {
    _debounce?.cancel();
    final query = text.trim();
    if (query.isEmpty) {
      state = '';
      return;
    }
    _debounce = Timer(AppConfig.searchDebounce, () => state = query);
  }

  /// Commits [text] immediately, skipping the debounce.
  void submit(String text) {
    _debounce?.cancel();
    state = text.trim();
  }
}

final searchQueryProvider = NotifierProvider<SearchQueryController, String>(
  SearchQueryController.new,
);

/// Paged results for the committed query.
///
/// A new query rebuilds the provider, which cancels the superseded request so
/// a slow earlier response can never replace newer results.
class SearchResultsController extends PagedController<Track> {
  late String _query;
  late CancelToken _cancel;

  @override
  Future<PagedList<Track>> build() {
    _query = ref.watch(searchQueryProvider);
    _cancel = CancelToken();
    final cancel = _cancel;
    ref.onDispose(cancel.cancel);
    if (_query.isEmpty) {
      return Future.value(const PagedList(items: [], page: 1, hasMore: false));
    }
    return super.build();
  }

  @override
  Future<Paginated<Track>> fetchPage(int page) => ref
      .read(tracksApiProvider)
      .list(query: _query, page: page, cancelToken: _cancel);
}

final searchResultsProvider =
    AsyncNotifierProvider<SearchResultsController, PagedList<Track>>(
      SearchResultsController.new,
    );

/// Most recent searches, newest first, persisted on the device.
class RecentSearchesController extends Notifier<List<String>> {
  static const int limit = 8;

  @override
  List<String> build() => ref.watch(appPreferencesProvider).recentSearches;

  /// Moves [query] to the top of the history.
  Future<void> add(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    final next = [
      q,
      ...state.where((s) => s.toLowerCase() != q.toLowerCase()),
    ].take(limit).toList();
    state = next;
    await ref.read(appPreferencesProvider).setRecentSearches(next);
  }

  /// Removes [query] from the history.
  Future<void> remove(String query) async {
    final next = state.where((s) => s != query).toList();
    state = next;
    await ref.read(appPreferencesProvider).setRecentSearches(next);
  }
}

final recentSearchesProvider =
    NotifierProvider<RecentSearchesController, List<String>>(
      RecentSearchesController.new,
    );
