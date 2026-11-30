import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/paginated.dart';

/// Accumulated pages of a server list plus load-more status.
class PagedList<T> {
  const PagedList({
    required this.items,
    required this.page,
    required this.hasMore,
    this.loadingMore = false,
    this.loadMoreError,
  });

  final List<T> items;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final Object? loadMoreError;

  /// Returns a copy with the given fields replaced; [loadMoreError] is reset unless given.
  PagedList<T> copyWith({
    List<T>? items,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Object? loadMoreError,
  }) => PagedList(
    items: items ?? this.items,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreError: loadMoreError,
  );
}

/// Loads a paginated endpoint page by page for infinite scrolling.
///
/// The first page drives the provider's loading and error states; later page
/// failures are kept in [PagedList.loadMoreError] so loaded items stay visible.
abstract class PagedController<T> extends AsyncNotifier<PagedList<T>> {
  /// Fetches page [page] (1-based) from the server.
  Future<Paginated<T>> fetchPage(int page);

  @override
  Future<PagedList<T>> build() async {
    final first = await fetchPage(1);
    return PagedList(items: first.results, page: 1, hasMore: first.hasMore);
  }

  /// Appends the next page unless one is loading or none remain.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final next = await fetchPage(current.page + 1);
      if (!ref.mounted) return;
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...next.results],
          page: current.page + 1,
          hasMore: next.hasMore,
        ),
      );
    } on Object catch (e) {
      if (!ref.mounted) return;
      state = AsyncData(current.copyWith(loadMoreError: e));
    }
  }

  /// Reloads from the first page.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}
