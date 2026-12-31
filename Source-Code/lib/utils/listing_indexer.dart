// Lightweight inverted search index, pagination helper, and cache-freshness
// labeler to keep SpareSwap browsing responsive offline as listings grow.

import '../models/marketplace_models.dart';
import 'formatters.dart';

class PageResult<T> {
  const PageResult({
    required this.items,
    required this.page,
    required this.totalItems,
    required this.hasMore,
  });

  final List<T> items;
  final int page;
  final int totalItems;
  final bool hasMore;
}

class ListingSearchIndex {
  ListingSearchIndex(List<PartListing> listings) {
    for (final item in listings) {
      _byId[item.id] = item;
      final tokens = <String>{
        ..._tokenize(item.title),
        ..._tokenize(categoryLabel(item.category)),
        ..._tokenize(item.approxArea),
        for (final m in item.compatibleModels) ..._tokenize(m),
        if (item.partNumber.trim().isNotEmpty) normalizePartNumber(item.partNumber),
      };
      for (final token in tokens) {
        _index.putIfAbsent(token, () => {}).add(item.id);
      }
    }
  }

  final Map<String, PartListing> _byId = {};
  final Map<String, Set<String>> _index = {};

  static Set<String> _tokenize(String text) => text
      .toLowerCase()
      .split(RegExp(r'[^a-z0-9]+'))
      .where((t) => t.length >= 2)
      .toSet();

  /// Returns matching listings for [query] using the pre-built token index.
  List<PartListing> search(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return _byId.values.toList();

    final norm = normalizePartNumber(trimmed);
    final exactIds = _index[norm];
    if (exactIds != null && exactIds.isNotEmpty) {
      return exactIds.map((id) => _byId[id]!).toList();
    }

    final queryTokens = _tokenize(trimmed);
    if (queryTokens.isEmpty) return _byId.values.toList();

    Set<String>? matched;
    for (final qt in queryTokens) {
      final tokenHits = <String>{};
      for (final entry in _index.entries) {
        if (entry.key.contains(qt)) tokenHits.addAll(entry.value);
      }
      matched = matched == null ? tokenHits : matched.intersection(tokenHits);
      if (matched.isEmpty) return const [];
    }
    return matched!.map((id) => _byId[id]!).toList();
  }

  /// Slices [items] into pages for responsive scrolling.
  static PageResult<T> paginate<T>(
    List<T> items, {
    required int page,
    int pageSize = 20,
  }) {
    final safePage = page < 0 ? 0 : page;
    final start = safePage * pageSize;
    if (start >= items.length) {
      return PageResult<T>(
        items: const [],
        page: safePage,
        totalItems: items.length,
        hasMore: false,
      );
    }
    final end = (start + pageSize) > items.length ? items.length : start + pageSize;
    return PageResult<T>(
      items: items.sublist(start, end),
      page: safePage,
      totalItems: items.length,
      hasMore: end < items.length,
    );
  }

  /// Clearly distinguishes cached offline listing info from live availability.
  static String freshnessLabel({
    required DateTime cachedAt,
    required bool isOffline,
  }) {
    if (isOffline) {
      return 'Cached offline data — confirm current availability before pickup';
    }
    final mins = DateTime.now().difference(cachedAt).inMinutes;
    if (mins < 5) return 'Updated just now';
    return 'Cached ${mins}m ago — availability may change';
  }
}
