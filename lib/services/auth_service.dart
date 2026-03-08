import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:newsapp/models/user_model.dart';

class AuthService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _usersCollection = 'users';

  /// Hash a password using SHA-256
  static String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  /// Validate user credentials against Firebase
  static Future<bool> validateCredentials(String username, String password) async {
    try {
      final querySnapshot = await _firestore
          .collection(_usersCollection)
          .where('username', isEqualTo: username)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return false;
      }

      final userData = querySnapshot.docs.first.data();
      final hashedPassword = _hashPassword(password);
      return userData['passwordHash'] == hashedPassword;
    } catch (e) {
      print('Error validating credentials: $e');
      return false;
    }
  }

  /// Create a new user in Firebase
  static Future<void> createUser(
    String username,
    String password,
    String email,
  ) async {
    try {
      // Check if username already exists
      final existingUser = await _firestore
          .collection(_usersCollection)
          .where('username', isEqualTo: username)
          .limit(1)
          .get();

      if (existingUser.docs.isNotEmpty) {
        throw Exception('Username already exists');
      }

      // Generate a new user ID
      final userId = 'user-${DateTime.now().millisecondsSinceEpoch}';

      // Create default preferences
      final defaultPreferences = ProfilePreferences(
        preferredNewsCategories: [],
        viewPoliticalLeaningInsight: true,
        viewSentimentInsight: true,
        viewSummaryInsight: true,
        politicalLeanPreference: 'No Preference',
        sentimentPreference: 'No Preference',
      );

      // Add user to Firestore
      await _firestore.collection(_usersCollection).doc(userId).set({
        'userId': userId,
        'username': username,
        'email': email,
        'passwordHash': _hashPassword(password),
        'profilePreferences': _serializeProfilePreferences(defaultPreferences),
        'preferencesSet': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error creating user: $e');
      rethrow;
    }
  }

  /// Check if a user exists in Firebase
  static Future<bool> userExists(String username) async {
    try {
      final querySnapshot = await _firestore
          .collection(_usersCollection)
          .where('username', isEqualTo: username)
          .limit(1)
          .get();

      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error checking user existence: $e');
      return false;
    }
  }

  /// Get a user by username from Firebase
  static Future<User?> getUser(String username) async {
    try {
      final querySnapshot = await _firestore
          .collection(_usersCollection)
          .where('username', isEqualTo: username)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return null;
      }

      return _documentToUser(querySnapshot.docs.first);
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  /// Update user preferences in Firebase
  static Future<void> updateUserPreferences(
    String username,
    ProfilePreferences preferences,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_usersCollection)
          .where('username', isEqualTo: username)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        throw Exception('User not found');
      }

      final docId = querySnapshot.docs.first.id;
      await _firestore.collection(_usersCollection).doc(docId).update({
        'profilePreferences': _serializeProfilePreferences(preferences),
        'preferencesSet': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating user preferences: $e');
      rethrow;
    }
  }

  /// Check if user has set preferences
  static Future<bool> hasPreferencesSet(String username) async {
    try {
      final user = await getUser(username);
      return user?.preferencesSet ?? false;
    } catch (e) {
      print('Error checking preferences: $e');
      return false;
    }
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

  /// Helper method to convert Firestore document to User model
  static User _documentToUser(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return User(
      userId: data['userId'],
      username: data['username'],
      email: data['email'],
      passwordHash: data['passwordHash'],
      profilePreferences:
          _deserializeProfilePreferences(data['profilePreferences']),
      preferencesSet: data['preferencesSet'] ?? false,
    );
  }
}
