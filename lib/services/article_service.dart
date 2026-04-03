import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:newsapp/models/article.dart';

class ArticleService {
  static const Duration _timeout = Duration(seconds: 15);
  static final Map<String, List<Article>> _sessionFeedCache =
      <String, List<Article>>{};
  static Set<String> _exploreSelectedCategories = <String>{};
  static bool _exploreHasQueried = false;
  static List<Article>? _exploreLastResults;

  static String get _baseUrl {
    const configured = String.fromEnvironment('NEWS_API_BASE_URL');
    if (configured.isNotEmpty) {
      return configured;
    }

    if (kIsWeb) {
      return 'http://localhost:8000';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:8000';
      default:
        return 'http://localhost:8000';
    }
  }

  static Future<List<Article>> fetchFeed({
    required List<String> preferredCategories,
    int limit = 20,
  }) async {
    final normalizedCategories = preferredCategories
        .map((category) => category.trim())
        .where((category) => category.isNotEmpty)
        .toList();

    final queryParts = <String>['limit=${limit.toString()}'];
    for (final category in normalizedCategories) {
      queryParts.add('categories=${Uri.encodeQueryComponent(category)}');
    }

    final uri = Uri.parse(
      '$_baseUrl/articles/feed?${queryParts.join('&')}',
    );

    final response = await http.get(uri).timeout(_timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Feed request failed with status ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid feed response format');
    }

    final list = decoded['articles'];
    if (list is! List) {
      return const [];
    }

    return list
        .whereType<Map<String, dynamic>>()
        .map(Article.fromApi)
        .where((article) => article.id.isNotEmpty && article.wordCount >= 100)
        .toList();
  }

  static Future<List<Article>> fetchFeedWithSessionCache({
    required List<String> preferredCategories,
    int limit = 20,
    bool forceRefresh = false,
  }) async {
    final cacheKey = _buildCacheKey(
      preferredCategories: preferredCategories,
      limit: limit,
    );

    if (!forceRefresh && _sessionFeedCache.containsKey(cacheKey)) {
      return _sessionFeedCache[cacheKey]!;
    }

    final latest = await fetchFeed(
      preferredCategories: preferredCategories,
      limit: limit,
    );
    _sessionFeedCache[cacheKey] = latest;
    return latest;
  }

  static void clearSessionCache() {
    _sessionFeedCache.clear();
    _exploreSelectedCategories = <String>{};
    _exploreHasQueried = false;
    _exploreLastResults = null;
  }

  static Set<String> get exploreSelectedCategories =>
      Set<String>.from(_exploreSelectedCategories);

  static bool get exploreHasQueried => _exploreHasQueried;

  static List<Article>? get exploreLastResults => _exploreLastResults == null
      ? null
      : List<Article>.from(_exploreLastResults!);

  static void setExploreSelectedCategories(Set<String> categories) {
    _exploreSelectedCategories = Set<String>.from(categories);
  }

  static void setExploreResultState({
    required Set<String> selectedCategories,
    required List<Article> results,
  }) {
    _exploreSelectedCategories = Set<String>.from(selectedCategories);
    _exploreHasQueried = true;
    _exploreLastResults = List<Article>.from(results);
  }

  static void markExploreQueriedWithoutResult() {
    _exploreHasQueried = true;
  }

  static String buildFeedKey({
    required List<String> preferredCategories,
    int limit = 20,
  }) {
    return _buildCacheKey(
      preferredCategories: preferredCategories,
      limit: limit,
    );
  }

  static String _buildCacheKey({
    required List<String> preferredCategories,
    required int limit,
  }) {
    final normalized = preferredCategories
        .map((category) => category.trim().toLowerCase())
        .where((category) => category.isNotEmpty)
        .toList()
      ..sort();

    return 'limit=$limit|categories=${normalized.join(',')}';
  }
}
