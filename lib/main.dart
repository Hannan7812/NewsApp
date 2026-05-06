import 'dart:async';

import 'package:flutter/material.dart';
import 'package:newsapp/models/analytics_model.dart';
import 'package:newsapp/screens/auth_options_screen.dart';
import 'package:newsapp/screens/login_screen.dart';
import 'package:newsapp/screens/onboarding_screen.dart';
import 'package:newsapp/screens/signup_screen.dart';
import 'package:newsapp/screens/preferences_screen.dart';
import 'package:newsapp/screens/home_screen.dart';
import 'package:newsapp/screens/explore_screen.dart';
import 'package:newsapp/screens/article_detail_screen.dart';
import 'package:newsapp/screens/analytics_screen.dart';
import 'package:newsapp/screens/settings_screen.dart';
import 'package:newsapp/screens/splash_screen.dart';
import 'package:newsapp/widgets/bottom_navigation.dart';
import 'package:newsapp/services/auth_service.dart';
import 'package:newsapp/services/user_session_service.dart';
import 'package:newsapp/models/article.dart';
import 'package:newsapp/models/user_model.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _showSplash = true;

  void _handleSplashComplete() {
    setState(() {
      _showSplash = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'News App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A2B48),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Inter',
      ),
      home: _showSplash
          ? SplashScreen(onSplashComplete: _handleSplashComplete)
          : const AppShell(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  String _currentScreen = 'auth_options';
  Article? _selectedArticle;
  String _articleSourceScreen = 'home';
  final List<String> _selectedTopics = [];
  String? _currentUsername;
  bool _isEditingPreferences = false;

  Future<void> _handleLoginSuccess(String username) async {
    try {
      final hasPrefs = await AuthService.hasPreferencesSet(username);
      if (!mounted) return;

      if (hasPrefs) {
        final user = await AuthService.getUser(username);
        setState(() {
          _currentUsername = username;
          _currentScreen = 'home';
          _selectedTopics.clear();
          _selectedTopics.addAll(user?.profilePreferences.preferredNewsCategories ?? []);
        });
        UserSessionService.setUsername(username);
        UserSessionService.setPreferences(user?.profilePreferences);
        UserSessionService.setAnalytics(user?.analytics ?? const UserAnalytics());
      } else {
        setState(() {
          _currentUsername = username;
          _currentScreen = 'onboarding';
        });
        UserSessionService.setUsername(username);
        UserSessionService.setPreferences(null);
        UserSessionService.setAnalytics(const UserAnalytics());
      }
    } catch (e) {
      debugPrint('Error during login: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  Future<void> _handleStartReading(ProfilePreferences preferences) async {
    await AuthService.updateUserPreferences(
      _currentUsername ?? '',
      preferences,
    );

    if (!mounted) return;

    setState(() {
      _currentScreen = 'home';
      _selectedTopics.clear();
      _selectedTopics.addAll(preferences.preferredNewsCategories);
    });
    UserSessionService.setPreferences(preferences);
    UserSessionService.setAnalytics(
      UserSessionService.currentAnalytics ?? const UserAnalytics(),
    );
  }

  void _handleSignupSuccess(String username) {
    setState(() {
      _currentUsername = username;
      _currentScreen = 'onboarding';
    });
    UserSessionService.setUsername(username);
    UserSessionService.setPreferences(null);
    UserSessionService.setAnalytics(const UserAnalytics());
  }

  void _handlePreferencesSet(ProfilePreferences preferences) {
    setState(() {
      _currentScreen = 'home';
      _selectedTopics.clear();
      _selectedTopics.addAll(preferences.preferredNewsCategories);
      _isEditingPreferences = false;
    });
    UserSessionService.setPreferences(preferences);
  }

  void _handleArticleClick(Article article) {
    final sourceScreen = _currentScreen;
    final cached = UserSessionService.currentAnalytics ?? const UserAnalytics();
    final optimistic = cached.recordArticleClick(article);
    UserSessionService.setAnalytics(optimistic);

    unawaited(
      AuthService.recordArticleClick(article).then(UserSessionService.setAnalytics).catchError((error, stack) {
        debugPrint('Failed to persist analytics update: $error');
      }),
    );

    setState(() {
      _articleSourceScreen = sourceScreen;
      _selectedArticle = article;
      _currentScreen = 'article';
    });
  }

  void _handleBackFromArticle() {
    final nextScreen = _articleSourceScreen;
    setState(() {
      _currentScreen = nextScreen;
      _selectedArticle = null;
    });
  }

  void _handleNavigate(String screen) {
    setState(() {
      _currentScreen = screen;
      _selectedArticle = null;
    });
  }

  void _handleEditPreferences() {
    setState(() {
      _currentScreen = 'preferences';
      _isEditingPreferences = true;
    });
  }

  Future<void> _handleLogout() async {
    await AuthService.signOut();

    if (!mounted) return;
    setState(() {
      _currentScreen = 'auth_options';
      _currentUsername = null;
      _selectedTopics.clear();
      _isEditingPreferences = false;
    });
    UserSessionService.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: _buildScreen(),
          ),
          if (_currentScreen != 'auth_options' &&
              _currentScreen != 'login' &&
              _currentScreen != 'onboarding' &&
              _currentScreen != 'article' &&
              _currentScreen != 'signup' &&
              _currentScreen != 'preferences')
            BottomNavigation(
              currentScreen: _currentScreen,
              onNavigate: _handleNavigate,
            ),
        ],
      ),
    );
  }

  Widget _buildScreen() {
    switch (_currentScreen) {
      case 'auth_options':
        return AuthOptionsScreen(
          onLogin: () => setState(() => _currentScreen = 'login'),
          onSignup: () => setState(() => _currentScreen = 'signup'),
        );
      case 'login':
        return LoginScreen(
          onLoginSuccess: _handleLoginSuccess,
          onBackToOptions: () => setState(() => _currentScreen = 'auth_options'),
          onGoToSignup: () => setState(() => _currentScreen = 'signup'),
        );
      case 'onboarding':
        return OnboardingScreen(
          onStart: _handleStartReading,
          onSignup: () => setState(() => _currentScreen = 'signup'),
        );
      case 'signup':
        return SignupScreen(
          onSignupSuccess: _handleSignupSuccess,
          onBackToOptions: () => setState(() => _currentScreen = 'auth_options'),
          onGoToLogin: () => setState(() => _currentScreen = 'login'),
        );
      case 'preferences':
        return PreferencesScreen(
          username: _currentUsername ?? '',
          onPreferencesSet: _handlePreferencesSet,
          isFirstTime: !_isEditingPreferences,
          onBack: _isEditingPreferences
              ? () => setState(() => _currentScreen = 'settings')
              : null,
        );
      case 'home':
        return HomeScreen(
          onArticleClick: _handleArticleClick,
          onOpenSettings: () => _handleNavigate('settings'),
        );
      case 'article':
        return ArticleDetailScreen(
          onBack: _handleBackFromArticle,
          article: _selectedArticle,
        );
      case 'explore':
        return ExploreScreen(
          onArticleClick: _handleArticleClick,
          onOpenSettings: () => _handleNavigate('settings'),
        );
      case 'analytics':
        return AnalyticsScreen(
          onStartBrowsing: () => _handleNavigate('home'),
        );
      case 'settings':
        return SettingsScreen(
          onEditPreferences: _currentUsername != null
              ? _handleEditPreferences
              : null,
          onLogout: _currentUsername != null ? _handleLogout : null,
        );
      default:
        return AuthOptionsScreen(
          onLogin: () => setState(() => _currentScreen = 'login'),
          onSignup: () => setState(() => _currentScreen = 'signup'),
        );
    }
  }
}

