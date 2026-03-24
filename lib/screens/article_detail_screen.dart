import 'package:flutter/material.dart';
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
                        ),
                        const SizedBox(height: 14),
                        _SectionCard(
                          title: 'Article',
                          content: currentArticle.displayBody,
                        ),
                        if (currentArticle.link != null &&
                            currentArticle.link!.trim().isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _SectionCard(
                            title: 'Source URL',
                            content: currentArticle.link!,
                          ),
                        ],
                        if (currentArticle.rawTags.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _SectionCard(
                            title: 'Raw Tags',
                            content: currentArticle.rawTags.join(', '),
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

  const _SectionCard({
    required this.title,
    required this.content,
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
          Text(
            content,
            style: const TextStyle(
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
