import 'package:flutter/material.dart';
import 'package:newsapp/data/dummy_data.dart';
import 'package:newsapp/models/user_model.dart';

class OnboardingScreen extends StatefulWidget {
  final Future<void> Function(ProfilePreferences) onStart;
  final Function()? onSignup;

  const OnboardingScreen({super.key, required this.onStart, this.onSignup});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final List<String> _selectedTopics = [];
  bool _viewPoliticalLeaningInsight = true;
  bool _viewSentimentInsight = true;
  bool _viewSummaryInsight = true;
  String _politicalLeanPreference = 'No Preference';
  String _sentimentPreference = 'No Preference';
  bool _isLoading = false;

  void _toggleTopic(String topic) {
    if (_isLoading) return;

    setState(() {
      if (_selectedTopics.contains(topic)) {
        _selectedTopics.remove(topic);
      } else {
        _selectedTopics.add(topic);
      }
    });
  }

  Future<void> _handleStartReading() async {
    if (_selectedTopics.isEmpty || _isLoading) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final preferences = ProfilePreferences(
        preferredNewsCategories: List<String>.from(_selectedTopics),
        viewPoliticalLeaningInsight: _viewPoliticalLeaningInsight,
        viewSentimentInsight: _viewSentimentInsight,
        viewSummaryInsight: _viewSummaryInsight,
        politicalLeanPreference: _politicalLeanPreference,
        sentimentPreference: _sentimentPreference,
      );

      await widget.onStart(preferences);
    } catch (e) {
      if (!mounted) return;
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
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 48),
                // Header Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF1A2B48), Color(0xFF3B5998)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1A2B48).withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 32),
                // Title
                const Text(
                  'See the Full Picture',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A2B48),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 16),
                // Subtitle
                const Text(
                  'Break free from your filter bubble. Compare perspectives across the political spectrum.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF64748B),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 48),
                // Personalization Section
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Personalize Your Feed',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A2B48),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Select topics you care about',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Topic Chips Grid
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.3,
                        ),
                        itemCount: topics.length,
                        itemBuilder: (context, index) {
                          final topic = topics[index];
                          final isSelected = _selectedTopics.contains(topic);

                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => _toggleTopic(topic),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: isSelected
                                      ? const Color(0xFF1A2B48)
                                      : Colors.white,
                                  border: isSelected
                                      ? null
                                      : Border.all(
                                          color: const Color(0xFFE2E8F0),
                                          width: 2,
                                        ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: const Color(0xFF1A2B48)
                                                .withValues(alpha: 0.2),
                                            blurRadius: 8,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    topic,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF64748B),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                // const SizedBox(height: 48),
                // Align(
                //   alignment: Alignment.centerLeft,
                //   child: Column(
                //     crossAxisAlignment: CrossAxisAlignment.start,
                //     children: [
                //       const Text(
                //         'Insights Display Options',
                //         style: TextStyle(
                //           fontSize: 18,
                //           fontWeight: FontWeight.w600,
                //           color: Color(0xFF1A2B48),
                //         ),
                //       ),
                //       const SizedBox(height: 16),
                //       CheckboxListTile(
                //         contentPadding: EdgeInsets.zero,
                //         title: const Text('Show Political Leaning Insights'),
                //         value: _viewPoliticalLeaningInsight,
                //         onChanged: (value) {
                //           setState(
                //             () => _viewPoliticalLeaningInsight = value ?? true,
                //           );
                //         },
                //       ),
                //       CheckboxListTile(
                //         contentPadding: EdgeInsets.zero,
                //         title: const Text('Show Sentiment Insights'),
                //         value: _viewSentimentInsight,
                //         onChanged: (value) {
                //           setState(
                //             () => _viewSentimentInsight = value ?? true,
                //           );
                //         },
                //       ),
                //       CheckboxListTile(
                //         contentPadding: EdgeInsets.zero,
                //         title: const Text('Show Article Summaries'),
                //         value: _viewSummaryInsight,
                //         onChanged: (value) {
                //           setState(
                //             () => _viewSummaryInsight = value ?? true,
                //           );
                //         },
                //       ),
                //     ],
                //   ),
                // ),
                // const SizedBox(height: 32),
                // Align(
                //   alignment: Alignment.centerLeft,
                //   child: Column(
                //     crossAxisAlignment: CrossAxisAlignment.start,
                //     children: [
                //       const Text(
                //         'Preferred Political Leaning',
                //         style: TextStyle(
                //           fontSize: 18,
                //           fontWeight: FontWeight.w600,
                //           color: Color(0xFF1A2B48),
                //         ),
                //       ),
                //       const SizedBox(height: 12),
                //       Wrap(
                //         spacing: 8,
                //         children: ['Left', 'Neutral', 'Right', 'No Preference']
                //             .map((lean) {
                //           final isSelected = _politicalLeanPreference == lean;
                //           return FilterChip(
                //             label: Text(lean),
                //             selected: isSelected,
                //             onSelected: (_) {
                //               setState(() => _politicalLeanPreference = lean);
                //             },
                //             selectedColor: const Color(0xFF1A2B48),
                //             labelStyle: TextStyle(
                //               color:
                //                   isSelected ? Colors.white : Colors.black,
                //             ),
                //           );
                //         }).toList(),
                //       ),
                //     ],
                //   ),
                // ),
                // const SizedBox(height: 32),
                // Align(
                //   alignment: Alignment.centerLeft,
                //   child: Column(
                //     crossAxisAlignment: CrossAxisAlignment.start,
                //     children: [
                //       const Text(
                //         'Preferred Sentiment',
                //         style: TextStyle(
                //           fontSize: 18,
                //           fontWeight: FontWeight.w600,
                //           color: Color(0xFF1A2B48),
                //         ),
                //       ),
                //       const SizedBox(height: 12),
                //       Wrap(
                //         spacing: 8,
                //         children: [
                //           'Optimistic',
                //           'Neutral',
                //           'Pessimistic',
                //           'No Preference',
                //         ].map((sentiment) {
                //           final isSelected = _sentimentPreference == sentiment;
                //           return FilterChip(
                //             label: Text(sentiment),
                //             selected: isSelected,
                //             onSelected: (_) {
                //               setState(() => _sentimentPreference = sentiment);
                //             },
                //             selectedColor: const Color(0xFF1A2B48),
                //             labelStyle: TextStyle(
                //               color:
                //                   isSelected ? Colors.white : Colors.black,
                //             ),
                //           );
                //         }).toList(),
                //       ),
                //     ],
                //   ),
                // ),
                const SizedBox(height: 48),
                // CTA Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _selectedTopics.isEmpty || _isLoading
                          ? null
                          : _handleStartReading,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: _selectedTopics.isEmpty || _isLoading
                              ? const Color(0xFFE2E8F0)
                              : const Color(0xFF1A2B48),
                          boxShadow: _selectedTopics.isEmpty || _isLoading
                              ? null
                              : [
                                  BoxShadow(
                                    color: const Color(0xFF1A2B48)
                                        .withValues(alpha: 0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Center(
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Start Reading',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: _selectedTopics.isEmpty
                                        ? const Color(0xFFCBD5E1)
                                        : Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
