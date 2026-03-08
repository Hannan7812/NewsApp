import 'package:flutter/material.dart';
import 'package:newsapp/screens/auth_options_screen.dart';
import 'package:newsapp/screens/login_screen.dart';
import 'package:newsapp/screens/onboarding_screen.dart';
import 'package:newsapp/screens/signup_screen.dart';
import 'package:newsapp/screens/preferences_screen.dart';
import 'package:newsapp/screens/home_screen.dart';
import 'package:newsapp/screens/article_detail_screen.dart';
import 'package:newsapp/screens/analytics_screen.dart';
import 'package:newsapp/screens/settings_screen.dart';
import 'package:newsapp/widgets/bottom_navigation.dart';
import 'package:newsapp/services/auth_service.dart';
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

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ground News',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A2B48),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Inter',
      ),
      home: const AppShell(),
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
  String? _selectedArticleId;
  List<String> _selectedTopics = [];
  String? _currentUsername;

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
      } else {
        setState(() {
          _currentUsername = username;
          _currentScreen = 'preferences';
        });
      }
    } catch (e) {
      print('Error during login: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  void _handleStartReading(List<String> topics) {
    setState(() {
      _currentScreen = 'home';
      _selectedTopics.clear();
      _selectedTopics.addAll(topics);
    });
  }

  void _handleSignupSuccess(String username) {
    setState(() {
      _currentUsername = username;
      _currentScreen = 'preferences';
    });
  }

  void _handlePreferencesSet(ProfilePreferences preferences) {
    setState(() {
      _currentScreen = 'home';
      _selectedTopics.clear();
      _selectedTopics.addAll(preferences.preferredNewsCategories);
    });
  }

  void _handleArticleClick(String articleId) {
    setState(() {
      _selectedArticleId = articleId;
      _currentScreen = 'article';
    });
  }

  void _handleBackToHome() {
    setState(() {
      _currentScreen = 'home';
      _selectedArticleId = null;
    });
  }

  void _handleNavigate(String screen) {
    setState(() {
      _currentScreen = screen;
      _selectedArticleId = null;
    });
  }

  void _handleEditPreferences() {
    setState(() {
      _currentScreen = 'preferences';
    });
  }

  void _handleLogout() {
    setState(() {
      _currentScreen = 'auth_options';
      _currentUsername = null;
      _selectedTopics.clear();
    });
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
        );
      case 'onboarding':
        return OnboardingScreen(
          onStart: _handleStartReading,
          onSignup: () => setState(() => _currentScreen = 'signup'),
        );
      case 'signup':
        return SignupScreen(onSignupSuccess: _handleSignupSuccess);
      case 'preferences':
        return PreferencesScreen(
          username: _currentUsername ?? '',
          onPreferencesSet: _handlePreferencesSet,
          isFirstTime: true, // Set to true by default since we're in preferences screen
        );
      case 'home':
        return HomeScreen(onArticleClick: _handleArticleClick);
      case 'article':
        return ArticleDetailScreen(
          onBack: _handleBackToHome,
          articleId: _selectedArticleId,
        );
      case 'explore':
        return HomeScreen(onArticleClick: _handleArticleClick);
      case 'analytics':
        return const AnalyticsScreen();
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

