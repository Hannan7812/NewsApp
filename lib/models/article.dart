class Article {
  final String id;
  final String headline;
  final String content;
  final String imageUrl;
  final String publicationDate;
  final String author;
  final String source;
  final ArticleInsights insights;
  // final String? thumbnail;
  // final String? badge;
  // final String? badgeType;
  // final BiasDistribution? biasDistribution;
  // final ArticleSpectrum? spectrum;

  Article({
    required this.id,
    required this.headline,
    required this.content,
    required this.imageUrl,
    required this.publicationDate,
    required this.author,
    required this.source,
    required this.insights,
    // this.thumbnail,
    // this.badge,
    // this.badgeType,
    // this.biasDistribution,
    // this.spectrum,
  });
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
