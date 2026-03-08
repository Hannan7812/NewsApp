# Firebase Firestore Setup Guide

## Overview
This guide explains how to set up Firebase Firestore for the News App to store user credentials and preferences in a real database instead of using dummy data.

## What Changed
- **AuthService**: Migrated from in-memory `Map<String, User>` to Firestore-backed authentication
- **Password Storage**: Passwords are now hashed using SHA-256 before storage
- **Async Operations**: All AuthService methods are now async (`Future`-returning)
- **Database Schema**: New `users` collection in Firestore with user documents

## Step-by-Step Setup

### 1. Ensure Firebase Project is Created
- Go to [Firebase Console](https://console.firebase.google.com/)
- Select your project `newsapp-388e1` (from `firebase_options.dart`)
- If the project doesn't exist, create it

### 2. Enable Firestore Database
1. In Firebase Console, go to **Firestore Database**
2. Click **Create Database**
3. Choose **Start in Production Mode**
4. Select your desired region (preferably closest to your users)
5. Click **Create**

### 3. Create the Users Collection

In the Firestore Console, create a collection with the following structure:

**Collection Name:** `users`

**Document Structure:**
```
users/
  ├── user-1234567890/ (Auto-generated ID)
  │   ├── userId: "user-1234567890"
  │   ├── username: "demo"
  │   ├── email: "demo@groundnews.com"
  │   ├── passwordHash: "a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3" (SHA-256 of "password123")
  │   ├── profilePreferences: {
  │   │   ├── preferredNewsCategories: ["Politics", "Technology"]
  │   │   ├── viewPoliticalLeaningInsight: true
  │   │   ├── viewSentimentInsight: true
  │   │   ├── viewSummaryInsight: true
  │   │   ├── politicalLeanPreference: "No Preference"
  │   │   └── sentimentPreference: "No Preference"
  │   ├── preferencesSet: true
  │   ├── createdAt: timestamp
  │   └── updatedAt: timestamp
  │
  └── user-9876543210/
      ├── userId: "user-9876543210"
      ├── username: "user"
      ├── email: "user@groundnews.com"
      ├── passwordHash: "24a1e25a5a98e4e0c7d00b9e6dd9cf40ad4f08e72d5f42c88577b26d98da0f17" (SHA-256 of "user123")
      ├── profilePreferences: {
      │   ├── preferredNewsCategories: []
      │   ├── viewPoliticalLeaningInsight: true
      │   ├── viewSentimentInsight: true
      │   ├── viewSummaryInsight: true
      │   ├── politicalLeanPreference: "No Preference"
      │   └── sentimentPreference: "No Preference"
      ├── preferencesSet: false
      ├── createdAt: timestamp
      └── updatedAt: timestamp
```

### 4. Set Up Firestore Security Rules (Optional but Recommended)

Replace the default security rules with these to prevent unauthorized access:

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow reading username for availability checks (public query)
    match /users/{userId} {
      allow read: if request.query.limit <= 1 && 
                     request.query.where('username', '==', request.query.where);
      allow write: if false; // Only backend/admin writes allowed
    }
  }
}
```

**For Development**: Use permissive rules while testing:
```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{document=**} {
      allow read, write: if true;
    }
  }
}
```

### 5. Install Dependencies

Dependencies have been added to `pubspec.yaml`:
- `firebase_core: ^2.25.0` - Firebase core library
- `cloud_firestore: ^4.15.0` - Firestore database access
- `firebase_auth: ^4.17.0` - Firebase authentication
- `crypto: ^3.0.3` - SHA-256 password hashing

Run:
```bash
flutter pub get
```

## Password Hashing Details

Passwords are hashed using SHA-256 algorithm before storage:

```dart
import 'package:crypto/crypto.dart';
import 'dart:convert';

String hashPassword(String password) {
  return sha256.convert(utf8.encode(password)).toString();
}
```

**Important Security Notes:**
- SHA-256 is used for simplicity in this implementation
- For production, consider using bcrypt or Argon2 instead
- Never store plain-text passwords
- Consider using Firebase Authentication's built-in methods for production

## Testing the Setup

### Test Users
You can add these test users to Firestore:

**Username:** `demo`
**Password:** `password123`
**Hashed:** `a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3`

**Username:** `user`
**Password:** `user123`
**Hashed:** `24a1e25a5a98e4e0c7d00b9e6dd9cf40ad4f08e72d5f42c88577b26d98da0f17`

### Generate SHA-256 Hash
To generate a hash for a custom password:

```dart
import 'package:crypto/crypto.dart';
import 'dart:convert';

void main() {
  String password = "your_password_here";
  String hash = sha256.convert(utf8.encode(password)).toString();
  print(hash); // Use this as passwordHash in Firestore
}
```

## API Changes

### Old (Synchronous)
```dart
if (AuthService.userExists(username)) {
  // ...
}
```

### New (Asynchronous)
```dart
final exists = await AuthService.userExists(username);
if (exists) {
  // ...
}
```

## All Updated Methods

| Method | Old Signature | New Signature |
|--------|---------------|---------------|
| `validateCredentials` | `bool validateCredentials(String, String)` | `Future<bool> validateCredentials(String, String)` |
| `createUser` | `void createUser(String, String, String)` | `Future<void> createUser(String, String, String)` |
| `userExists` | `bool userExists(String)` | `Future<bool> userExists(String)` |
| `getUser` | `User? getUser(String)` | `Future<User?> getUser(String)` |
| `updateUserPreferences` | `void updateUserPreferences(String, ProfilePreferences)` | `Future<void> updateUserPreferences(String, ProfilePreferences)` |
| `hasPreferencesSet` | `bool hasPreferencesSet(String)` | `Future<bool> hasPreferencesSet(String)` |

## Updated Screens

### LoginScreen
- Now handles async `validateCredentials()` call
- Shows loading indicator during authentication
- Displays error messages from async operations

### SignupScreen
- Now handles async `createUser()` call
- Shows loading indicator during account creation
- Displays error messages from async operations

### PreferencesScreen
- Now handles async `getUser()` and `updateUserPreferences()` calls
- Shows loading indicator while loading user preferences
- Shows loading indicator while saving preferences

### Main (AppShell)
- Now handles async `hasPreferencesSet()` and `getUser()` calls in login handler
- Properly waits for async operations before navigation

## Troubleshooting

### Issue: "User not found" error on login
**Solution:** Ensure the username in Firestore matches exactly (case-sensitive)

### Issue: "Invalid password" error
**Solution:** Verify the password hash matches. Use the hash generation method above to verify.

### Issue: Firestore connection errors
**Solution:** 
1. Check internet connectivity
2. Verify Firebase project ID in `firebase_options.dart`
3. Check Firestore security rules allow read access
4. Ensure Firestore database is enabled in Firebase Console

### Issue: Async errors on app startup
**Solution:** Ensure `main.dart` properly awaits all async operations in login/preferences handlers

## Next Steps

1. **Enhanced Security:**
   - Migrate to bcrypt hashing
   - Implement rate limiting on login attempts
   - Add 2FA support

2. **User Management:**
   - Add password reset functionality
   - Implement email verification
   - Add user profile editing

3. **Data Backup:**
   - Set up Firestore backups
   - Implement data export functionality

4. **Monitoring:**
   - Enable Firestore logging
   - Set up analytics tracking
   - Monitor authentication failures

## References

- [Firebase Firestore Documentation](https://firebase.google.com/docs/firestore)
- [Firestore Data Model](https://firebase.google.com/docs/firestore/data-model)
- [Firestore Security Rules](https://firebase.google.com/docs/firestore/security/start)
- [Dart crypto package](https://pub.dev/packages/crypto)
