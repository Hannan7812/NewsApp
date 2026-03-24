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
  final List<String> rawTags;
  final DateTime? publishedAt;
  final DateTime? fetchedAt;

  // Legacy fields kept for compatibility with existing dummy data.
  final String? headline;
  final String? content;
  final String? publicationDate;
  final String? author;
  final ArticleInsights? insights;
  final String? thumbnail;
  final String? badge;
  final String? badgeType;
  final ArticleSpectrum? spectrum;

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
    this.rawTags = const [],
    this.publishedAt,
    this.fetchedAt,
    this.headline,
    this.content,
    this.publicationDate,
    this.author,
    this.insights,
    this.thumbnail,
    this.badge,
    this.badgeType,
    this.spectrum,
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
      rawTags: parseStringList(map['raw_tags']),
      publishedAt: tryParseDate(map['published_at']),
      fetchedAt: tryParseDate(map['fetched_at']),

      // Maintain compatibility with existing UI bindings.
      headline: title,
      content: body.isNotEmpty ? body : summary,
      publicationDate: null,
      author: (map['source'] ?? '').toString().trim(),
      insights: null,
      thumbnail: (map['image_url'] ?? '').toString().trim(),
      badge: null,
      badgeType: null,
      spectrum: null,
    );
  }

  String get displayTitle {
    final fromTitle = (title ?? '').trim();
    if (fromTitle.isNotEmpty) {
      return fromTitle;
    }

    final fromHeadline = (headline ?? '').trim();
    if (fromHeadline.isNotEmpty) {
      return fromHeadline;
    }

    return 'Untitled article';
  }

  String get displaySource {
    final fromSource = (source ?? '').trim();
    if (fromSource.isNotEmpty) {
      return fromSource;
    }

    final fromAuthor = (author ?? '').trim();
    if (fromAuthor.isNotEmpty) {
      return fromAuthor;
    }

    return 'Unknown source';
  }

  String? get displayImageUrl {
    final mainImage = (imageUrl ?? '').trim();
    if (mainImage.isNotEmpty) {
      return mainImage;
    }

    final thumb = (thumbnail ?? '').trim();
    if (thumb.isNotEmpty) {
      return thumb;
    }

    return null;
  }

  String get displaySummary {
    final summaryValue = (summary ?? '').trim();
    if (summaryValue.isNotEmpty) {
      return summaryValue;
    }

    final contentValue = (content ?? '').trim();
    if (contentValue.isNotEmpty) {
      return contentValue;
    }

    final bodyValue = (body ?? '').trim();
    if (bodyValue.isNotEmpty) {
      return bodyValue;
    }

    return 'No summary available.';
  }

  String get displayBody {
    final bodyValue = (body ?? '').trim();
    if (bodyValue.isNotEmpty) {
      return bodyValue;
    }

    final contentValue = (content ?? '').trim();
    if (contentValue.isNotEmpty) {
      return contentValue;
    }

    final summaryValue = (summary ?? '').trim();
    if (summaryValue.isNotEmpty) {
      return summaryValue;
    }

    return 'Full article text is unavailable for this item.';
  }

  String get displayPublishedAt {
    final explicitPublicationDate = (publicationDate ?? '').trim();
    if (explicitPublicationDate.isNotEmpty) {
      return explicitPublicationDate;
    }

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

class ArticleInsights {
  final String politicalLeaning; // "Left", "Neutral", "Right"
  final String sentiment; // "Optimistic", "Neutral", "Pessimistic"
  final List<String> keyNamedEntities;
  final String summary;
  final String outletHistory;

  ArticleInsights({
    required this.politicalLeaning,
    required this.sentiment,
    required this.keyNamedEntities,
    required this.summary,
    required this.outletHistory,
  });
}

class BiasDistribution {
  final int left;
  final int center;
  final int right;

  BiasDistribution({
    required this.left,
    required this.center,
    required this.right,
  });
}

class ArticleSource {
  final String source;
  final String headline;

  ArticleSource({
    required this.source,
    required this.headline,
  });
}

class ArticleSpectrum {
  final List<ArticleSource> left;
  final List<ArticleSource> center;
  final List<ArticleSource> right;

  ArticleSpectrum({
    required this.left,
    required this.center,
    required this.right,
  });
}
