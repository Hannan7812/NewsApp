# Firebase Authentication - Quick Reference Card

## 🚀 Quick Setup (Copy & Paste)

### Step 1: Create Firestore Database
```
Firebase Console → Firestore → Create Database
Choose: Production Mode
Region: (your preference)
```

### Step 2: Create Users Collection
```firestore
Collection: users

Document 1:
  userId: "user-1674562890123"
  username: "demo"
  email: "demo@groundnews.com"
  passwordHash: "a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3"
  preferencesSet: true
  profilePreferences: {
    preferredNewsCategories: ["Politics", "Technology"]
    viewPoliticalLeaningInsight: true
    viewSentimentInsight: true
    viewSummaryInsight: true
    politicalLeanPreference: "No Preference"
    sentimentPreference: "No Preference"
  }
  createdAt: (server timestamp)
  updatedAt: (server timestamp)

Document 2:
  userId: "user-9876543210987"
  username: "user"
  email: "user@groundnews.com"
  passwordHash: "24a1e25a5a98e4e0c7d00b9e6dd9cf40ad4f08e72d5f42c88577b26d98da0f17"
  preferencesSet: false
  profilePreferences: {
    preferredNewsCategories: []
    viewPoliticalLeaningInsight: true
    viewSentimentInsight: true
    viewSummaryInsight: true
    politicalLeanPreference: "No Preference"
    sentimentPreference: "No Preference"
  }
  createdAt: (server timestamp)
  updatedAt: (server timestamp)
```

### Step 3: Run
```bash
flutter pub get
flutter run
```

### Step 4: Login
```
Username: demo
Password: password123
```

---

## 📱 API Changes

### All Methods Are Now Async

```dart
// Old → New
bool → Future<bool>
void → Future<void>
User? → Future<User?>
```

### Usage Pattern

```dart
// ❌ OLD (doesn't work anymore)
if (AuthService.userExists(username)) { }

// ✅ NEW
final exists = await AuthService.userExists(username);
if (exists) { }
```

---

## 🔐 Password Hashing

### Generate Hash
```dart
import 'package:crypto/crypto.dart';
import 'dart:convert';

String password = "mypassword";
String hash = sha256.convert(utf8.encode(password)).toString();
print(hash); // Use in Firestore
```

### Common Passwords
```
password123 → a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3
user123 → 24a1e25a5a98e4e0c7d00b9e6dd9cf40ad4f08e72d5f42c88577b26d98da0f17
test123 → 9f86d081884c7d6f245c11a3a6fb306d59e8c4d8dc95f9a2c72c6e6fa27c5dd7
```

---

## 🔥 Firestore Queries

### Check User Exists
```firestore
db.collection('users')
  .where('username', '==', 'demo')
  .limit(1)
  .get()
```

### Get User
```firestore
db.collection('users')
  .where('username', '==', 'demo')
  .get()
```

### Create User
```firestore
db.collection('users').doc('user-1234').set({
  userId: "user-1234",
  username: "demo",
  email: "demo@example.com",
  passwordHash: "a665a45...",
  profilePreferences: {...},
  preferencesSet: false,
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
})
```

### Update Preferences
```firestore
db.collection('users').doc('user-1234').update({
  profilePreferences: {...},
  preferencesSet: true,
  updatedAt: serverTimestamp(),
})
```

---

## ⚠️ Common Errors

| Error | Cause | Fix |
|-------|-------|-----|
| "User not found" | Username doesn't exist | Add user to Firestore |
| "Invalid password" | Hash doesn't match | Verify password hash |
| Loading stuck | Firestore down/offline | Check connection |
| "Cannot find instance" | Firebase not initialized | Check firebase_options.dart |

---

## 📊 AuthService Methods

```dart
// Check if user exists
Future<bool> userExists(String username)

// Validate login credentials
Future<bool> validateCredentials(String username, String password)

// Create new account
Future<void> createUser(String username, String password, String email)

// Get user object
Future<User?> getUser(String username)

// Save preferences
Future<void> updateUserPreferences(String username, ProfilePreferences prefs)

// Check preferences set
Future<bool> hasPreferencesSet(String username)
```

---

## 🎨 UI Pattern

All screens follow this pattern:

```dart
// State
bool _isLoading = false;

// Handler
Future<void> _handleAction() async {
  setState(() => _isLoading = true);
  try {
    await AuthService.someMethod();
    // Success
  } catch (e) {
    // Error
  } finally {
    if (mounted) setState(() => _isLoading = false);
  }
}

// Button
ElevatedButton(
  onPressed: _isLoading ? null : _handleAction,
  child: _isLoading
      ? CircularProgressIndicator()
      : Text('Action'),
)
```

---

## 🧪 Testing

### Test Login
```
Username: demo
Password: password123
Expected: Login success, navigate to home
```

### Test Signup
```
Username: newuser
Email: newuser@test.com
Password: newpass123
Expected: Account created, navigate to preferences
```

### Test Preferences
```
Select categories, click save
Expected: Preferences saved, navigate to home
```

---

## 🔗 Documentation Links

- **Quick Setup:** FIREBASE_QUICK_START.md
- **Details:** markdown/FIREBASE_SETUP_GUIDE.md
- **Architecture:** markdown/ARCHITECTURE_FIREBASE.md
- **Changes:** markdown/MIGRATION_TO_FIREBASE.md
- **Index:** DOCUMENTATION_INDEX.md

---

## ⏱️ Timeline

- Firestore setup: 5 min
- Add test users: 2 min
- Test app: 5 min
- **Total: ~12 minutes**

---

## ✅ Production Checklist

- [ ] Firestore database created
- [ ] users collection created
- [ ] Test users added
- [ ] App tested with test credentials
- [ ] Security rules configured
- [ ] Error handling tested
- [ ] Loading states verified
- [ ] Ready for production

---

## 🚨 Security Notes

- ✅ Passwords are hashed (SHA-256)
- ✅ No plain text storage
- ⚠️ SHA-256 is used for simplicity
- 💡 Use bcrypt for production
- 🔐 Configure Firestore rules
- 🛡️ Never expose API keys

---

## 💡 Pro Tips

1. Use `firebase_options.dart` project ID (already set)
2. Create Firestore index on `username` field for speed
3. Enable offline persistence for better UX
4. Set up monitoring in Firebase Console
5. Regular backup Firestore data

---

## 🎯 Minimal Setup

**Bare minimum to get working:**
1. Create Firestore database
2. Create users collection  
3. Add 2 documents (demo user + test user)
4. Run app
5. Login with demo/password123

---

## 📞 Help

- Questions: Check DOCUMENTATION_INDEX.md
- Errors: See FIREBASE_SETUP_GUIDE.md Troubleshooting
- Code: Check inline comments in auth_service.dart
- Setup: Follow FIREBASE_QUICK_START.md

---

**Status: ✅ Ready to use immediately after Firestore setup!**
