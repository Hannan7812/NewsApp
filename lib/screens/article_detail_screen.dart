import 'package:flutter/material.dart';
import 'package:newsapp/data/dummy_data.dart';

class ArticleDetailScreen extends StatelessWidget {
  final VoidCallback onBack;
  final String? articleId;

  const ArticleDetailScreen({
    super.key,
    required this.onBack,
    required this.articleId,
  });

  @override
  Widget build(BuildContext context) {
    // Find article in dummy data
    dynamic article;
    if (articleId == breakingNews.id) {
      article = breakingNews;
    } else {
      try {
        article = newsItems.firstWhere(
          (item) => item.id == articleId,
        );
      } catch (e) {
        article = null;
      }
    }

    if (article == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: onBack,
          ),
        ),
        body: const Center(
          child: Text('Article not found'),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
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
                    icon: const Icon(Icons.share),
                    color: const Color(0xFF1A2B48),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            // Content
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero Image
                  Container(
                    width: double.infinity,
                    height: 250,
                    color: Colors.grey[200],
                    child: Image.network(
                      article.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: const Center(
                            child: Icon(Icons.image_not_supported),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          article.headline,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A2B48),
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Author and Date
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF1A2B48),
                                    Color(0xFF3B5998)
                                  ],
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  article.author[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  article.author,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1A2B48),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  article.publicationDate,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Content
                        Text(
                          article.content,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF475569),
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 32),
                        // Article Insights Section
                        if (article.insights != null) ...[
                          const Text(
                            'Article Insights',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A2B48),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Political Leaning Card
                          _InsightCard(
                            title: 'Political Leaning',
                            value: article.insights.politicalLeaning,
                            icon: Icons.balance,
                            color: _getLeaningColor(article.insights.politicalLeaning),
                          ),
                          const SizedBox(height: 12),
                          // Sentiment Card
                          _InsightCard(
                            title: 'Sentiment',
                            value: article.insights.sentiment,
                            icon: Icons.mood,
                            color: _getSentimentColor(article.insights.sentiment),
                          ),
                          const SizedBox(height: 12),
                          // Summary Card
                          Container(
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
                                  'Summary',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1A2B48),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  article.insights.summary,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF64748B),
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Outlet History Card
                          Container(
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
                                  'Outlet History',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1A2B48),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  article.insights.outletHistory,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF64748B),
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),
                        ],
                        // Spectrum Section
                        if (article.spectrum != null) ...[
                          const Text(
                            'Coverage from Across the Spectrum',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A2B48),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Left Perspective
                          _SpectrumSection(
                            title: 'Left-Leaning Sources',
                            color: Colors.blue,
                            sources: article.spectrum!.left,
                          ),
                          const SizedBox(height: 16),
                          // Center Perspective
                          _SpectrumSection(
                            title: 'Center Sources',
                            color: Colors.grey,
                            sources: article.spectrum!.center,
                          ),
                          const SizedBox(height: 16),
                          // Right Perspective
                          _SpectrumSection(
                            title: 'Right-Leaning Sources',
                            color: Colors.red,
                            sources: article.spectrum!.right,
                          ),
                        ],
                        const SizedBox(height: 32),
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

class _SpectrumSection extends StatelessWidget {
  final String title;
  final Color color;
  final List<dynamic> sources;

  const _SpectrumSection({
    required this.title,
    required this.color,
    required this.sources,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        color: Colors.white,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A2B48),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...sources.map((source) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    source.source,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A2B48),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    source.headline,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

Color _getLeaningColor(String leaning) {
  switch (leaning.toLowerCase()) {
    case 'left':
      return Colors.blue;
    case 'right':
      return Colors.red;
    case 'neutral':
    default:
      return Colors.grey;
  }
}

Color _getSentimentColor(String sentiment) {
  switch (sentiment.toLowerCase()) {
    case 'optimistic':
      return Colors.green;
    case 'pessimistic':
      return Colors.red;
    case 'neutral':
    default:
      return Colors.grey;
  }
}

class _InsightCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _InsightCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        color: Colors.white,
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.1),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF94A3B8),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A2B48),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

