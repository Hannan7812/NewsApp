class Article {
  final String id;

  // Mongo/API fields
  final String? ingestionId;
  final String? source;
  final String? title;
  final String? link;
  final String? imageUrl;
  final String? summary;
  final String? body;
  final List<String> categories;
  final String? categorySource;
  final List<String> rawTags;
  final DateTime? publishedAt;
  final DateTime? fetchedAt;
  final String? politicalLean;
  final String? sentiment;
  final List<String> keyEntities;
  final List<String> positiveKeywords;
  final List<String> negativeKeywords;
  final List<String> leftistKeywords;
  final List<String> rightistKeywords;
  final Map<String, double> sentimentScore;
  final Map<String, double> politicalLeanScore;

  Article({
    required this.id,
    this.ingestionId,
    this.source,
    this.title,
    this.link,
    this.imageUrl,
    this.summary,
    this.body,
    this.categories = const [],
    this.categorySource,
    this.rawTags = const [],
    this.publishedAt,
    this.fetchedAt,
    this.politicalLean,
    this.sentiment,
    this.keyEntities = const [],
    this.positiveKeywords = const [],
    this.negativeKeywords = const [],
    this.leftistKeywords = const [],
    this.rightistKeywords = const [],
    this.sentimentScore = const {},
    this.politicalLeanScore = const {},
  });

  factory Article.fromApi(Map<String, dynamic> map) {
    DateTime? tryParseDate(dynamic value) {
      if (value is! String || value.trim().isEmpty) {
        return null;
      }
      return DateTime.tryParse(value)?.toUtc();
    }

    List<String> parseStringList(dynamic value) {
      if (value is! List) {
        return const [];
      }

      return value
          .map((item) => item?.toString().trim() ?? '')
          .where((item) => item.isNotEmpty)
          .cast<String>()
          .toList();
    }

    Map<String, double> parseScoreMap(dynamic value) {
      if (value is! Map) {
        return const {};
      }

      final parsed = <String, double>{};
      value.forEach((key, rawValue) {
        final parsedValue = double.tryParse(rawValue?.toString() ?? '');
        if (parsedValue != null) {
          parsed[key.toString()] = parsedValue;
        }
      });

      return parsed;
    }

    final title = (map['title'] ?? '').toString().trim();
    final summary = (map['summary'] ?? '').toString().trim();
    final body = (map['body'] ?? '').toString().trim();

    return Article(
      id: (map['_id'] ?? '').toString().trim().isNotEmpty
          ? (map['_id'] ?? '').toString().trim()
          : (map['ingestion_id'] ?? '').toString().trim(),
      ingestionId: (map['ingestion_id'] ?? '').toString().trim(),
      source: (map['source'] ?? '').toString().trim(),
      title: title,
      link: (map['link'] ?? '').toString().trim(),
      imageUrl: (map['image_url'] ?? '').toString().trim(),
      summary: summary,
      body: body,
      categories: parseStringList(map['categories']),
      categorySource: (map['category_source'] ?? '').toString().trim(),
      rawTags: parseStringList(map['raw_tags']),
      publishedAt: tryParseDate(map['published_at']),
      fetchedAt: tryParseDate(map['fetched_at']),
      politicalLean: (map['political-lean'] ?? '').toString().trim(),
      sentiment: (map['sentiment'] ?? '').toString().trim(),
      keyEntities: parseStringList(map['Key-entities']),
      positiveKeywords: parseStringList(map['PositiveKeywords']),
      negativeKeywords: parseStringList(map['NegativeKeywords']),
      leftistKeywords: parseStringList(map['LeftistKeywords']),
      rightistKeywords: parseStringList(map['RightistKeywords']),
      sentimentScore: parseScoreMap(map['SentimentScore']),
      politicalLeanScore: parseScoreMap(map['PoliticalLeanScore']),
    );
  }

  String get displayTitle {
    final value = (title ?? '').trim();
    return value.isNotEmpty ? value : 'Untitled article';
  }

  String get displaySource {
    final value = (source ?? '').trim();
    return value.isNotEmpty ? value : 'Unknown source';
  }

  String? get displayImageUrl {
    final value = (imageUrl ?? '').trim();
    return value.isNotEmpty ? value : null;
  }

  String get displaySummary {
    final summaryValue = (summary ?? '').trim();
    if (summaryValue.isNotEmpty) {
      return summaryValue;
    }

    final bodyValue = (body ?? '').trim();
    return bodyValue.isNotEmpty ? bodyValue : 'No summary available.';
  }

  String get displayBody {
    final bodyValue = (body ?? '').trim();
    if (bodyValue.isNotEmpty) {
      return bodyValue;
    }

    final summaryValue = (summary ?? '').trim();
    if (summaryValue.isNotEmpty) {
      return summaryValue;
    }

    return 'Full article text is unavailable for this item.';
  }

  String get displayPublishedAt {
    if (publishedAt == null) {
      return 'Date unavailable';
    }

    const monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final local = publishedAt!.toLocal();
    return '${local.day} ${monthNames[local.month - 1]}, ${local.year}';
  }
}
