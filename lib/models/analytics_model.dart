import 'package:newsapp/models/article.dart';

class UserAnalytics {
  static const List<String> defaultCategories = [
    'Politics',
    'Technology',
    'Science',
    'Business',
    'Health',
    'Entertainment',
    'Sports',
    'Environment',
    'Education',
    'World News',
  ];

  static const List<String> _sentimentKeys = [
    'optimistic',
    'neutral',
    'pessimistic',
  ];

  static const List<String> _politicalKeys = [
    'leftist',
    'neutral',
    'rightist',
  ];

  final int articlesRead;
  final int keyEntitiesRead;
  final Map<String, double> sentimentScoreTotals;
  final Map<String, double> politicalLeanScoreTotals;
  final Map<String, int> categoryCounts;

  const UserAnalytics({
    this.articlesRead = 0,
    this.keyEntitiesRead = 0,
    this.sentimentScoreTotals = const {
      'optimistic': 0.0,
      'neutral': 0.0,
      'pessimistic': 0.0,
    },
    this.politicalLeanScoreTotals = const {
      'leftist': 0.0,
      'neutral': 0.0,
      'rightist': 0.0,
    },
    this.categoryCounts = const {
      'Politics': 0,
      'Technology': 0,
      'Science': 0,
      'Business': 0,
      'Health': 0,
      'Entertainment': 0,
      'Sports': 0,
      'Environment': 0,
      'Education': 0,
      'World News': 0,
    },
  });

  bool get hasAnyData => articlesRead > 0;

  Map<String, double> get averageSentimentScores {
    return _averageMap(sentimentScoreTotals, _sentimentKeys);
  }

  Map<String, double> get averagePoliticalLeanScores {
    return _averageMap(politicalLeanScoreTotals, _politicalKeys);
  }

  List<MapEntry<String, int>> get sortedCategoryCounts {
    final entries = categoryCounts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        if (byCount != 0) {
          return byCount;
        }
        return a.key.compareTo(b.key);
      });
    return entries;
  }

  UserAnalytics copyWith({
    int? articlesRead,
    int? keyEntitiesRead,
    Map<String, double>? sentimentScoreTotals,
    Map<String, double>? politicalLeanScoreTotals,
    Map<String, int>? categoryCounts,
  }) {
    return UserAnalytics(
      articlesRead: articlesRead ?? this.articlesRead,
      keyEntitiesRead: keyEntitiesRead ?? this.keyEntitiesRead,
      sentimentScoreTotals: sentimentScoreTotals ?? this.sentimentScoreTotals,
      politicalLeanScoreTotals:
          politicalLeanScoreTotals ?? this.politicalLeanScoreTotals,
      categoryCounts: categoryCounts ?? this.categoryCounts,
    );
  }

  UserAnalytics recordArticleClick(Article article) {
    final nextSentimentTotals = _addScoreTotals(
      base: sentimentScoreTotals,
      incoming: article.sentimentScore,
      fallbackKey: article.sentiment,
      supportedKeys: _sentimentKeys,
    );

    final nextPoliticalTotals = _addScoreTotals(
      base: politicalLeanScoreTotals,
      incoming: article.politicalLeanScore,
      fallbackKey: article.politicalLean,
      supportedKeys: _politicalKeys,
    );

    final nextCategoryCounts = Map<String, int>.from(categoryCounts);
    for (final defaultCategory in defaultCategories) {
      nextCategoryCounts.putIfAbsent(defaultCategory, () => 0);
    }

    for (final category in article.categories) {
      final normalized = _normalizeCategory(category);
      if (normalized.isEmpty) {
        continue;
      }
      nextCategoryCounts[normalized] = (nextCategoryCounts[normalized] ?? 0) + 1;
    }

    return copyWith(
      articlesRead: articlesRead + 1,
      keyEntitiesRead: keyEntitiesRead + article.keyEntities.length,
      sentimentScoreTotals: nextSentimentTotals,
      politicalLeanScoreTotals: nextPoliticalTotals,
      categoryCounts: nextCategoryCounts,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'articlesRead': articlesRead,
      'keyEntitiesRead': keyEntitiesRead,
      'sentimentScoreTotals': _toSortedDoubleMap(
        sentimentScoreTotals,
        _sentimentKeys,
      ),
      'politicalLeanScoreTotals': _toSortedDoubleMap(
        politicalLeanScoreTotals,
        _politicalKeys,
      ),
      'categoryCounts': _toSortedCategoryMap(categoryCounts),
    };
  }

  factory UserAnalytics.fromMap(Map<String, dynamic>? data) {
    final raw = data ?? const <String, dynamic>{};

    final sentimentTotals = _readScoreMap(
      raw['sentimentScoreTotals'],
      _sentimentKeys,
    );
    final politicalTotals = _readScoreMap(
      raw['politicalLeanScoreTotals'],
      _politicalKeys,
    );
    final categories = _readCategoryMap(raw['categoryCounts']);

    return UserAnalytics(
      articlesRead: _readInt(raw['articlesRead']),
      keyEntitiesRead: _readInt(raw['keyEntitiesRead']),
      sentimentScoreTotals: sentimentTotals,
      politicalLeanScoreTotals: politicalTotals,
      categoryCounts: categories,
    );
  }

  static Map<String, double> _addScoreTotals({
    required Map<String, double> base,
    required Map<String, double> incoming,
    required String? fallbackKey,
    required List<String> supportedKeys,
  }) {
    final next = _toSortedDoubleMap(base, supportedKeys);
    var hasIncoming = false;

    for (final key in supportedKeys) {
      final value = incoming[key];
      if (value == null) {
        continue;
      }
      hasIncoming = true;
      next[key] = next[key]! + value;
    }

    if (!hasIncoming) {
      final normalizedFallback = (fallbackKey ?? '').trim().toLowerCase();
      if (supportedKeys.contains(normalizedFallback)) {
        next[normalizedFallback] = next[normalizedFallback]! + 100;
      }
    }

    return next;
  }

  static Map<String, double> _averageMap(
    Map<String, double> totals,
    List<String> supportedKeys,
  ) {
    final averages = <String, double>{};
    for (final key in supportedKeys) {
      averages[key] = 0;
    }

    final total = supportedKeys
        .map((key) => totals[key] ?? 0)
        .fold<double>(0, (sum, value) => sum + value);

    if (total <= 0) {
      return averages;
    }

    for (final key in supportedKeys) {
      final value = totals[key] ?? 0;
      averages[key] = (value * 100) / total;
    }

    return averages;
  }

  static Map<String, double> _toSortedDoubleMap(
    Map<String, double> raw,
    List<String> supportedKeys,
  ) {
    final map = <String, double>{};
    for (final key in supportedKeys) {
      map[key] = raw[key] ?? 0;
    }
    return map;
  }

  static Map<String, int> _toSortedCategoryMap(Map<String, int> raw) {
    final map = <String, int>{};
    for (final defaultCategory in defaultCategories) {
      map[defaultCategory] = raw[defaultCategory] ?? 0;
    }

    final extraKeys = raw.keys.toSet().difference(defaultCategories.toSet()).toList()
      ..sort();
    for (final extra in extraKeys) {
      map[extra] = raw[extra] ?? 0;
    }

    return map;
  }

  static Map<String, double> _readScoreMap(dynamic value, List<String> keys) {
    final map = <String, double>{};
    for (final key in keys) {
      map[key] = 0;
    }

    if (value is! Map) {
      return map;
    }

    value.forEach((rawKey, rawValue) {
      final key = rawKey.toString().trim().toLowerCase();
      if (!keys.contains(key)) {
        return;
      }
      map[key] = _readDouble(rawValue);
    });

    return map;
  }

  static Map<String, int> _readCategoryMap(dynamic value) {
    final map = <String, int>{};
    for (final category in defaultCategories) {
      map[category] = 0;
    }

    if (value is! Map) {
      return map;
    }

    value.forEach((rawKey, rawValue) {
      final normalized = _normalizeCategory(rawKey.toString());
      if (normalized.isEmpty) {
        return;
      }
      map[normalized] = _readInt(rawValue);
    });

    return map;
  }

  static int _readInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _readDouble(dynamic value) {
    if (value is double) {
      return value;
    }
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _normalizeCategory(String category) {
    final trimmed = category.trim();
    if (trimmed.isEmpty) {
      return '';
    }

    final lowered = trimmed.toLowerCase();
    final canonical = <String, String>{
      for (final value in defaultCategories) value.toLowerCase(): value,
    };

    return canonical[lowered] ?? trimmed;
  }
}
