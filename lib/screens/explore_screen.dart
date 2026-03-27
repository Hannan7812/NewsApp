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

class ExploreScreen extends StatefulWidget {
  final Function(Article) onArticleClick;
  final VoidCallback? onOpenSettings;

  const ExploreScreen({
    super.key,
    required this.onArticleClick,
    this.onOpenSettings,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const List<String> _allCategories = <String>[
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

  final Set<String> _selectedCategories = <String>{};
  Future<List<Article>>? _resultsFuture;
  bool _hasQueried = false;

  @override
  void initState() {
    super.initState();
    _selectedCategories.addAll(ArticleService.exploreSelectedCategories);
    _hasQueried = ArticleService.exploreHasQueried;
    final lastResults = ArticleService.exploreLastResults;
    if (lastResults != null) {
      _resultsFuture = Future<List<Article>>.value(lastResults);
    }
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

  List<String> _buildExplorableCategories() {
    final preferred = (UserSessionService.currentPreferences
                ?.preferredNewsCategories ??
            const <String>[])
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toSet();

    final filtered = _allCategories
        .where((c) => !preferred.contains(c.trim().toLowerCase()))
        .toList();

    if (filtered.isEmpty) {
      return List<String>.from(_allCategories);
    }

    return filtered;
  }

  void _runExploreQuery() {
    if (_selectedCategories.isEmpty) {
      return;
    }

    final selectedSnapshot = Set<String>.from(_selectedCategories);
    ArticleService.setExploreSelectedCategories(selectedSnapshot);
    ArticleService.markExploreQueriedWithoutResult();

    setState(() {
      _hasQueried = true;
      _resultsFuture = ArticleService.fetchFeed(
        preferredCategories: selectedSnapshot.toList(),
        limit: 20,
      ).then((results) {
        ArticleService.setExploreResultState(
          selectedCategories: selectedSnapshot,
          results: results,
        );
        return results;
      });
    });
  }

  void _showScreenInfo() {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('About Explore'),
          content: const Text(
            'Explore lets you discover articles beyond your default preferences. Select one or more categories and load the latest stories for those interests.',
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

    final categories = _buildExplorableCategories();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              pinned: true,
              toolbarHeight: 72,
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
                    const Text(
                      'Explore',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A2B48),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.info_outline),
                      color: const Color(0xFF1A2B48),
                      tooltip: 'About Explore',
                      onPressed: _showScreenInfo,
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    const Text(
                      'Select categories to explore',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A2B48),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((category) {
                        final selected = _selectedCategories.contains(category);
                        return FilterChip(
                          label: Text(category),
                          selected: selected,
                          onSelected: (isSelected) {
                            setState(() {
                              if (isSelected) {
                                _selectedCategories.add(category);
                              } else {
                                _selectedCategories.remove(category);
                              }
                              ArticleService.setExploreSelectedCategories(
                                _selectedCategories,
                              );
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed:
                            _selectedCategories.isEmpty ? null : _runExploreQuery,
                        icon: const Icon(Icons.search),
                        label: const Text('Load Latest Articles'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildResultsSection(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsSection() {
    if (!_hasQueried || _resultsFuture == null) {
      return const _ExploreStateCard(
        icon: Icons.explore,
        title: 'Choose categories to begin',
        subtitle:
            'Select one or more categories and tap "Load Latest Articles".',
      );
    }

    return FutureBuilder<List<Article>>(
      future: _resultsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return _ExploreStateCard(
            icon: Icons.cloud_off,
            title: 'Could not load explore articles',
            subtitle: 'Please check your network and try again.',
            actionLabel: 'Retry',
            onAction: _runExploreQuery,
          );
        }

        final articles = snapshot.data ?? const <Article>[];
        if (articles.isEmpty) {
          return const _ExploreStateCard(
            icon: Icons.newspaper,
            title: 'No articles found',
            subtitle: 'No results were found for the selected categories.',
          );
        }

        return Column(
          children: articles.map((article) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: _NewsCard(
                article: article,
                onTap: () => widget.onArticleClick(article),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _ExploreStateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _ExploreStateCard({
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
          Icon(icon, color: const Color(0xFF64748B), size: 30),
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
            FilledButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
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
