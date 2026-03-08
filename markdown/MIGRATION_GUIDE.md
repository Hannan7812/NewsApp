# Migration & Integration Notes

## For Future Backend Implementation

### Current State
- ✅ All data models defined and aligned with spec
- ✅ All screens implemented with demo data
- ✅ Auth service with in-memory storage
- ✅ Ready for backend integration

---

## Firebase Firestore Integration Guide

### Step 1: Setup Firestore Collections

**Create `users` collection:**
```
users/
├── {userId}
│   ├── userId: string
│   ├── username: string
│   ├── email: string
│   ├── passwordHash: string
│   ├── profilePreferences: object
│   │   ├── preferredNewsCategories: array
│   │   ├── viewPoliticalLeaningInsight: boolean
│   │   ├── viewSentimentInsight: boolean
│   │   ├── viewSummaryInsight: boolean
│   │   ├── politicalLeanPreference: string
│   │   └── sentimentPreference: string
│   └── preferencesSet: boolean
```

**Create `articles` collection:**
```
articles/
├── {articleId}
│   ├── id: string
│   ├── headline: string
│   ├── content: string
│   ├── imageUrl: string
│   ├── publicationDate: string
│   ├── author: string
│   ├── source: string
│   ├── insights: object
│   │   ├── politicalLeaning: string
│   │   ├── sentiment: string
│   │   ├── keyNamedEntities: array
│   │   ├── summary: string
│   │   └── outletHistory: string
│   └── spectrum: object (for bias distribution)
```

### Step 2: Update AuthService

Replace in-memory storage:
```dart
// OLD:
static final Map<String, User> _users = {...}

// NEW:
import 'package:cloud_firestore/cloud_firestore.dart';

final _firestore = FirebaseFirestore.instance;

static Future<bool> validateCredentials(String username, String password) async {
  final doc = await _firestore
    .collection('users')
    .where('username', isEqualTo: username)
    .limit(1)
    .get();
  
  if (doc.docs.isEmpty) return false;
  
  // Use password hashing library (crypto package)
  return bcrypt.checkpw(password, doc.docs[0]['passwordHash']);
}

static Future<void> createUser(String username, String password, String email) async {
  final userId = _firestore.collection('users').doc().id;
  
  await _firestore.collection('users').doc(userId).set({
    'userId': userId,
    'username': username,
    'email': email,
    'passwordHash': bcrypt.hashpw(password, bcrypt.gensalt()),
    'profilePreferences': {
      'preferredNewsCategories': [],
      'viewPoliticalLeaningInsight': true,
      'viewSentimentInsight': true,
      'viewSummaryInsight': true,
      'politicalLeanPreference': 'No Preference',
      'sentimentPreference': 'No Preference',
    },
    'preferencesSet': false,
  });
}

static Future<User?> getUser(String username) async {
  final doc = await _firestore
    .collection('users')
    .where('username', isEqualTo: username)
    .limit(1)
    .get();
  
  if (doc.docs.isEmpty) return null;
  
  final data = doc.docs[0].data();
  return User.fromMap(data);
}
```

### Step 3: Add Dependencies

Add to `pubspec.yaml`:
```yaml
dependencies:
  cloud_firestore: ^4.15.0
  firebase_auth: ^4.15.0
  crypto: ^3.0.3
  bcrypt: ^1.1.3
```

### Step 4: Update Models for Serialization

Add to `User` class:
```dart
factory User.fromMap(Map<String, dynamic> data) {
  return User(
    userId: data['userId'],
    username: data['username'],
    email: data['email'],
    passwordHash: data['passwordHash'],
    profilePreferences: ProfilePreferences.fromMap(
      data['profilePreferences']
    ),
    preferencesSet: data['preferencesSet'],
  );
}

Map<String, dynamic> toMap() {
  return {
    'userId': userId,
    'username': username,
    'email': email,
    'passwordHash': passwordHash,
    'profilePreferences': profilePreferences.toMap(),
    'preferencesSet': preferencesSet,
  };
}
```

### Step 5: Update Screens for Async Operations

Convert screens to async:
```dart
// In LoginScreen
void _handleLogin() async {
  try {
    bool valid = await AuthService.validateCredentials(username, password);
    if (valid) {
      final user = await AuthService.getUser(username);
      widget.onLoginSuccess(user!.username);
    }
  } catch (e) {
    setState(() => _errorMessage = e.toString());
  }
}
```

---

## News API Integration

### Step 1: Choose News API

Options:
- **NewsAPI.org** - Free tier available
- **New York Times API** - Comprehensive
- **Guardian API** - Quality articles
- **MediaStack** - Multi-source

### Step 2: Create Service

```dart
// lib/services/news_service.dart
class NewsService {
  static const String API_KEY = 'your_api_key';
  static const String BASE_URL = 'https://newsapi.org/v2';
  
  static Future<List<Article>> getArticles({
    required List<String> categories,
    int pageSize = 10,
  }) async {
    final response = await http.get(
      Uri.parse(
        '$BASE_URL/everything'
        '?q=${categories.join(" OR ")}'
        '&sortBy=publishedAt'
        '&pageSize=$pageSize'
        '&apiKey=$API_KEY'
      ),
    );
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['articles'] as List)
        .map((article) => Article.fromJson(article))
        .toList();
    } else {
      throw Exception('Failed to load articles');
    }
  }
}
```

### Step 3: Add HTTP Client

```yaml
dependencies:
  http: ^1.1.0
  dio: ^5.3.0  # Alternative
```

---

## Article Insights Generation

### Option 1: Third-Party AI Service

**Hugging Face API:**
```dart
class InsightsService {
  static Future<ArticleInsights> generateInsights(Article article) async {
    // Call Hugging Face API for sentiment analysis
    // Call another service for political bias detection
    // Combine results into ArticleInsights
  }
}
```

**Azure Content Moderation:**
```dart
// Use Azure Cognitive Services for sentiment/bias analysis
```

### Option 2: ML Kit (On-device)

```dart
// lib/services/ml_service.dart
import 'package:google_ml_kit/google_ml_kit.dart';

class MLService {
  static final _nlLanguageIdentifier = NlLanguageIdentifier();
  static final _entityExtractor = EntityExtractor();
  
  static Future<ArticleInsights> generateInsights(Article article) async {
    // Extract entities
    final entities = await _entityExtractor.extractEntities(article.content);
    
    // Implement custom sentiment analysis
    final sentiment = _analyzeSentiment(article.content);
    
    // Implement custom bias detection
    final leaning = _detectPoliticalLeaning(article.content);
    
    return ArticleInsights(
      politicalLeaning: leaning,
      sentiment: sentiment,
      keyNamedEntities: entities,
      summary: _generateSummary(article.content),
      outletHistory: _getOutletHistory(article.source),
    );
  }
}
```

### Option 3: Backend Service

Create your own NLP service to:
- Classify political leaning
- Analyze sentiment
- Extract named entities
- Generate summaries
- Track outlet bias history

---

## Performance Optimization

### Caching Strategy

```dart
// lib/services/cache_service.dart
class CacheService {
  static final _articleCache = <String, List<Article>>{};
  static final _userCache = <String, User>{};
  
  static const _cacheExpiry = Duration(hours: 1);
  static final _cacheTimestamps = <String, DateTime>{};
  
  static List<Article>? getCachedArticles(String query) {
    final cached = _articleCache[query];
    final timestamp = _cacheTimestamps[query];
    
    if (cached != null && 
        timestamp != null && 
        DateTime.now().difference(timestamp) < _cacheExpiry) {
      return cached;
    }
    return null;
  }
}
```

### Image Caching

```dart
// Use cached_network_image package
Image.network(
  article.imageUrl,
  cacheManager: CacheManager.instance,
  fit: BoxFit.cover,
);
```

### Add to pubspec.yaml

```yaml
dependencies:
  cached_network_image: ^3.2.3
  hive: ^2.2.3
  hive_flutter: ^1.1.0
```

---

## Real-Time Updates

### Firebase Real-Time Listeners

```dart
// lib/services/realtime_service.dart
class RealtimeService {
  static Stream<List<Article>> watchArticles(List<String> categories) {
    return FirebaseFirestore.instance
      .collection('articles')
      .where('category', whereIn: categories)
      .orderBy('publicationDate', descending: true)
      .limit(50)
      .snapshots()
      .map((snapshot) => snapshot.docs
        .map((doc) => Article.fromMap(doc.data()))
        .toList());
  }
  
  static Stream<User> watchUser(String userId) {
    return FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .snapshots()
      .map((doc) => User.fromMap(doc.data()!));
  }
}
```

### Update Screens

```dart
// Use StreamBuilder
StreamBuilder<List<Article>>(
  stream: RealtimeService.watchArticles(_selectedTopics),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      return ArticleList(articles: snapshot.data!);
    }
    return LoadingWidget();
  },
)
```

---

## Analytics & Monitoring

### Firebase Analytics

```dart
import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static final _analytics = FirebaseAnalytics.instance;
  
  static Future<void> logLogin(String username) async {
    await _analytics.logLogin(
      loginMethod: 'username_password',
    );
  }
  
  static Future<void> logArticleView(String articleId) async {
    await _analytics.logViewItem(
      items: [AnalyticsEventItem(itemId: articleId)],
    );
  }
  
  static Future<void> logPreferencesUpdated() async {
    await _analytics.logEvent(
      name: 'preferences_updated',
    );
  }
}
```

### Crash Reporting

```yaml
dependencies:
  firebase_crashlytics: ^3.4.0

# Add to main.dart
await Firebase.initializeApp();
await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
```

---

## Testing Enhancements

### Unit Tests

```dart
// test/services/auth_service_test.dart
void main() {
  test('validateCredentials returns true for valid credentials', () async {
    expect(
      await AuthService.validateCredentials('demo', 'password123'),
      true,
    );
  });
  
  test('createUser creates new user', () async {
    await AuthService.createUser('test', 'pass123', 'test@example.com');
    expect(AuthService.userExists('test'), true);
  });
}
```

### Widget Tests

```dart
// test/screens/login_screen_test.dart
void main() {
  testWidgets('LoginScreen renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Login'), findsOneWidget);
  });
}
```

---

## Deployment Checklist

- [ ] Update all API keys in environment variables
- [ ] Test on iOS and Android
- [ ] Run full test suite
- [ ] Performance optimization
- [ ] Security audit
- [ ] Privacy policy prepared
- [ ] Terms of service ready
- [ ] App signing certificates ready
- [ ] Store listings prepared
- [ ] Analytics configured
- [ ] Crash reporting enabled
- [ ] Rate limiting configured
- [ ] Database backups setup
- [ ] Security rules finalized

---

## Document Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | Feb 3, 2026 | Initial completion |

---

For questions or updates needed, refer to QUICK_REFERENCE.md and IMPLEMENTATION_UPDATES.md
