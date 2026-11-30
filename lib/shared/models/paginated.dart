/// One page of a server list response.
class Paginated<T> {
  const Paginated({
    required this.count,
    required this.results,
    this.next,
    this.previous,
  });

  /// Parses a page, decoding each item with [fromItem].
  factory Paginated.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> item) fromItem,
  ) => Paginated(
    count: (json['count'] as num?)?.toInt() ?? 0,
    next: json['next'] as String?,
    previous: json['previous'] as String?,
    results: (json['results'] as List<dynamic>? ?? const [])
        .map((e) => fromItem(e as Map<String, dynamic>))
        .toList(growable: false),
  );

  final int count;
  final String? next;
  final String? previous;
  final List<T> results;

  bool get hasMore => next != null;
}
