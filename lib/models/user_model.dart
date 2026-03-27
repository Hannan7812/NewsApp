import 'package:newsapp/models/analytics_model.dart';

class User {
  final String userId;
  final String username;
  final String email;
  final String passwordHash;
  final ProfilePreferences profilePreferences;
  final UserAnalytics analytics;
  final bool preferencesSet;

  User({
    required this.userId,
    required this.username,
    required this.email,
    required this.passwordHash,
    required this.profilePreferences,
    this.analytics = const UserAnalytics(),
    this.preferencesSet = false,
  });

  User copyWith({
    String? userId,
    String? username,
    String? email,
    String? passwordHash,
    ProfilePreferences? profilePreferences,
    UserAnalytics? analytics,
    bool? preferencesSet,
  }) {
    return User(
      userId: userId ?? this.userId,
      username: username ?? this.username,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      profilePreferences: profilePreferences ?? this.profilePreferences,
      analytics: analytics ?? this.analytics,
      preferencesSet: preferencesSet ?? this.preferencesSet,
    );
  }
}

class ProfilePreferences {
  final List<String> preferredNewsCategories; // e.g., ["Technology", "Health", "Sports"]
  final bool viewPoliticalLeaningInsight;
  final bool viewSentimentInsight;
  final bool viewSummaryInsight;
  final String politicalLeanPreference; // "Left", "Neutral", "Right", "No Preference"
  final String sentimentPreference; // "Optimistic", "Neutral", "Pessimistic", "No Preference"

  ProfilePreferences({
    required this.preferredNewsCategories,
    this.viewPoliticalLeaningInsight = true,
    this.viewSentimentInsight = true,
    this.viewSummaryInsight = true,
    this.politicalLeanPreference = "No Preference",
    this.sentimentPreference = "No Preference",
  });

  ProfilePreferences copyWith({
    List<String>? preferredNewsCategories,
    bool? viewPoliticalLeaningInsight,
    bool? viewSentimentInsight,
    bool? viewSummaryInsight,
    String? politicalLeanPreference,
    String? sentimentPreference,
  }) {
    return ProfilePreferences(
      preferredNewsCategories: preferredNewsCategories ?? this.preferredNewsCategories,
      viewPoliticalLeaningInsight: viewPoliticalLeaningInsight ?? this.viewPoliticalLeaningInsight,
      viewSentimentInsight: viewSentimentInsight ?? this.viewSentimentInsight,
      viewSummaryInsight: viewSummaryInsight ?? this.viewSummaryInsight,
      politicalLeanPreference: politicalLeanPreference ?? this.politicalLeanPreference,
      sentimentPreference: sentimentPreference ?? this.sentimentPreference,
    );
  }
}

