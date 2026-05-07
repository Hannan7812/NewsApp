import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'package:newsapp/models/article.dart';
import 'package:url_launcher/url_launcher.dart';

const Color _sentimentPositiveColor = Color(0xFF16A34A);
const Color _sentimentNegativeColor = Color(0xFFDC2626);
const Color _sentimentNeutralColor = Color(0xFF64748B);
const Color _politicalLeftColor = Color(0xFF2563EB);
const Color _politicalRightColor = Color(0xFFF97316);
const Color _politicalNeutralColor = Color(0xFF64748B);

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
    final contentForHighlights = [
      currentArticle.displaySummary,
      currentArticle.displayBody,
      if (currentArticle.link != null && currentArticle.link!.trim().isNotEmpty)
        currentArticle.link!,
      if (currentArticle.rawTags.isNotEmpty) currentArticle.rawTags.join(', '),
    ].join('\n');
    final activeHighlightDefinitions = _filterActiveHighlightDefinitions(
      content: contentForHighlights,
      definitions: highlightDefinitions,
    );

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
                    onPressed: () => _openArticleLink(currentArticle.link),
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
                        if (activeHighlightDefinitions.isNotEmpty) ...[
                          _HighlightLegend(definitions: activeHighlightDefinitions),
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
                        _ArticleSignalsSection(article: currentArticle),
                        const SizedBox(height: 14),
                        _SectionCard(
                          title: 'Summary',
                          content: currentArticle.displaySummary,
                          highlightDefinitions: activeHighlightDefinitions,
                        ),
                        const SizedBox(height: 14),
                        _ArticleBodyCard(
                          content: currentArticle.displayBody,
                          highlightDefinitions: activeHighlightDefinitions,
                        ),
                        if (currentArticle.link != null &&
                            currentArticle.link!.trim().isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _SourceUrlCard(
                            url: currentArticle.link!,
                          ),
                        ],
                        if (currentArticle.rawTags.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _SectionCard(
                            title: 'Raw Tags',
                            content: currentArticle.rawTags.join(', '),
                            highlightDefinitions: activeHighlightDefinitions,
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

class _ArticleBodyCard extends StatelessWidget {
  final String content;
  final List<_HighlightDefinition> highlightDefinitions;

  const _ArticleBodyCard({
    required this.content,
    required this.highlightDefinitions,
  });

  List<String> _splitIntoParagraphs(String text) {
    // Split by double newlines first (explicit paragraph breaks)
    final doubleNewlineParts = text
        .split(RegExp(r'\n{2,}'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (doubleNewlineParts.length > 1) {
      return doubleNewlineParts;
    }

    // Otherwise split by single newlines
    final lines = text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (lines.length > 1) {
      return lines;
    }

    // Single block: split into sentence groups (every 3 sentences = 1 paragraph)
    final sentences = text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (sentences.length <= 3) {
      return [text.trim()];
    }

    final paragraphs = <String>[];
    for (var i = 0; i < sentences.length; i += 3) {
      final chunk = sentences
          .sublist(i, (i + 3).clamp(0, sentences.length))
          .join(' ');
      paragraphs.add(chunk);
    }
    return paragraphs;
  }

  @override
  Widget build(BuildContext context) {
    final paragraphs = _splitIntoParagraphs(content);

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
          const Text(
            'Article',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A2B48),
            ),
          ),
          const SizedBox(height: 12),
          ...paragraphs.asMap().entries.map((entry) {
            final index = entry.key;
            final paragraph = entry.value;
            final isFirst = index == 0;
            final isLast = index == paragraphs.length - 1;

            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0.0 : 14.0),
              child: _KeywordHighlightText(
                content: paragraph,
                definitions: highlightDefinitions,
                baseStyle: TextStyle(
                  fontSize: isFirst ? 15.5 : 14.5,
                  color: isFirst
                      ? const Color(0xFF1E293B)
                      : const Color(0xFF374151),
                  height: 1.75,
                  fontWeight:
                      isFirst ? FontWeight.w500 : FontWeight.w400,
                  letterSpacing: 0.1,
                ),
              ),
            );
          }),
        ],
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

class _SourceUrlCard extends StatelessWidget {
  final String url;

  const _SourceUrlCard({required this.url});

  @override
  Widget build(BuildContext context) {
    final trimmedUrl = url.trim();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        color: Colors.white,
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Source URL',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A2B48),
            ),
          ),
          const SizedBox(height: 8),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _openArticleLink(trimmedUrl),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(
                      Icons.link,
                      size: 16,
                      color: Color(0xFF2563EB),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        trimmedUrl,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF2563EB),
                          decoration: TextDecoration.underline,
                          decorationColor: Color(0xFF2563EB),
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => _copyToClipboard(context, trimmedUrl),
                icon: const Icon(Icons.copy, size: 16),
                label: const Text('Copy link'),
              ),
              const SizedBox(width: 6),
              FilledButton.tonalIcon(
                onPressed: () => _openArticleLink(trimmedUrl),
                icon: const Icon(Icons.open_in_new, size: 16),
                label: const Text('Open'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ArticleSignalsSection extends StatelessWidget {
  final Article article;

  const _ArticleSignalsSection({required this.article});

  @override
  Widget build(BuildContext context) {
    final sentimentSlices = _buildSentimentSlices(article);
    final politicalSlices = _buildPoliticalSlices(article);
    final dominantSentiment = _dominantSlice(sentimentSlices);
    final dominantPolitical = _dominantSlice(politicalSlices);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: const Color(0xFFF8FAFC),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Article Signals',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A2B48),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Quickly understand emotional tone and political framing at a glance.',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          _DetailedSignalCard(
            title: 'Sentiment Distribution',
            icon: Icons.mood,
            slices: sentimentSlices,
            dominantLabel: dominantSentiment?.label ?? 'Unknown',
          ),
          const SizedBox(height: 12),
          _DetailedSignalCard(
            title: 'Political Lean Distribution',
            icon: Icons.balance,
            slices: politicalSlices,
            dominantLabel: dominantPolitical?.label ?? 'Unknown',
          ),
          const SizedBox(height: 12),
          _MetaPill(
            icon: Icons.category,
            text: 'Categories: ${article.categories.isEmpty ? 'N/A' : article.categories.length}',
          ),
        ],
      ),
    );
  }
}

class _DetailedSignalCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_ScoreSlice> slices;
  final String dominantLabel;

  const _DetailedSignalCard({
    required this.title,
    required this.icon,
    required this.slices,
    required this.dominantLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(icon, size: 16, color: const Color(0xFF1A2B48)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A2B48),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                dominantLabel,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF334155),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          Center(
            child: _SignalDonut(
              slices: slices,
              centerLabel: dominantLabel,
            ),
          ),
          const SizedBox(height: 12),
          _SegmentedBar(slices: slices, height: 10),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: slices
                .map(
                  (slice) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: slice.color.withValues(alpha: 0.12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: slice.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${slice.label} ${_toPercent(slice.value)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: slice.color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaPill({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFF64748B)),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF334155),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SignalDonut extends StatelessWidget {
  final List<_ScoreSlice> slices;
  final String centerLabel;

  const _SignalDonut({
    required this.slices,
    required this.centerLabel,
  });

  @override
  Widget build(BuildContext context) {
    final dominant = _dominantSlice(slices);
    return SizedBox(
      width: 130,
      height: 130,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(130, 130),
            painter: _DonutChartPainter(slices: slices),
          ),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(
                color: const Color(0xFFE2E8F0),
              ),
            ),
            padding: const EdgeInsets.all(6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  centerLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: dominant?.color ?? const Color(0xFF334155),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dominant == null ? '0%' : _toPercent(dominant.value),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final List<_ScoreSlice> slices;

  const _DonutChartPainter({required this.slices});

  @override
  void paint(Canvas canvas, Size size) {
    if (slices.isEmpty) {
      return;
    }

    final strokeWidth = size.width * 0.2;
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    var startAngle = -math.pi / 2;
    for (final slice in slices) {
      final sweep = (slice.value.clamp(0.0, 1.0)) * math.pi * 2;
      if (sweep <= 0) {
        continue;
      }
      paint.color = slice.color;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    if (oldDelegate.slices.length != slices.length) {
      return true;
    }

    for (var i = 0; i < slices.length; i++) {
      final old = oldDelegate.slices[i];
      final current = slices[i];
      if (old.value != current.value || old.color != current.color) {
        return true;
      }
    }

    return false;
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
        return 'Key entity';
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
        return 'This keyword is a key entity extracted for this article.';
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
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (definition.kind == _HighlightKind.entity)
                    TextButton.icon(
                      onPressed: () => _openGoogleSearch(keyword),
                      icon: const Icon(Icons.search),
                      label: const Text('Search Google'),
                    ),
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text('Close'),
                  ),
                ],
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

  for (final keyword in article.positiveKeywords) {
    addKeyword(keyword, _HighlightKind.positive);
  }

  for (final keyword in article.negativeKeywords) {
    addKeyword(keyword, _HighlightKind.negative);
  }

  for (final keyword in article.leftistKeywords) {
    addKeyword(keyword, _HighlightKind.left);
  }

  for (final keyword in article.rightistKeywords) {
    addKeyword(keyword, _HighlightKind.right);
  }

  for (final entity in article.keyEntities) {
    addKeyword(entity, _HighlightKind.entity);
  }

  return unique.values.toList();
}

List<_HighlightDefinition> _filterActiveHighlightDefinitions({
  required String content,
  required List<_HighlightDefinition> definitions,
}) {
  final lowerContent = content.toLowerCase();
  final active = <_HighlightDefinition>[];

  for (final definition in definitions) {
    final keyword = definition.keyword.trim();
    if (keyword.isEmpty) {
      continue;
    }

    if (_containsWholeWord(lowerContent, keyword.toLowerCase())) {
      active.add(definition);
    }
  }

  return active;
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

class _SegmentedBar extends StatelessWidget {
  final List<_ScoreSlice> slices;
  final double height;

  const _SegmentedBar({
    required this.slices,
    this.height = 8,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: height,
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

String _toPercent(double ratio) {
  final value = (ratio * 100).clamp(0, 100);
  return '${value.toStringAsFixed(0)}%';
}

Future<void> _openArticleLink(String? link) async {
  final trimmed = (link ?? '').trim();
  if (trimmed.isEmpty) {
    return;
  }

  final uri = Uri.tryParse(trimmed);
  if (uri == null) {
    return;
  }

  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

Future<void> _openGoogleSearch(String keyword) async {
  final trimmed = keyword.trim();
  if (trimmed.isEmpty) {
    return;
  }

  final uri = Uri.parse(
    'https://www.google.com/search?q=${Uri.encodeQueryComponent(trimmed)}',
  );
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

Future<void> _copyToClipboard(BuildContext context, String value) async {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return;
  }

  await Clipboard.setData(ClipboardData(text: trimmed));
  if (!context.mounted) {
    return;
  }

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Link copied to clipboard'),
      duration: Duration(seconds: 2),
    ),
  );
}
