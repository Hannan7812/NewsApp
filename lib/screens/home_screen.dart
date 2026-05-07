import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:newsapp/models/article.dart';
import 'package:newsapp/services/article_service.dart';
import 'package:newsapp/services/user_session_service.dart';

const Color _sentimentPositiveColor = Color(0xFF16A34A);
const Color _sentimentNegativeColor = Color(0xFFDC2626);
const Color _sentimentNeutralColor = Color(0xFF64748B);
const Color _politicalLeftColor = Color(0xFF2563EB);
const Color _politicalRightColor = Color(0xFFF97316);
const Color _politicalNeutralColor = Color(0xFF64748B);

enum _HomeRegionFilter { global, pakistan }

class HomeScreen extends StatefulWidget {
  final Function(Article) onArticleClick;
  final VoidCallback? onOpenSettings;

  const HomeScreen({
    super.key,
    required this.onArticleClick,
    this.onOpenSettings,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _targetArticleCount = 20;
  static const int _pageSize = 20;
  static const int _maxPagesToScan = 10;

  late Future<List<Article>> _articlesFuture;
  late String _currentHomeFeedKey;
  _HomeRegionFilter _selectedRegion = _HomeRegionFilter.global;

  @override
  void initState() {
    super.initState();
    _currentHomeFeedKey = _currentPreferredFeedKey();
    _articlesFuture = _loadArticles();
    UserSessionService.preferencesNotifier.addListener(_handlePreferencesUpdate);
  }

  @override
  void dispose() {
    UserSessionService.preferencesNotifier.removeListener(_handlePreferencesUpdate);
    super.dispose();
  }

  void _handlePreferencesUpdate() {
    if (!mounted) {
      return;
    }

    final nextKey = _currentPreferredFeedKey();
    if (nextKey == _currentHomeFeedKey) {
      return;
    }

    setState(() {
      _currentHomeFeedKey = nextKey;
      _articlesFuture = _loadArticles();
    });
  }

  String _currentPreferredFeedKey() {
    final preferredCategories =
        UserSessionService.currentPreferences?.preferredNewsCategories ??
            const <String>[];
    final feedKey = ArticleService.buildFeedKey(
      preferredCategories: preferredCategories,
      limit: _pageSize,
    );
    return '$feedKey|region=${_selectedRegion.name}';
  }

  Future<List<Article>> _loadArticles({bool forceRefresh = false}) async {
    final preferredCategories =
        UserSessionService.currentPreferences?.preferredNewsCategories ??
            const <String>[];
    final matchedArticles = <Article>[];
    final seenIds = <String>{};
    var offset = 0;

    for (var page = 0;
        page < _maxPagesToScan && matchedArticles.length < _targetArticleCount;
        page++) {
      final pageArticles = await ArticleService.fetchFeedWithSessionCache(
        preferredCategories: preferredCategories,
        limit: _pageSize,
        offset: offset,
        forceRefresh: forceRefresh,
      );

      if (pageArticles.isEmpty) {
        break;
      }

      for (final article in pageArticles) {
        final matchesPakistan = ArticleService.isPakistanArticle(article);
        final shouldInclude = _selectedRegion == _HomeRegionFilter.pakistan
            ? matchesPakistan
            : !matchesPakistan;

        if (!shouldInclude) {
          continue;
        }

        final identity = article.id.trim();
        final dedupeKey = identity.isNotEmpty
            ? identity
            : '${article.link ?? ''}|${article.title ?? ''}|${article.publishedAt?.millisecondsSinceEpoch ?? ''}';
        if (!seenIds.add(dedupeKey)) {
          continue;
        }

        matchedArticles.add(article);
        if (matchedArticles.length >= _targetArticleCount) {
          break;
        }
      }

      if (pageArticles.length < _pageSize) {
        break;
      }

      offset += _pageSize;
    }

    return matchedArticles;
  }

  void _refreshHomeFeed() {
    setState(() {
      _articlesFuture = _loadArticles(forceRefresh: true);
    });
  }

  void _onRegionSelected(_HomeRegionFilter region) {
    if (region == _selectedRegion) {
      return;
    }

    setState(() {
      _selectedRegion = region;
      _currentHomeFeedKey = _currentPreferredFeedKey();
      _articlesFuture = _loadArticles(forceRefresh: true);
    });
  }

  void _showScreenInfo() {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('About Home'),
          content: const Text(
            'Home is personalized for you. It shows articles aligned with your selected preferences and is the go-to source for your latest preferred news.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  String _buildInitials(String name, String email) {
    final trimmedName = name.trim();
    if (trimmedName.isNotEmpty) {
      final parts = trimmedName.split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
      }
      return trimmedName.substring(0, 1).toUpperCase();
    }

    final localPart = email.split('@').first;
    if (localPart.isNotEmpty) {
      return localPart.substring(0, 1).toUpperCase();
    }

    return 'U';
  }

  String _formatCurrentDate() {
    final now = DateTime.now();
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
    final month = monthNames[now.month - 1];
    return '${now.day} $month, ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    final username = UserSessionService.currentUsername;
    final displayName =
        (firebaseUser?.displayName != null &&
                firebaseUser!.displayName!.trim().isNotEmpty)
            ? firebaseUser.displayName!.trim()
            : (username ?? 'User');
    final email = firebaseUser?.email?.trim().isNotEmpty == true
        ? firebaseUser!.email!.trim()
        : '';
    final initials = _buildInitials(displayName, email);
    final currentDate = _formatCurrentDate();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              pinned: true,
              toolbarHeight: 70,
              automaticallyImplyLeading: false,
              title: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  children: [
                    InkWell(
                      onTap: widget.onOpenSettings,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF1A2B48), Color(0xFF3B5998)],
                          ),
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      currentDate,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      color: const Color(0xFF1A2B48),
                      onPressed: _refreshHomeFeed,
                    ),
                    IconButton(
                      icon: const Icon(Icons.info_outline),
                      color: const Color(0xFF1A2B48),
                      tooltip: 'About Home',
                      onPressed: _showScreenInfo,
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Global'),
                      selected: _selectedRegion == _HomeRegionFilter.global,
                      onSelected: (_) =>
                          _onRegionSelected(_HomeRegionFilter.global),
                      selectedColor: const Color(0xFFDCE8FF),
                    ),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: const Text('Pakistan'),
                      selected: _selectedRegion == _HomeRegionFilter.pakistan,
                      onSelected: (_) =>
                          _onRegionSelected(_HomeRegionFilter.pakistan),
                      selectedColor: const Color(0xFFDCE8FF),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              sliver: SliverToBoxAdapter(
                child: FutureBuilder<List<Article>>(
                  future: _articlesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 64),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (snapshot.hasError) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 48),
                        child: _StateCard(
                          icon: Icons.cloud_off,
                          title: 'Could not load articles',
                          subtitle: 'Please check your network and try again.',
                          actionLabel: 'Retry',
                          onAction: _refreshHomeFeed,
                        ),
                      );
                    }

                    final articles = snapshot.data ?? const <Article>[];
                    if (articles.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: _StateCard(
                          icon: Icons.newspaper,
                          title: 'No articles found',
                          subtitle:
                              'No results match current preferences right now.',
                        ),
                      );
                    }

                    final breakingArticle = articles.first;
                    final latestArticles = articles.skip(1).toList();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        const Text(
                          'Breaking News',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A2B48),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _BreakingNewsCard(
                          article: breakingArticle,
                          onTap: () => widget.onArticleClick(breakingArticle),
                        ),
                        const SizedBox(height: 32),
                        const Text(
                          'Latest News',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A2B48),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (latestArticles.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 16),
                            child: _StateCard(
                              icon: Icons.history,
                              title: 'No more recent items',
                              subtitle: 'Only one matching article is available.',
                            ),
                          )
                        else
                          ...latestArticles.map((article) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: _NewsCard(
                                article: article,
                                onTap: () => widget.onArticleClick(article),
                              ),
                            );
                          }),
                        const SizedBox(height: 16),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _StateCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF64748B), size: 32),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A2B48),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

class _BreakingNewsCard extends StatelessWidget {
  final Article article;
  final VoidCallback onTap;

  const _BreakingNewsCard({
    required this.article,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ArticleImage(
                imageUrl: article.displayImageUrl,
                height: 200,
              ),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.displayTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A2B48),
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      article.displaySummary,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF475569),
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.access_time,
                            size: 16, color: Color(0xFF64748B)),
                        const SizedBox(width: 6),
                        Text(
                          article.displayPublishedAt,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            article.displaySource,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _ArticleQuickSignals(article: article),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NewsCard extends StatelessWidget {
  final Article article;
  final VoidCallback onTap;

  const _NewsCard({
    required this.article,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              child: _ArticleImage(
                imageUrl: article.displayImageUrl,
                width: double.infinity,
                height: 140,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.displayTitle,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A2B48),
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    article.displaySummary,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                      height: 1.35,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 12,
                        color: Color(0xFF94A3B8),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          article.displayPublishedAt,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          article.displaySource,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _ArticleQuickSignals(article: article),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArticleQuickSignals extends StatelessWidget {
  final Article article;

  const _ArticleQuickSignals({required this.article});

  @override
  Widget build(BuildContext context) {
    final categories = article.categories
        .map((category) => category.trim())
        .where((category) => category.isNotEmpty)
        .take(3)
        .toList();

    final sentimentSlices = _buildSentimentSlices(article);
    final politicalSlices = _buildPoliticalSlices(article);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: (categories.isNotEmpty ? categories : <String>['Uncategorized'])
              .map(
                (category) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A2B48).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    category,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF1A2B48),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 10),
        _SignalRow(
          icon: Icons.mood,
          label: 'Sentiment',
          slices: sentimentSlices,
        ),
        const SizedBox(height: 8),
        _SignalRow(
          icon: Icons.balance,
          label: 'Political Lean',
          slices: politicalSlices,
        ),
      ],
    );
  }
}

class _SignalRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<_ScoreSlice> slices;

  const _SignalRow({
    required this.icon,
    required this.label,
    required this.slices,
  });

  @override
  Widget build(BuildContext context) {
    final dominant = _dominantSlice(slices);

    return Row(
      children: [
        SizedBox(
          width: 102,
          child: Row(
            children: [
              Icon(icon, size: 14, color: const Color(0xFF64748B)),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _SegmentedBar(slices: slices)),
        const SizedBox(width: 8),
        Text(
          dominant?.label ?? 'N/A',
          style: TextStyle(
            fontSize: 11,
            color: dominant?.color ?? const Color(0xFF64748B),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _SegmentedBar extends StatelessWidget {
  final List<_ScoreSlice> slices;

  const _SegmentedBar({
    required this.slices,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 8,
        child: Row(
          children: slices
              .map(
                (slice) => Expanded(
                  flex: (slice.value * 1000).round().clamp(1, 100000),
                  child: ColoredBox(color: slice.color),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _ScoreSlice {
  final String key;
  final String label;
  final double value;
  final Color color;

  const _ScoreSlice({
    required this.key,
    required this.label,
    required this.value,
    required this.color,
  });
}

_ScoreSlice? _dominantSlice(List<_ScoreSlice> slices) {
  if (slices.isEmpty) {
    return null;
  }

  var current = slices.first;
  for (var i = 1; i < slices.length; i++) {
    if (slices[i].value > current.value) {
      current = slices[i];
    }
  }
  return current;
}

List<_ScoreSlice> _buildSentimentSlices(Article article) {
  final base = _normalizeScoreMap(
    map: article.sentimentScore,
    keys: const ['optimistic', 'pessimistic', 'neutral'],
    fallbackFromSingle: article.sentiment,
    aliases: const {
      'optimistic': ['optimistic', 'positive'],
      'pessimistic': ['pessimistic', 'negative'],
      'neutral': ['neutral'],
    },
  );

  return [
    _ScoreSlice(
      key: 'optimistic',
      label: 'Optimistic',
      value: base['optimistic'] ?? 0.3334,
      color: _sentimentPositiveColor,
    ),
    _ScoreSlice(
      key: 'pessimistic',
      label: 'Pessimistic',
      value: base['pessimistic'] ?? 0.3333,
      color: _sentimentNegativeColor,
    ),
    _ScoreSlice(
      key: 'neutral',
      label: 'Neutral',
      value: base['neutral'] ?? 0.3333,
      color: _sentimentNeutralColor,
    ),
  ];
}

List<_ScoreSlice> _buildPoliticalSlices(Article article) {
  final base = _normalizeScoreMap(
    map: article.politicalLeanScore,
    keys: const ['leftist', 'rightist', 'neutral'],
    fallbackFromSingle: article.politicalLean,
    aliases: const {
      'leftist': ['left', 'leftist'],
      'rightist': ['right', 'rightist'],
      'neutral': ['neutral', 'center'],
    },
  );

  return [
    _ScoreSlice(
      key: 'leftist',
      label: 'Left',
      value: base['leftist'] ?? 0.3334,
      color: _politicalLeftColor,
    ),
    _ScoreSlice(
      key: 'neutral',
      label: 'Neutral',
      value: base['neutral'] ?? 0.3333,
      color: _politicalNeutralColor,
    ),
    _ScoreSlice(
      key: 'rightist',
      label: 'Right',
      value: base['rightist'] ?? 0.3333,
      color: _politicalRightColor,
    ),
  ];
}

Map<String, double> _normalizeScoreMap({
  required Map<String, double> map,
  required List<String> keys,
  required String? fallbackFromSingle,
  required Map<String, List<String>> aliases,
}) {
  double valueFromAliases(List<String> options) {
    for (final key in options) {
      final found = map[key];
      if (found != null && found >= 0) {
        return found;
      }
    }
    return 0;
  }

  final raw = <String, double>{};
  for (final key in keys) {
    raw[key] = valueFromAliases(aliases[key] ?? [key]);
  }

  final total = raw.values.fold<double>(0, (sum, value) => sum + value);
  if (total > 0) {
    return raw.map((key, value) => MapEntry(key, value / total));
  }

  final normalizedFallback = (fallbackFromSingle ?? '').toLowerCase().trim();
  if (normalizedFallback.isNotEmpty) {
    for (final key in keys) {
      final matches = aliases[key] ?? [key];
      if (matches.contains(normalizedFallback)) {
        return {
          for (final item in keys) item: item == key ? 1.0 : 0.0,
        };
      }
    }
  }

  final equalShare = 1 / keys.length;
  return {
    for (final key in keys) key: equalShare,
  };
}

class _ArticleImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double height;

  const _ArticleImage({
    required this.imageUrl,
    this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final trimmedUrl = imageUrl?.trim();
    if (trimmedUrl == null || trimmedUrl.isEmpty) {
      return _fallbackContainer();
    }

    return SizedBox(
      width: width,
      height: height,
      child: Image.network(
        trimmedUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _fallbackContainer(),
      ),
    );
  }

  Widget _fallbackContainer() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[200],
      child: Icon(
        Icons.article_outlined,
        color: Colors.grey[500],
        size: 34,
      ),
    );
  }
}
