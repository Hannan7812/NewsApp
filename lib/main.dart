import 'package:flutter/material.dart';
import 'package:newsapp/screens/onboarding_screen.dart';
import 'package:newsapp/screens/home_screen.dart';
import 'package:newsapp/screens/article_detail_screen.dart';
import 'package:newsapp/screens/analytics_screen.dart';
import 'package:newsapp/screens/settings_screen.dart';
import 'package:newsapp/widgets/bottom_navigation.dart';

void main() {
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
  String _currentScreen = 'onboarding';
  String? _selectedArticleId;
  final List<String> _selectedTopics = [];

  void _handleStartReading(List<String> topics) {
    setState(() {
      _currentScreen = 'home';
      _selectedTopics.addAll(topics);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: _buildScreen(),
          ),
          if (_currentScreen != 'onboarding' && _currentScreen != 'article')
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
      case 'onboarding':
        return OnboardingScreen(onStart: _handleStartReading);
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
        return const SettingsScreen();
      default:
        return OnboardingScreen(onStart: _handleStartReading);
    }
  }
}
