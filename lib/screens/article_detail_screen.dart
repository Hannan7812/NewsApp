import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:newsapp/models/article.dart';

class ArticleDetailScreen extends StatelessWidget {
  final VoidCallback onBack;
  final Article? article;

  const ArticleDetailScreen({
    super.key,
    required this.onBack,
    required this.article,
  });

  @override
  Widget build(BuildContext context) {
    if (article == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: onBack,
          ),
        ),
        body: const Center(child: Text('Article not found')),
      );
    }

    final currentArticle = article!;
    final highlightDefinitions = _buildHighlightDefinitions(currentArticle);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              pinned: true,
              automaticallyImplyLeading: false,
              toolbarHeight: 60,
              title: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    color: const Color(0xFF1A2B48),
                    onPressed: onBack,
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.open_in_new),
                    color: const Color(0xFF1A2B48),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ArticleHeroImage(imageUrl: currentArticle.displayImageUrl),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentArticle.displayTitle,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A2B48),
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF1A2B48),
                                    Color(0xFF3B5998),
                                  ],
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  currentArticle.displaySource[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    currentArticle.displaySource,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1A2B48),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    currentArticle.displayPublishedAt,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        if (highlightDefinitions.isNotEmpty) ...[
                          _HighlightLegend(definitions: highlightDefinitions),
                          const SizedBox(height: 20),
                        ],
                        if (currentArticle.categories.isNotEmpty) ...[
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: currentArticle.categories.map((category) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: const Color(0xFF1A2B48)
                                      .withValues(alpha: 0.08),
                                ),
                                child: Text(
                                  category,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1A2B48),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 20),
                        ],
                        _SectionCard(
                          title: 'Summary',
                          content: currentArticle.displaySummary,
                          highlightDefinitions: highlightDefinitions,
                        ),
                        const SizedBox(height: 14),
                        _SectionCard(
                          title: 'Article',
                          content: currentArticle.displayBody,
                          highlightDefinitions: highlightDefinitions,
                        ),
                        if (currentArticle.link != null &&
                            currentArticle.link!.trim().isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _SectionCard(
                            title: 'Source URL',
                            content: currentArticle.link!,
                            highlightDefinitions: highlightDefinitions,
                          ),
                        ],
                        if (currentArticle.rawTags.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _SectionCard(
                            title: 'Raw Tags',
                            content: currentArticle.rawTags.join(', '),
                            highlightDefinitions: highlightDefinitions,
                          ),
                        ],
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArticleHeroImage extends StatelessWidget {
  final String? imageUrl;

  const _ArticleHeroImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final trimmedUrl = imageUrl?.trim();

    if (trimmedUrl == null || trimmedUrl.isEmpty) {
      return _fallback();
    }

    return SizedBox(
      width: double.infinity,
      height: 250,
      child: Image.network(
        trimmedUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _fallback(),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      width: double.infinity,
      height: 250,
      color: Colors.grey[200],
      child: Icon(
        Icons.article_outlined,
        size: 44,
        color: Colors.grey[500],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String content;
  final List<_HighlightDefinition> highlightDefinitions;

  const _SectionCard({
    required this.title,
    required this.content,
    required this.highlightDefinitions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        color: Colors.white,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A2B48),
            ),
          ),
          const SizedBox(height: 8),
          _KeywordHighlightText(
            content: content,
            definitions: highlightDefinitions,
            baseStyle: const TextStyle(
              fontSize: 14,
              color: Color(0xFF475569),
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

enum _HighlightKind {
  positive,
  negative,
  left,
  right,
  neutral,
  category,
  entity,
  tag,
}

class _HighlightDefinition {
  final String keyword;
  final _HighlightKind kind;

  const _HighlightDefinition({
    required this.keyword,
    required this.kind,
  });

  String get normalizedKeyword => keyword.toLowerCase();

  String get label {
    switch (kind) {
      case _HighlightKind.positive:
        return 'Positive sentiment';
      case _HighlightKind.negative:
        return 'Negative sentiment';
      case _HighlightKind.left:
        return 'Left-leaning';
      case _HighlightKind.right:
        return 'Right-leaning';
      case _HighlightKind.neutral:
        return 'Neutral framing';
      case _HighlightKind.category:
        return 'Topic category';
      case _HighlightKind.entity:
        return 'Named entity';
      case _HighlightKind.tag:
        return 'Tagged keyword';
    }
  }

  String get description {
    switch (kind) {
      case _HighlightKind.positive:
        return 'This keyword indicates optimistic or favorable language.';
      case _HighlightKind.negative:
        return 'This keyword indicates pessimistic or adverse language.';
      case _HighlightKind.left:
        return 'This keyword is associated with left-leaning framing.';
      case _HighlightKind.right:
        return 'This keyword is associated with right-leaning framing.';
      case _HighlightKind.neutral:
        return 'This keyword is associated with neutral framing.';
      case _HighlightKind.category:
        return 'This keyword is one of the detected article categories.';
      case _HighlightKind.entity:
        return 'This keyword is a detected person, place, organization, or entity.';
      case _HighlightKind.tag:
        return 'This keyword came from the article tags.';
    }
  }

  Color get backgroundColor {
    switch (kind) {
      case _HighlightKind.positive:
        return const Color(0xFFE4F8EB);
      case _HighlightKind.negative:
        return const Color(0xFFFDE6E6);
      case _HighlightKind.left:
        return const Color(0xFFE7F0FF);
      case _HighlightKind.right:
        return const Color(0xFFFFEEDC);
      case _HighlightKind.neutral:
        return const Color(0xFFF2F4F7);
      case _HighlightKind.category:
        return const Color(0xFFEAF4FF);
      case _HighlightKind.entity:
        return const Color(0xFFF0EDFF);
      case _HighlightKind.tag:
        return const Color(0xFFFFF6D8);
    }
  }

  Color get foregroundColor {
    switch (kind) {
      case _HighlightKind.positive:
        return const Color(0xFF136B3A);
      case _HighlightKind.negative:
        return const Color(0xFF9A1F1F);
      case _HighlightKind.left:
        return const Color(0xFF0E4FA8);
      case _HighlightKind.right:
        return const Color(0xFF9C5400);
      case _HighlightKind.neutral:
        return const Color(0xFF475569);
      case _HighlightKind.category:
        return const Color(0xFF1D4ED8);
      case _HighlightKind.entity:
        return const Color(0xFF5B21B6);
      case _HighlightKind.tag:
        return const Color(0xFF7A5A00);
    }
  }
}

class _KeywordHighlightText extends StatefulWidget {
  final String content;
  final List<_HighlightDefinition> definitions;
  final TextStyle baseStyle;

  const _KeywordHighlightText({
    required this.content,
    required this.definitions,
    required this.baseStyle,
  });

  @override
  State<_KeywordHighlightText> createState() => _KeywordHighlightTextState();
}

class _KeywordHighlightTextState extends State<_KeywordHighlightText> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();

    if (widget.definitions.isEmpty) {
      return Text(widget.content, style: widget.baseStyle);
    }

    return RichText(
      text: TextSpan(
        style: widget.baseStyle,
        children: _buildSpans(
          context,
          widget.content,
          widget.definitions,
          widget.baseStyle,
        ),
      ),
    );
  }

  List<InlineSpan> _buildSpans(
    BuildContext context,
    String content,
    List<_HighlightDefinition> definitions,
    TextStyle baseStyle,
  ) {
    final lowerContent = content.toLowerCase();
    final spans = <InlineSpan>[];
    final sortedDefinitions = [...definitions]
      ..sort((a, b) => b.keyword.length.compareTo(a.keyword.length));

    var index = 0;

    while (index < content.length) {
      _HighlightMatch? bestMatch;

      for (final definition in sortedDefinitions) {
        final keyword = definition.normalizedKeyword;
        if (keyword.isEmpty) {
          continue;
        }

        final matchIndex = lowerContent.indexOf(keyword, index);
        if (matchIndex == -1) {
          continue;
        }

        if (!_matchesBoundary(content, matchIndex, definition.keyword.length)) {
          continue;
        }

        if (bestMatch == null ||
            matchIndex < bestMatch.start ||
            (matchIndex == bestMatch.start &&
                definition.keyword.length > bestMatch.length)) {
          bestMatch = _HighlightMatch(
            start: matchIndex,
            length: definition.keyword.length,
            definition: definition,
          );
        }
      }

      if (bestMatch == null) {
        spans.add(TextSpan(text: content.substring(index)));
        break;
      }

      if (bestMatch.start > index) {
        spans.add(TextSpan(text: content.substring(index, bestMatch.start)));
      }

      final matchedText = content.substring(
        bestMatch.start,
        bestMatch.start + bestMatch.length,
      );

      final recognizer = TapGestureRecognizer()
        ..onTap = () {
          _showHighlightInfo(context, bestMatch!.definition, matchedText);
        };
      _recognizers.add(recognizer);

      spans.add(
        TextSpan(
          text: matchedText,
          recognizer: recognizer,
          style: baseStyle.copyWith(
            color: bestMatch.definition.foregroundColor,
            fontWeight: FontWeight.w700,
            backgroundColor: bestMatch.definition.backgroundColor,
          ),
        ),
      );

      index = bestMatch.start + bestMatch.length;
    }

    return spans;
  }

  bool _matchesBoundary(String text, int start, int length) {
    final end = start + length;

    final hasLeadingBoundary = start == 0 || !_isWordChar(text.codeUnitAt(start - 1));
    final hasTrailingBoundary = end >= text.length || !_isWordChar(text.codeUnitAt(end));

    return hasLeadingBoundary && hasTrailingBoundary;
  }

  bool _isWordChar(int charCode) {
    final isNumber = charCode >= 48 && charCode <= 57;
    final isUpper = charCode >= 65 && charCode <= 90;
    final isLower = charCode >= 97 && charCode <= 122;
    return isNumber || isUpper || isLower;
  }
}

class _HighlightLegend extends StatelessWidget {
  final List<_HighlightDefinition> definitions;

  const _HighlightLegend({required this.definitions});

  @override
  Widget build(BuildContext context) {
    final uniqueByKind = <_HighlightKind, _HighlightDefinition>{};
    for (final definition in definitions) {
      uniqueByKind[definition.kind] ??= definition;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFFF8FAFC),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Highlight Guide',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A2B48),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: uniqueByKind.values.map((definition) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: definition.backgroundColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  definition.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: definition.foregroundColor,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _HighlightMatch {
  final int start;
  final int length;
  final _HighlightDefinition definition;

  const _HighlightMatch({
    required this.start,
    required this.length,
    required this.definition,
  });
}

void _showHighlightInfo(
  BuildContext context,
  _HighlightDefinition definition,
  String keyword,
) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: definition.backgroundColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  keyword,
                  style: TextStyle(
                    color: definition.foregroundColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                definition.label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A2B48),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                definition.description,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF475569),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

List<_HighlightDefinition> _buildHighlightDefinitions(Article article) {
  final unique = <String, _HighlightDefinition>{};

  void addKeyword(String keyword, _HighlightKind kind) {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final key = trimmed.toLowerCase();
    unique.putIfAbsent(
      key,
      () => _HighlightDefinition(keyword: trimmed, kind: kind),
    );
  }

  for (final category in article.categories) {
    addKeyword(category, _HighlightKind.category);
  }

  // Fallback inference from visible article text when structured metadata is sparse.
  final searchableText = [
    article.displayTitle,
    article.displaySummary,
    article.displayBody,
  ].join(' ');

  for (final keyword in _findLexiconMatches(searchableText, _positiveLexicon)) {
    addKeyword(keyword, _HighlightKind.positive);
  }

  for (final keyword in _findLexiconMatches(searchableText, _negativeLexicon)) {
    addKeyword(keyword, _HighlightKind.negative);
  }

  for (final keyword in _findLexiconMatches(searchableText, _leftLexicon)) {
    addKeyword(keyword, _HighlightKind.left);
  }

  for (final keyword in _findLexiconMatches(searchableText, _rightLexicon)) {
    addKeyword(keyword, _HighlightKind.right);
  }

  for (final keyword in _findLexiconMatches(searchableText, _neutralLexicon)) {
    addKeyword(keyword, _HighlightKind.neutral);
  }

  for (final entity in article.insights?.keyNamedEntities ?? const <String>[]) {
    addKeyword(entity, _HighlightKind.entity);
  }

  final sentiment = article.insights?.sentiment.toLowerCase().trim();
  if (sentiment == 'optimistic' || sentiment == 'positive') {
    addKeyword('optimistic', _HighlightKind.positive);
    addKeyword('positive', _HighlightKind.positive);
  } else if (sentiment == 'pessimistic' || sentiment == 'negative') {
    addKeyword('pessimistic', _HighlightKind.negative);
    addKeyword('negative', _HighlightKind.negative);
  } else if (sentiment == 'neutral') {
    addKeyword('neutral', _HighlightKind.neutral);
  }

  final leaning = article.insights?.politicalLeaning.toLowerCase().trim();
  if (leaning == 'left') {
    addKeyword('left', _HighlightKind.left);
    addKeyword('left-leaning', _HighlightKind.left);
  } else if (leaning == 'right') {
    addKeyword('right', _HighlightKind.right);
    addKeyword('right-leaning', _HighlightKind.right);
  } else if (leaning == 'neutral' || leaning == 'center') {
    addKeyword('neutral', _HighlightKind.neutral);
    addKeyword('center', _HighlightKind.neutral);
  }

  for (final rawTag in article.rawTags) {
    final trimmed = rawTag.trim();
    if (trimmed.isEmpty) {
      continue;
    }

    final parts = trimmed.split(':');
    if (parts.length >= 2) {
      final prefix = parts.first.toLowerCase().trim();
      final value = parts.sublist(1).join(':').trim();
      final lowerValue = value.toLowerCase();

      if (prefix.contains('sentiment') || prefix.contains('tone') || prefix.contains('polarity')) {
        if (lowerValue == 'positive' || lowerValue == 'optimistic') {
          addKeyword(value, _HighlightKind.positive);
        } else if (lowerValue == 'negative' || lowerValue == 'pessimistic') {
          addKeyword(value, _HighlightKind.negative);
        } else {
          addKeyword(value, _HighlightKind.neutral);
        }
        continue;
      }

      if (prefix.contains('lean') || prefix.contains('bias') || prefix.contains('political')) {
        if (lowerValue == 'left') {
          addKeyword(value, _HighlightKind.left);
        } else if (lowerValue == 'right') {
          addKeyword(value, _HighlightKind.right);
        } else {
          addKeyword(value, _HighlightKind.neutral);
        }
        continue;
      }

      if (prefix.contains('category') || prefix.contains('topic')) {
        addKeyword(value, _HighlightKind.category);
        continue;
      }

      addKeyword(value, _HighlightKind.tag);
      continue;
    }

    addKeyword(trimmed, _HighlightKind.tag);
  }

  return unique.values.toList();
}

Set<String> _findLexiconMatches(String text, Set<String> lexicon) {
  final lowerText = text.toLowerCase();
  final matches = <String>{};

  for (final candidate in lexicon) {
    final normalized = candidate.trim().toLowerCase();
    if (normalized.isEmpty) {
      continue;
    }

    if (_containsWholeWord(lowerText, normalized)) {
      matches.add(candidate);
    }
  }

  return matches;
}

bool _containsWholeWord(String text, String keyword) {
  var start = 0;

  while (start < text.length) {
    final index = text.indexOf(keyword, start);
    if (index == -1) {
      return false;
    }

    final end = index + keyword.length;
    final hasLeadingBoundary =
        index == 0 || !_isWordCodeUnit(text.codeUnitAt(index - 1));
    final hasTrailingBoundary =
        end >= text.length || !_isWordCodeUnit(text.codeUnitAt(end));

    if (hasLeadingBoundary && hasTrailingBoundary) {
      return true;
    }

    start = index + 1;
  }

  return false;
}

bool _isWordCodeUnit(int charCode) {
  final isNumber = charCode >= 48 && charCode <= 57;
  final isUpper = charCode >= 65 && charCode <= 90;
  final isLower = charCode >= 97 && charCode <= 122;
  return isNumber || isUpper || isLower;
}

const Set<String> _positiveLexicon = {
  'improve',
  'improved',
  'growth',
  'gains',
  'benefit',
  'success',
  'progress',
  'optimistic',
  'positive',
  'breakthrough',
  'record high',
  'strong',
  'stability',
  'resilient',
};

const Set<String> _negativeLexicon = {
  'crisis',
  'decline',
  'loss',
  'losses',
  'risk',
  'threat',
  'conflict',
  'violence',
  'pessimistic',
  'negative',
  'failure',
  'recession',
  'collapse',
  'shortage',
  'outage',
};

const Set<String> _leftLexicon = {
  'welfare',
  'equity',
  'social justice',
  'regulation',
  'labor union',
  'public healthcare',
  'redistribution',
  'progressive',
  'green new deal',
  'collective bargaining',
};

const Set<String> _rightLexicon = {
  'tax cuts',
  'border security',
  'free market',
  'deregulation',
  'traditional values',
  'private sector',
  'fiscal conservatism',
  'law and order',
  'small government',
  'national sovereignty',
};

const Set<String> _neutralLexicon = {
  'according to',
  'reported',
  'stated',
  'analysis',
  'data',
  'officials',
  'sources',
  'estimate',
  'neutral',
  'center',
};
