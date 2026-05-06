import 'package:flutter/material.dart';
import 'package:newsapp/services/auth_service.dart';
import 'package:newsapp/services/user_session_service.dart';
import 'package:newsapp/models/user_model.dart';
import 'package:newsapp/data/dummy_data.dart';

class PreferencesScreen extends StatefulWidget {
  final String username;
  final Function(ProfilePreferences) onPreferencesSet;
  final bool isFirstTime;
  final VoidCallback? onBack;

  const PreferencesScreen({
    super.key,
    required this.username,
    required this.onPreferencesSet,
    this.isFirstTime = true,
    this.onBack,
  });

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  late List<String> _selectedCategories;
  late bool _viewPoliticalLeaningInsight;
  late bool _viewSentimentInsight;
  late bool _viewSummaryInsight;
  late String _politicalLeanPreference;
  late String _sentimentPreference;
  bool _isLoading = false;
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    _loadUserPreferences();
  }

  Future<void> _loadUserPreferences() async {
    final cachedPreferences = UserSessionService.currentPreferences;
    if (cachedPreferences != null) {
      setState(() {
        _selectedCategories =
            List<String>.from(cachedPreferences.preferredNewsCategories);
        _viewPoliticalLeaningInsight =
            cachedPreferences.viewPoliticalLeaningInsight;
        _viewSentimentInsight = cachedPreferences.viewSentimentInsight;
        _viewSummaryInsight = cachedPreferences.viewSummaryInsight;
        _politicalLeanPreference = cachedPreferences.politicalLeanPreference;
        _sentimentPreference = cachedPreferences.sentimentPreference;
        _isInitializing = false;
      });
      return;
    }

    try {
      final user = await AuthService.getUser(widget.username);
      if (user != null) {
        UserSessionService.setPreferences(user.profilePreferences);
        setState(() {
          _selectedCategories = List<String>.from(user.profilePreferences.preferredNewsCategories);
          _viewPoliticalLeaningInsight = user.profilePreferences.viewPoliticalLeaningInsight;
          _viewSentimentInsight = user.profilePreferences.viewSentimentInsight;
          _viewSummaryInsight = user.profilePreferences.viewSummaryInsight;
          _politicalLeanPreference = user.profilePreferences.politicalLeanPreference;
          _sentimentPreference = user.profilePreferences.sentimentPreference;
          _isInitializing = false;
        });
      } else {
        setState(() {
          _selectedCategories = [];
          _viewPoliticalLeaningInsight = true;
          _viewSentimentInsight = true;
          _viewSummaryInsight = true;
          _politicalLeanPreference = 'No Preference';
          _sentimentPreference = 'No Preference';
          _isInitializing = false;
        });
      }
    } catch (e) {
      print('Error loading preferences: $e');
      setState(() {
        _isInitializing = false;
      });
    }
  }

  void _toggleCategory(String category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
    });
  }

  Future<void> _handleContinue() async {
    if (_selectedCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one category')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final updatedPreferences = ProfilePreferences(
        preferredNewsCategories: _selectedCategories,
        viewPoliticalLeaningInsight: _viewPoliticalLeaningInsight,
        viewSentimentInsight: _viewSentimentInsight,
        viewSummaryInsight: _viewSummaryInsight,
        politicalLeanPreference: _politicalLeanPreference,
        sentimentPreference: _sentimentPreference,
      );

      await AuthService.updateUserPreferences(widget.username, updatedPreferences);
      UserSessionService.setPreferences(updatedPreferences);
      widget.onPreferencesSet(updatedPreferences);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving preferences: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && widget.onBack != null) {
          widget.onBack!();
        }
      },
      child: Scaffold(
      appBar: AppBar(
        title: const Text('Preferences'),
        automaticallyImplyLeading: false,
        leading: widget.onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: widget.onBack,
              )
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // News Categories Section
            const Text(
              'News Categories',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Select the news categories you\'re interested in:',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: topics.map((category) {
                final isSelected = _selectedCategories.contains(category);
                return GestureDetector(
                  onTap: () => _toggleCategory(category),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF1A2B48) : Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        category,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // // Insights Display Options
            // const Text(
            //   'Insights Display Options',
            //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            // ),
            // const SizedBox(height: 16),
            // CheckboxListTile(
            //   title: const Text('Show Political Leaning Insights'),
            //   value: _viewPoliticalLeaningInsight,
            //   onChanged: (value) {
            //     setState(() => _viewPoliticalLeaningInsight = value ?? true);
            //   },
            // ),
            // CheckboxListTile(
            //   title: const Text('Show Sentiment Insights'),
            //   value: _viewSentimentInsight,
            //   onChanged: (value) {
            //     setState(() => _viewSentimentInsight = value ?? true);
            //   },
            // ),
            // CheckboxListTile(
            //   title: const Text('Show Article Summaries'),
            //   value: _viewSummaryInsight,
            //   onChanged: (value) {
            //     setState(() => _viewSummaryInsight = value ?? true);
            //   },
            // ),
            // const SizedBox(height: 32),

            // // Political Lean Preference
            // const Text(
            //   'Preferred Political Leaning',
            //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            // ),
            // const SizedBox(height: 12),
            // const Text(
            //   'Choose which political perspectives you prefer to see:',
            //   style: TextStyle(fontSize: 14, color: Colors.grey),
            // ),
            // const SizedBox(height: 16),
            // Wrap(
            //   spacing: 8,
            //   children: ['Left', 'Neutral', 'Right', 'No Preference'].map((lean) {
            //     final isSelected = _politicalLeanPreference == lean;
            //     return FilterChip(
            //       label: Text(lean),
            //       selected: isSelected,
            //       onSelected: (selected) {
            //         setState(() => _politicalLeanPreference = lean);
            //       },
            //       selectedColor: const Color(0xFF1A2B48),
            //       labelStyle: TextStyle(
            //         color: isSelected ? Colors.white : Colors.black,
            //       ),
            //     );
            //   }).toList(),
            // ),
            // const SizedBox(height: 32),

            // // Sentiment Preference
            // const Text(
            //   'Preferred Sentiment',
            //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            // ),
            // const SizedBox(height: 12),
            // const Text(
            //   'Choose which tone you prefer in articles:',
            //   style: TextStyle(fontSize: 14, color: Colors.grey),
            // ),
            // const SizedBox(height: 16),
            // Wrap(
            //   spacing: 8,
            //   children: ['Optimistic', 'Neutral', 'Pessimistic', 'No Preference'].map((sentiment) {
            //     final isSelected = _sentimentPreference == sentiment;
            //     return FilterChip(
            //       label: Text(sentiment),
            //       selected: isSelected,
            //       onSelected: (selected) {
            //         setState(() => _sentimentPreference = sentiment);
            //       },
            //       selectedColor: const Color(0xFF1A2B48),
            //       labelStyle: TextStyle(
            //         color: isSelected ? Colors.white : Colors.black,
            //       ),
            //     );
            //   }).toList(),
            // ),
            // const SizedBox(height: 32),

            // Continue Button
            if (_isInitializing)
              const Center(
                child: CircularProgressIndicator(),
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleContinue,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          widget.isFirstTime ? 'Continue to News' : 'Save Preferences',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      ),
    );
  }
}
