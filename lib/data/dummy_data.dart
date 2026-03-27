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
  source: 'Associated Press',
  title: 'Contact Lost With Sriwijaya Air Boeing 737-500 After Take Off',
  link: 'https://example.com/sriwijaya-air-737',
  imageUrl:
      'https://images.unsplash.com/photo-1756744056006-38f5a2afe66d?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=1080',
  summary:
      'An Indonesian passenger plane carrying 62 people lost contact with air traffic controllers shortly after takeoff from Jakarta.',
  body:
      'Search and rescue operations were launched immediately while authorities began an investigation into the incident.',
  categories: ['World News'],
  categorySource: 'fallback',
  rawTags: ['aviation', 'indonesia'],
  publishedAt: DateTime.parse('2020-01-10T12:00:00Z'),
  fetchedAt: DateTime.parse('2020-01-10T13:00:00Z'),
  politicalLean: 'neutral',
  sentiment: 'pessimistic',
  keyEntities: ['Sriwijaya Air', 'Boeing 737-500', 'Jakarta', 'Indonesia'],
  positiveKeywords: const [],
  negativeKeywords: ['lost contact', 'investigation'],
  leftistKeywords: const [],
  rightistKeywords: const [],
  sentimentScore: const {
    'optimistic': 12.0,
    'pessimistic': 76.0,
    'neutral': 12.0,
  },
  politicalLeanScore: const {
    'leftist': 33.33,
    'rightist': 33.33,
    'neutral': 33.34,
  },
);

final List<Article> newsItems = [
  Article(
    id: 'news-1',
    source: 'Environmental News Network',
    title: 'Climate Activists Block Major Highway in Protest',
    link: 'https://example.com/climate-highway-protest',
    imageUrl:
        'https://images.unsplash.com/photo-1627593561571-f4eab5818365?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=1080',
    summary: 'Environmental activists blocked a major highway during rush hour.',
    body:
        'The protest called for immediate climate action legislation and caused significant commuter delays.',
    categories: ['Environment'],
    categorySource: 'groq',
    rawTags: ['climate', 'protest'],
    publishedAt: DateTime.now().toUtc().subtract(const Duration(hours: 2)),
    fetchedAt: DateTime.now().toUtc().subtract(const Duration(hours: 1)),
    politicalLean: 'leftist',
    sentiment: 'optimistic',
    keyEntities: ['Climate Activists', 'Highway', 'Environmental Groups'],
    positiveKeywords: ['action', 'legislation'],
    negativeKeywords: ['delay'],
    leftistKeywords: ['climate action'],
    rightistKeywords: const [],
    sentimentScore: const {
      'optimistic': 70.0,
      'pessimistic': 10.0,
      'neutral': 20.0,
    },
    politicalLeanScore: const {
      'leftist': 74.0,
      'rightist': 8.0,
      'neutral': 18.0,
    },
  ),
  Article(
    id: 'news-2',
    source: 'Technology Today',
    title: 'New AI Technology Revolutionizes Medical Diagnosis',
    link: 'https://example.com/ai-medical-diagnosis',
    imageUrl:
        'https://images.unsplash.com/photo-1568952433726-3896e3881c65?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=1080',
    summary:
        'A new AI system diagnosed rare diseases faster than traditional review workflows.',
    body:
        'Researchers reported improved detection rates after training on large anonymized clinical datasets.',
    categories: ['Technology', 'Health'],
    categorySource: 'groq',
    rawTags: ['ai', 'healthcare'],
    publishedAt: DateTime.now().toUtc().subtract(const Duration(hours: 5)),
    fetchedAt: DateTime.now().toUtc().subtract(const Duration(hours: 4)),
    politicalLean: 'neutral',
    sentiment: 'optimistic',
    keyEntities: ['AI', 'Medical Diagnosis', 'Machine Learning'],
    positiveKeywords: ['improved', 'faster'],
    negativeKeywords: const [],
    leftistKeywords: const [],
    rightistKeywords: const [],
    sentimentScore: const {
      'optimistic': 81.0,
      'pessimistic': 5.0,
      'neutral': 14.0,
    },
    politicalLeanScore: const {
      'leftist': 16.0,
      'rightist': 14.0,
      'neutral': 70.0,
    },
  ),
  Article(
    id: 'news-3',
    source: 'Financial News Network',
    title: 'Federal Reserve Announces Interest Rate Decision',
    link: 'https://example.com/fed-interest-rate-decision',
    imageUrl:
        'https://images.unsplash.com/photo-1496180470114-6ef490f3ff22?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&q=80&w=1080',
    summary: 'Federal Reserve officials announced a new interest rate decision.',
    body:
        'Markets reacted cautiously as analysts assessed implications for inflation and lending.',
    categories: ['Business'],
    categorySource: 'groq',
    rawTags: ['economy', 'interest rate'],
    publishedAt: DateTime.now().toUtc().subtract(const Duration(hours: 7)),
    fetchedAt: DateTime.now().toUtc().subtract(const Duration(hours: 6)),
    politicalLean: 'neutral',
    sentiment: 'neutral',
    keyEntities: ['Federal Reserve', 'Interest Rate', 'Economy'],
    positiveKeywords: const [],
    negativeKeywords: const [],
    leftistKeywords: const [],
    rightistKeywords: const [],
    sentimentScore: const {
      'optimistic': 30.0,
      'pessimistic': 30.0,
      'neutral': 40.0,
    },
    politicalLeanScore: const {
      'leftist': 20.0,
      'rightist': 19.0,
      'neutral': 61.0,
    },
  ),
];
