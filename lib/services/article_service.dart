import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:newsapp/models/article.dart';

class ArticleService {
  static const Duration _timeout = Duration(seconds: 15);
  static const List<String> _pakistanKeywords = <String>[
    'Pakistan',
    'Pakistani',
    "Pakistan's",
    'Islamic Republic of Pakistan',
    'Indo-Pak',
    'Sino-Pak',
    'Af-Pak',
    'Pak-US',
    'Karachi',
    'Lahore',
    'Islamabad',
    'Rawalpindi',
    'Pindi',
    'Peshawar',
    'Quetta',
    'Multan',
    'Faisalabad',
    'Gujranwala',
    'Sialkot',
    'Hyderabad',
    'Gwadar',
    'Sindh',
    'Balochistan',
    'Baluchistan',
    'Khyber Pakhtunkhwa',
    'KP',
    'KPK',
    'Gilgit-Baltistan',
    'GB',
    'Azad Jammu and Kashmir',
    'AJK',
    'Azad Kashmir',
    'Punjab',
    'PTI',
    'Pakistan Tehreek-e-Insaf',
    'PML-N',
    'Pakistan Muslim League-Nawaz',
    'PPP',
    'Pakistan Peoples Party',
    'MQM',
    'Muttahida Qaumi Movement',
    'JUI-F',
    'Jamiat Ulema-e-Islam',
    'JI',
    'Jamaat-e-Islami',
    'National Assembly of Pakistan',
    'Senate of Pakistan',
    'Muhammad Ali Jinnah',
    'Quaid-e-Azam',
    'Allama Iqbal',
    'Imran Khan',
    'Nawaz Sharif',
    'Shehbaz Sharif',
    'Asif Ali Zardari',
    'Bilawal Bhutto Zardari',
    'Maryam Nawaz',
    'General Asim Munir',
    'Qamar Javed Bajwa',
    'ISPR',
    'Inter-Services Public Relations',
    'ISI',
    'Inter-Services Intelligence',
    'Pakistan Army',
    'Pak Army',
    'Pakistan Air Force',
    'PAF',
    'Pakistan Navy',
    'SBP',
    'State Bank of Pakistan',
    'ECP',
    'Election Commission of Pakistan',
    'FBR',
    'Federal Board of Revenue',
    'NAB',
    'National Accountability Bureau',
    'Supreme Court of Pakistan',
    'SCP',
    'IHC',
    'Islamabad High Court',
    'LHC',
    'Lahore High Court',
    'CPEC',
    'China-Pakistan Economic Corridor',
    'PKR',
    'Pakistani Rupee',
    'KSE-100',
    'Pakistan Stock Exchange',
    'PSX',
    'PIA',
    'Pakistan International Airlines',
    'WAPDA',
    'Water and Power Development Authority',
    'OGDCL',
    'Oil and Gas Development Company',
    'Indus River',
    'River Indus',
    'K2',
    'Karakoram Highway',
    'Khyber Pass',
    'Durand Line',
    'Line of Control',
    'LoC',
    'PCB',
    'Pakistan Cricket Board',
    'PSL',
    'Pakistan Super League',
    'Babar Azam',
    'Shaheen Afridi',
    'Mohammad Rizwan',
  ];
  static final Map<String, List<Article>> _sessionFeedCache =
      <String, List<Article>>{};
  static final Map<String, RegExp> _pakistanKeywordPatternCache =
      <String, RegExp>{};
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
    int offset = 0,
  }) async {
    final normalizedCategories = preferredCategories
        .map((category) => category.trim())
        .where((category) => category.isNotEmpty)
        .toList();

    final queryParts = <String>[
      'limit=${limit.toString()}',
      'offset=${offset.toString()}',
    ];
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
    int offset = 0,
    bool forceRefresh = false,
  }) async {
    final cacheKey = _buildCacheKey(
      preferredCategories: preferredCategories,
      limit: limit,
      offset: offset,
    );

    if (!forceRefresh && _sessionFeedCache.containsKey(cacheKey)) {
      return _sessionFeedCache[cacheKey]!;
    }

    final latest = await fetchFeed(
      preferredCategories: preferredCategories,
      limit: limit,
      offset: offset,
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
    int offset = 0,
  }) {
    return _buildCacheKey(
      preferredCategories: preferredCategories,
      limit: limit,
      offset: offset,
    );
  }

  static String _buildCacheKey({
    required List<String> preferredCategories,
    required int limit,
    required int offset,
  }) {
    final normalized = preferredCategories
        .map((category) => category.trim().toLowerCase())
        .where((category) => category.isNotEmpty)
        .toList()
      ..sort();

    return 'limit=$limit|offset=$offset|categories=${normalized.join(',')}';
  }

  static bool isPakistanArticle(Article article) {
    final title = article.title?.trim() ?? '';
    final body = article.body?.trim() ?? '';
    if (title.isEmpty && body.isEmpty) {
      return false;
    }

    final searchableContent = '$title\n$body';
    return _containsPakistanKeyword(searchableContent);
  }

  static bool _containsPakistanKeyword(String input) {
    final content = input.trim().toLowerCase();
    if (content.isEmpty) {
      return false;
    }

    for (final keyword in _pakistanKeywords) {
      final pattern = _pakistanKeywordPatternCache.putIfAbsent(
        keyword,
        () => _buildKeywordPattern(keyword),
      );

      if (pattern.hasMatch(content)) {
        return true;
      }
    }

    return false;
  }

  static RegExp _buildKeywordPattern(String keyword) {
    final normalizedKeyword = keyword.toLowerCase();
    final escapedKeyword = RegExp.escape(normalizedKeyword);

    final startsWithAlphaNumeric =
        RegExp(r'^[a-z0-9]').hasMatch(normalizedKeyword);
    final endsWithAlphaNumeric = RegExp(r'[a-z0-9]$').hasMatch(normalizedKeyword);

    final prefix = startsWithAlphaNumeric ? r'(?<![a-z0-9])' : '';
    final suffix = endsWithAlphaNumeric ? r'(?![a-z0-9])' : '';
    return RegExp('$prefix$escapedKeyword$suffix');
  }
}
