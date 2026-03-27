import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:newsapp/models/analytics_model.dart';
import 'package:newsapp/models/article.dart';
import 'package:newsapp/models/user_model.dart';

class AuthService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final firebase_auth.FirebaseAuth _auth =
      firebase_auth.FirebaseAuth.instance;
  static const String _usersCollection = 'users';

  /// Sign in a user using Firebase Auth and return the app username.
  static Future<String> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final signedInUser = credential.user;
    if (signedInUser == null) {
      throw Exception('Unable to sign in user');
    }

    final userDoc =
        await _firestore.collection(_usersCollection).doc(signedInUser.uid).get();

    if (!userDoc.exists) {
      final fallbackUsername =
          signedInUser.displayName ?? email.split('@').first;
      final defaultPreferences = ProfilePreferences(
        preferredNewsCategories: [],
        viewPoliticalLeaningInsight: true,
        viewSentimentInsight: true,
        viewSummaryInsight: true,
        politicalLeanPreference: 'No Preference',
        sentimentPreference: 'No Preference',
      );

      await _firestore.collection(_usersCollection).doc(signedInUser.uid).set({
        'userId': signedInUser.uid,
        'username': fallbackUsername,
        'email': email,
        'passwordHash': '',
        'profilePreferences': _serializeProfilePreferences(defaultPreferences),
        'analytics': _serializeAnalytics(const UserAnalytics()),
        'preferencesSet': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return fallbackUsername;
    }

    final data = userDoc.data()!;
    return (data['username'] as String?) ??
        signedInUser.displayName ??
        email.split('@').first;
  }

  /// Create a new user in Firebase
  static Future<void> createUser(
    String username,
    String password,
    String email,
  ) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw Exception('Unable to create Firebase user');
      }

      try {
        await user.updateDisplayName(username);
        final userId = user.uid;

        // Create default preferences
        final defaultPreferences = ProfilePreferences(
          preferredNewsCategories: [],
          viewPoliticalLeaningInsight: true,
          viewSentimentInsight: true,
          viewSummaryInsight: true,
          politicalLeanPreference: 'No Preference',
          sentimentPreference: 'No Preference',
        );

        // Add user profile to Firestore
        await _firestore.collection(_usersCollection).doc(userId).set({
          'userId': userId,
          'username': username,
          'email': email,
          'passwordHash': '',
          'profilePreferences': _serializeProfilePreferences(defaultPreferences),
          'analytics': _serializeAnalytics(const UserAnalytics()),
          'preferencesSet': false,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } catch (e, s) {
        debugPrint('createUser post-auth setup failed: $e');
        debugPrint('$s');

        // Avoid leaving an orphaned auth account when profile creation fails.
        try {
          await user.delete();
        } catch (_) {}

        rethrow;
      }
    } on firebase_auth.FirebaseAuthException {
      rethrow;
    } catch (e, s) {
      debugPrint('Error creating user: $e');
      debugPrint('$s');
      rethrow;
    }
  }

  /// Check if a user exists in Firebase
  static Future<bool> userExists(String username) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        return false;
      }

      final userDoc =
          await _firestore.collection(_usersCollection).doc(currentUser.uid).get();
      final docUsername = userDoc.data()?['username'] as String?;
      return docUsername == username;
    } catch (e) {
      debugPrint('Error checking user existence: $e');
      return false;
    }
  }

  /// Get a user by username from Firebase
  static Future<User?> getUser(String username) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        return null;
      }

      final userDoc =
          await _firestore.collection(_usersCollection).doc(currentUser.uid).get();

      if (!userDoc.exists) {
        return null;
      }

      return _documentToUser(userDoc);
    } catch (e) {
      debugPrint('Error getting user: $e');
      return null;
    }
  }

  /// Update user preferences in Firebase
  static Future<void> updateUserPreferences(
    String username,
    ProfilePreferences preferences,
  ) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('No authenticated user');
      }

      await _firestore.collection(_usersCollection).doc(currentUser.uid).update({
        'profilePreferences': _serializeProfilePreferences(preferences),
        'preferencesSet': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error updating user preferences: $e');
      rethrow;
    }
  }

  /// Check if user has set preferences
  static Future<bool> hasPreferencesSet(String username) async {
    try {
      final user = await getUser(username);
      return user?.preferencesSet ?? false;
    } catch (e) {
      debugPrint('Error checking preferences: $e');
      return false;
    }
  }

  static Future<void> signOut() async {
    await _auth.signOut();
  }

  static Future<void> updatePreferredCategories(List<String> categories) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated user');
    }

    final userDocRef = _firestore.collection(_usersCollection).doc(currentUser.uid);
    final userDoc = await userDocRef.get();
    if (!userDoc.exists) {
      throw Exception('User profile not found');
    }

    final data = userDoc.data() ?? {};
    final existingPreferences = _deserializeProfilePreferences(
      Map<String, dynamic>.from(data['profilePreferences'] ?? {}),
    );

    final updatedPreferences = existingPreferences.copyWith(
      preferredNewsCategories: categories,
    );

    await userDocRef.update({
      'profilePreferences': _serializeProfilePreferences(updatedPreferences),
      'preferencesSet': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<UserAnalytics> recordArticleClick(Article article) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated user');
    }

    final userDocRef = _firestore.collection(_usersCollection).doc(currentUser.uid);
    final userDoc = await userDocRef.get();
    if (!userDoc.exists) {
      throw Exception('User profile not found');
    }

    final data = userDoc.data() ?? {};
    final existingAnalytics = _deserializeAnalytics(
      Map<String, dynamic>.from(data['analytics'] ?? {}),
    );
    final updatedAnalytics = existingAnalytics.recordArticleClick(article);

    await userDocRef.update({
      'analytics': _serializeAnalytics(updatedAnalytics),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return updatedAnalytics;
  }

  /// Helper method to serialize ProfilePreferences to a map
  static Map<String, dynamic> _serializeProfilePreferences(
    ProfilePreferences prefs,
  ) {
    return {
      'preferredNewsCategories': prefs.preferredNewsCategories,
      'viewPoliticalLeaningInsight': prefs.viewPoliticalLeaningInsight,
      'viewSentimentInsight': prefs.viewSentimentInsight,
      'viewSummaryInsight': prefs.viewSummaryInsight,
      'politicalLeanPreference': prefs.politicalLeanPreference,
      'sentimentPreference': prefs.sentimentPreference,
    };
  }

  /// Helper method to deserialize ProfilePreferences from a map
  static ProfilePreferences _deserializeProfilePreferences(
    Map<String, dynamic> data,
  ) {
    return ProfilePreferences(
      preferredNewsCategories:
          List<String>.from(data['preferredNewsCategories'] ?? []),
      viewPoliticalLeaningInsight:
          data['viewPoliticalLeaningInsight'] ?? true,
      viewSentimentInsight: data['viewSentimentInsight'] ?? true,
      viewSummaryInsight: data['viewSummaryInsight'] ?? true,
      politicalLeanPreference:
          data['politicalLeanPreference'] ?? 'No Preference',
      sentimentPreference: data['sentimentPreference'] ?? 'No Preference',
    );
  }

  static Map<String, dynamic> _serializeAnalytics(UserAnalytics analytics) {
    return analytics.toMap();
  }

  static UserAnalytics _deserializeAnalytics(Map<String, dynamic>? data) {
    return UserAnalytics.fromMap(data);
  }

  /// Helper method to convert Firestore document to User model
  static User _documentToUser(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return User(
      userId: data['userId'],
      username: data['username'],
      email: data['email'],
      passwordHash: data['passwordHash'] ?? '',
      profilePreferences:
          _deserializeProfilePreferences(data['profilePreferences']),
      analytics: _deserializeAnalytics(
        Map<String, dynamic>.from(data['analytics'] ?? {}),
      ),
      preferencesSet: data['preferencesSet'] ?? false,
    );
  }
}
