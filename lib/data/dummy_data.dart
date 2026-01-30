import 'package:newsapp/models/article.dart';

const topics = [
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

final Article breakingNews = Article(
  id: 'breaking-1',
  headline: 'Contact Lost With Sriwijaya Air Boeing 737-500 After Take Off',
  summary:
      'An Indonesian passenger plane carrying 62 people lost contact with air traffic controllers shortly after takeoff from the nation\'s capital of Jakarta on Saturday, according to state transportation officials.',
  imageUrl:
      'https://images.unsplash.com/photo-1756744056006-38f5a2afe66d?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxib2VpbmclMjBhaXJwbGFuZSUyMGZseWluZyUyMHNreXxlbnwxfHx8fDE3Njk1ODQ5NTd8MA&ixlib=rb-4.1.0&q=80&w=1080',
  author: 'John Smith',
  timestamp: '10 Jan, 2020',
  thumbnail:
      'https://images.unsplash.com/photo-1756744056006-38f5a2afe66d?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxib2VpbmclMjBhaXJwbGFuZSUyMGZseWluZyUyMHNreXxlbnwxfHx8fDE3Njk1ODQ5NTd8MA&ixlib=rb-4.1.0&q=80&w=1080',
  biasDistribution: BiasDistribution(left: 45, center: 30, right: 25),
  spectrum: ArticleSpectrum(
    left: [
      ArticleSource(
        source: 'CNN',
        headline: 'Indonesian Plane Crash Highlights Safety Concerns',
      ),
      ArticleSource(
        source: 'MSNBC',
        headline: 'Families Demand Answers After Flight Disaster',
      ),
    ],
    center: [
      ArticleSource(
        source: 'Reuters',
        headline: 'Sriwijaya Air Flight 182 Loses Contact After Takeoff',
      ),
      ArticleSource(
        source: 'AP News',
        headline: 'Indonesian Authorities Launch Search Operation',
      ),
    ],
    right: [
      ArticleSource(
        source: 'Fox News',
        headline: 'Boeing 737 Goes Missing Over Indonesian Waters',
      ),
      ArticleSource(
        source: 'Wall Street Journal',
        headline: 'Aviation Industry Faces New Challenge',
      ),
    ],
  ),
);

final List<Article> newsItems = [
  Article(
    id: 'news-1',
    headline: 'Climate Activists Block Major Highway in Protest',
    summary:
        'Environmental activists staged a demonstration blocking a major highway during rush hour, calling for immediate action on climate change legislation.',
    imageUrl:
        'https://images.unsplash.com/photo-1627593561571-f4eab5818365?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxjbGltYXRlJTIwY2hhbmdlJTIwcHJvdGVzdHxlbnwxfHx8fDE3Njk0OTQ0Njh8MA&ixlib=rb-4.1.0&q=80&w=1080',
    author: 'Sarah Johnson',
    timestamp: '2 hours ago',
    thumbnail:
        'https://images.unsplash.com/photo-1627593561571-f4eab5818365?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxjbGltYXRlJTIwY2hhbmdlJTIwcHJvdGVzdHxlbnwxfHx8fDE3Njk0OTQ0Njh8MA&ixlib=rb-4.1.0&q=80&w=1080',
    badge: 'High Factuality',
    badgeType: 'success',
    spectrum: ArticleSpectrum(
      left: [
        ArticleSource(
          source: 'The Guardian',
          headline: 'Brave Activists Take Stand Against Climate Crisis',
        ),
        ArticleSource(
          source: 'HuffPost',
          headline: 'Climate Protesters Demand Immediate Action',
        ),
      ],
      center: [
        ArticleSource(
          source: 'BBC',
          headline: 'Highway Blocked by Climate Change Demonstrators',
        ),
        ArticleSource(
          source: 'NPR',
          headline: 'Environmental Group Stages Highway Protest',
        ),
      ],
      right: [
        ArticleSource(
          source: 'The Daily Wire',
          headline: 'Traffic Chaos as Activists Block Commuters',
        ),
        ArticleSource(
          source: 'New York Post',
          headline: 'Eco-Protesters Cause Major Highway Disruption',
        ),
      ],
    ),
  ),
  Article(
    id: 'news-2',
    headline: 'New AI Technology Revolutionizes Medical Diagnosis',
    summary:
        'A groundbreaking artificial intelligence system has demonstrated the ability to diagnose rare diseases faster and more accurately than human doctors.',
    imageUrl:
        'https://images.unsplash.com/photo-1568952433726-3896e3881c65?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHx0ZWNobm9sb2d5JTIwaW5ub3ZhdGlvbnxlbnwxfHx8fDE3Njk1ODM3NzF8MA&ixlib=rb-4.1.0&q=80&w=1080',
    author: 'Mike Chen',
    timestamp: '5 hours ago',
    thumbnail:
        'https://images.unsplash.com/photo-1568952433726-3896e3881c65?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHx0ZWNobm9sb2d5JTIwaW5ub3ZhdGlvbnxlbnwxfHx8fDE3Njk1ODM3NzF8MA&ixlib=rb-4.1.0&q=80&w=1080',
    badge: 'High Factuality',
    badgeType: 'success',
    spectrum: ArticleSpectrum(
      left: [
        ArticleSource(
          source: 'Wired',
          headline: 'AI Breakthrough Promises to Save Lives',
        ),
        ArticleSource(
          source: 'The Verge',
          headline: 'This AI System Could Change Medicine Forever',
        ),
      ],
      center: [
        ArticleSource(
          source: 'Nature',
          headline: 'New AI System Shows Promise in Medical Diagnosis',
        ),
        ArticleSource(
          source: 'Science Daily',
          headline: 'Artificial Intelligence Advances Healthcare',
        ),
      ],
      right: [
        ArticleSource(
          source: 'Tech Crunch',
          headline: 'AI Startup Makes Bold Claims About Medical Tech',
        ),
        ArticleSource(
          source: 'Information',
          headline: 'Medical Industry Braces for AI Disruption',
        ),
      ],
    ),
  ),
  Article(
    id: 'news-3',
    headline: 'Federal Reserve Announces Interest Rate Decision',
    summary:
        'The Federal Reserve released its latest interest rate decision, signaling potential economic implications for borrowers and investors across the nation.',
    imageUrl:
        'https://images.unsplash.com/photo-1496180470114-6ef490f3ff22?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxidXNpbmVzcyUyMG1lZXRpbmclMjBwcm9mZXNzaW9uYWx8ZW58MXx8fHwxNzY5NDgwNzc1fDA&ixlib=rb-4.1.0&q=80&w=1080',
    author: 'David Miller',
    timestamp: '7 hours ago',
    thumbnail:
        'https://images.unsplash.com/photo-1496180470114-6ef490f3ff22?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxidXNpbmVzcyUyMG1lZXRpbmclMjBwcm9mZXNzaW9uYWx8ZW58MXx8fHwxNzY5NDgwNzc1fDA&ixlib=rb-4.1.0&q=80&w=1080',
    badge: 'Mixed Reporting',
    badgeType: 'warning',
    spectrum: ArticleSpectrum(
      left: [
        ArticleSource(
          source: 'CNBC',
          headline: 'Fed Rate Hike Will Pressure Working Americans',
        ),
        ArticleSource(
          source: 'MarketWatch',
          headline: 'Rate Decision Sparks Market Volatility',
        ),
      ],
      center: [
        ArticleSource(
          source: 'Bloomberg',
          headline: 'Federal Reserve Holds Interest Rates Steady',
        ),
        ArticleSource(
          source: 'Reuters',
          headline: 'Fed Signals Cautious Monetary Policy',
        ),
      ],
      right: [
        ArticleSource(
          source: 'The Economist',
          headline: 'Fed\'s Conservative Approach Praised by Markets',
        ),
        ArticleSource(
          source: 'Wall Street Journal',
          headline: 'Interest Rate Decision Supports Economic Growth',
        ),
      ],
    ),
  ),
];
