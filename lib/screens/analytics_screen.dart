import 'package:flutter/material.dart';
import 'package:newsapp/models/analytics_model.dart';
import 'package:newsapp/services/user_session_service.dart';

class AnalyticsScreen extends StatelessWidget {
  final VoidCallback onStartBrowsing;

  const AnalyticsScreen({
    super.key,
    required this.onStartBrowsing,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserAnalytics?>(
      valueListenable: UserSessionService.analyticsNotifier,
      builder: (context, analytics, _) {
        final resolvedAnalytics = analytics ?? const UserAnalytics();
        return _AnalyticsContent(
          analytics: resolvedAnalytics,
          onStartBrowsing: onStartBrowsing,
        );
      },
    );
  }
}

class _AnalyticsContent extends StatelessWidget {
  final UserAnalytics analytics;
  final VoidCallback onStartBrowsing;

  const _AnalyticsContent({
    required this.analytics,
    required this.onStartBrowsing,
  });

  @override
  Widget build(BuildContext context) {
    final sentimentAverages = analytics.averageSentimentScores;
    final politicalAverages = analytics.averagePoliticalLeanScores;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              pinned: true,
              automaticallyImplyLeading: false,
              toolbarHeight: 90,
              title: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Your Analytics',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A2B48),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Track your media consumption',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16.0),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (!analytics.hasAnyData)
                    _EmptyAnalyticsCard(
                      onStartBrowsing: onStartBrowsing,
                    )
                  else ...[
                    _StatCard(
                      icon: Icons.library_books,
                      label: 'Articles Read',
                      value: '${analytics.articlesRead}',
                      color: Colors.blue,
                      onTap: () => _showAnalyticsInfo(
                        context,
                        title: 'Articles Read',
                        description:
                            'Total number of article cards you opened.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    _StatCard(
                      icon: Icons.account_tree,
                      label: 'Key Entities Read About',
                      value: '${analytics.keyEntitiesRead}',
                      color: Colors.deepPurple,
                      onTap: () => _showAnalyticsInfo(
                        context,
                        title: 'Key Entities Read About',
                        description:
                            'Sum of key entities extracted from every article you clicked.',
                      ),
                    ),
                    const SizedBox(height: 24),
                    _ScoreChartCard(
                      title: 'My Media Diet: Sentiment',
                      subtitle:
                          'Average sentiment distribution across all clicked articles.',
                      slices: _buildSentimentSlices(sentimentAverages),
                      onTap: () => _showAnalyticsInfo(
                        context,
                        title: 'Sentiment Media Diet',
                        description:
                            'This donut chart shows the average sentiment mix in the articles you open.',
                      ),
                    ),
                    const SizedBox(height: 16),
                    _ScoreChartCard(
                      title: 'My Media Diet: Political Lean',
                      subtitle:
                          'Average political-lean distribution across all clicked articles.',
                      slices: _buildPoliticalSlices(politicalAverages),
                      onTap: () => _showAnalyticsInfo(
                        context,
                        title: 'Political Lean Media Diet',
                        description:
                            'This donut chart shows the average political framing mix in what you read.',
                      ),
                    ),
                    const SizedBox(height: 24),
                    _BlindspotCard(
                      categoryCounts: analytics.sortedCategoryCounts,
                      onHeaderTap: () => _showAnalyticsInfo(
                        context,
                        title: 'My Blindspots',
                        description:
                            'This section counts how often each category appears in articles you open. Lower counts can reveal reading gaps.',
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: color.withValues(alpha: 0.1),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A2B48),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.info_outline, color: Color(0xFF64748B), size: 18),
          ],
        ),
      ),
    );
  }
}

class _ScoreChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<_ScoreSlice> slices;
  final VoidCallback onTap;

  const _ScoreChartCard({
    required this.title,
    required this.subtitle,
    required this.slices,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A2B48),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.info_outline, size: 18, color: Color(0xFF64748B)),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: SizedBox(
                width: 180,
                height: 180,
                child: Stack(
                  children: [
                    CustomPaint(
                      painter: _DonutChartPainter(slices: slices),
                      size: const Size(180, 180),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...slices.map((slice) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _LegendItem(slice: slice),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _BlindspotCard extends StatelessWidget {
  final List<MapEntry<String, int>> categoryCounts;
  final VoidCallback onHeaderTap;

  const _BlindspotCard({
    required this.categoryCounts,
    required this.onHeaderTap,
  });

  @override
  Widget build(BuildContext context) {
    final maxCount = categoryCounts.fold<int>(1, (max, entry) {
      if (entry.value > max) {
        return entry.value;
      }
      return max;
    });

    return Column(
      children: [
        InkWell(
          onTap: onHeaderTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Row(
              children: const [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Blindspots',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A2B48),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'How often each category appears in your reading history.',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.info_outline, color: Color(0xFF64748B), size: 18),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...categoryCounts.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _CategoryCountItem(
              category: entry.key,
              value: entry.value,
              maxValue: maxCount,
              onTap: () => _showAnalyticsInfo(
                context,
                title: entry.key,
                description:
                    'You have opened ${entry.value} article(s) in this category.',
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _CategoryCountItem extends StatelessWidget {
  final String category;
  final int value;
  final int maxValue;
  final VoidCallback onTap;

  const _CategoryCountItem({
    required this.category,
    required this.value,
    required this.maxValue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final progress = maxValue <= 0 ? 0.0 : (value / maxValue).clamp(0.0, 1.0);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  category,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A2B48),
                  ),
                ),
                Text(
                  '$value',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A2B48),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: const Color(0xFFE2E8F0),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF1A2B48),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyAnalyticsCard extends StatelessWidget {
  final VoidCallback onStartBrowsing;

  const _EmptyAnalyticsCard({
    required this.onStartBrowsing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(
            Icons.analytics_outlined,
            size: 54,
            color: Color(0xFF1A2B48),
          ),
          const SizedBox(height: 14),
          const Text(
            'No analytics yet',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A2B48),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Start browsing articles to calculate your reading analytics.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onStartBrowsing,
              icon: const Icon(Icons.travel_explore),
              label: const Text('Start Browsing'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A2B48),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final _ScoreSlice slice;

  const _LegendItem({required this.slice});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: slice.color,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            slice.label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1A2B48),
            ),
          ),
        ),
        Text(
          '${slice.value.toStringAsFixed(1)}%',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A2B48),
          ),
        ),
      ],
    );
  }
}

class _ScoreSlice {
  final String label;
  final double value;
  final Color color;

  const _ScoreSlice({
    required this.label,
    required this.value,
    required this.color,
  });
}

class _DonutChartPainter extends CustomPainter {
  final List<_ScoreSlice> slices;

  const _DonutChartPainter({required this.slices});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 20.0;
    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);
    const fullCircle = 6.283185307179586;
    final normalized = slices
        .where((slice) => slice.value > 0)
        .toList(growable: false);

    if (normalized.isEmpty) {
      final fallbackPaint = Paint()
        ..color = const Color(0xFFE2E8F0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawArc(rect, -1.5708, fullCircle, false, fallbackPaint);
      return;
    }

    var startAngle = -1.5708;
    for (final slice in normalized) {
      final sweep = (slice.value / 100) * fullCircle;
      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.slices != slices;
}

List<_ScoreSlice> _buildSentimentSlices(Map<String, double> map) {
  return [
    _ScoreSlice(
      label: 'Optimistic',
      value: map['optimistic'] ?? 0,
      color: const Color(0xFF16A34A),
    ),
    _ScoreSlice(
      label: 'Neutral',
      value: map['neutral'] ?? 0,
      color: const Color(0xFF64748B),
    ),
    _ScoreSlice(
      label: 'Pessimistic',
      value: map['pessimistic'] ?? 0,
      color: const Color(0xFFDC2626),
    ),
  ];
}

List<_ScoreSlice> _buildPoliticalSlices(Map<String, double> map) {
  return [
    _ScoreSlice(
      label: 'Leftist',
      value: map['leftist'] ?? 0,
      color: const Color(0xFF2563EB),
    ),
    _ScoreSlice(
      label: 'Neutral',
      value: map['neutral'] ?? 0,
      color: const Color(0xFF64748B),
    ),
    _ScoreSlice(
      label: 'Rightist',
      value: map['rightist'] ?? 0,
      color: const Color(0xFFF97316),
    ),
  ];
}

Future<void> _showAnalyticsInfo(
  BuildContext context, {
  required String title,
  required String description,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: Text(description),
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
