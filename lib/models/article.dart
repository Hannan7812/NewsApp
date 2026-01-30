class Article {
  final String id;
  final String headline;
  final String summary;
  final String imageUrl;
  final String author;
  final String timestamp;
  final String thumbnail;
  final String? badge;
  final String? badgeType;
  final BiasDistribution? biasDistribution;
  final ArticleSpectrum? spectrum;

  Article({
    required this.id,
    required this.headline,
    required this.summary,
    required this.imageUrl,
    required this.author,
    required this.timestamp,
    required this.thumbnail,
    this.badge,
    this.badgeType,
    this.biasDistribution,
    this.spectrum,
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
