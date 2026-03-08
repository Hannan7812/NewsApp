# Firebase Authentication Architecture

## System Flow Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                        FLUTTER APP                              │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │                    User Interface                        │  │
│  │  ┌─────────────┐  ┌─────────────┐  ┌──────────────────┐ │  │
│  │  │LoginScreen  │  │SignupScreen │  │PreferencesScreen │ │  │
│  │  └──────┬──────┘  └──────┬──────┘  └────────┬─────────┘ │  │
│  │         │                │                  │            │  │
│  │         └────────────────┼──────────────────┘            │  │
│  │                          │                               │  │
│  │                    ┌─────▼─────┐                         │  │
│  │                    │  AuthService                        │  │
│  │                    │  (Async)                           │  │
│  │                    └─────┬─────┘                         │  │
│  │                          │                               │  │
│  │         ┌────────────────┼────────────────────┐         │  │
│  │         │                │                    │         │  │
│  │    ┌────▼────┐    ┌─────▼────┐     ┌────────▼──┐      │  │
│  │    │Validate │    │Create    │     │Update    │      │  │
│  │    │Cred.    │    │User      │     │Prefs     │      │  │
│  │    └────┬────┘    └────┬─────┘     └────┬─────┘      │  │
│  │         │              │                 │            │  │
│  └─────────┼──────────────┼─────────────────┼────────────┘  │
│            │              │                 │                │
│            └──────────────┼─────────────────┘                │
│                           │                                  │
└───────────────────────────┼──────────────────────────────────┘
                            │
                            │ HTTP/HTTPS
                            │
┌───────────────────────────▼──────────────────────────────────┐
│                   FIREBASE FIRESTORE                         │
│                                                               │
│  ┌─────────────────────────────────────────────────────┐    │
│  │           Collection: "users"                       │    │
│  │                                                      │    │
│  │  ┌──────────────────────────────────────────────┐  │    │
│  │  │ Document: {userId}                           │  │    │
│  │  │                                              │  │    │
│  │  │ userId: "user-1234567890"                  │  │    │
│  │  │ username: "demo"                           │  │    │
│  │  │ email: "demo@groundnews.com"               │  │    │
│  │  │ passwordHash: "a665a45..." (SHA-256)       │  │    │
│  │  │ preferencesSet: true                       │  │    │
│  │  │ profilePreferences: {                       │  │    │
│  │  │   preferredNewsCategories: [...]           │  │    │
│  │  │   viewPoliticalLeaningInsight: true         │  │    │
│  │  │   viewSentimentInsight: true                │  │    │
│  │  │   viewSummaryInsight: true                  │  │    │
│  │  │   politicalLeanPreference: "No Preference"  │  │    │
│  │  │   sentimentPreference: "No Preference"      │  │    │
│  │  │ }                                           │  │    │
│  │  │ createdAt: timestamp                        │  │    │
│  │  │ updatedAt: timestamp                        │  │    │
│  │  └──────────────────────────────────────────────┘  │    │
│  │                                                      │    │
│  │  [Additional documents for other users...]         │    │
│  └─────────────────────────────────────────────────────┘    │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

## Authentication Flow

```
START: User at Login Screen
  │
  ├─→ User enters username & password
  │
  ├─→ LoginScreen._handleLogin() [ASYNC]
  │   │
  │   ├─→ Show loading spinner
  │   │
  │   ├─→ await AuthService.userExists(username)
  │   │   │
  │   │   └─→ Query Firestore:
  │   │       WHERE username == input_username
  │   │       LIMIT 1
  │   │       │
  │   │       └─→ Return: true/false
  │   │
  │   ├─ Is user found? 
  │   │  ├─ NO  → Show error "User not found" → END
  │   │  └─ YES → Continue
  │   │
  │   ├─→ await AuthService.validateCredentials(username, password)
  │   │   │
  │   │   ├─→ Query Firestore: Get user document
  │   │   │
  │   │   ├─→ Hash input password: SHA256(password)
  │   │   │
  │   │   ├─→ Compare hashes:
  │   │   │   input_hash == stored_passwordHash ?
  │   │   │
  │   │   └─→ Return: true/false
  │   │
  │   ├─ Password valid?
  │   │  ├─ NO  → Show error "Invalid password" → END
  │   │  └─ YES → Continue
  │   │
  │   ├─→ Call onLoginSuccess(username) [ASYNC]
  │   │   │
  │   │   └─→ _handleLoginSuccess() in main.dart
  │   │       │
  │   │       ├─→ await AuthService.hasPreferencesSet(username)
  │   │       │
  │   │       ├─ User has prefs?
  │   │       │  ├─ YES → Navigate to HOME
  │   │       │  └─ NO  → Navigate to PREFERENCES
  │   │       │
  │   │       └─→ Update UI state
  │   │
  │   └─→ Hide loading spinner
  │
  └─→ END: User logged in
```

## Signup Flow

```
START: User at Signup Screen
  │
  ├─→ User enters username, email, password (x2)
  │
  ├─→ SignupScreen._handleSignup() [ASYNC]
  │   │
  │   ├─→ Validate form fields
  │   │   ├─ All filled?
  │   │   ├─ Valid email?
  │   │   ├─ Passwords match?
  │   │   └─ Password length >= 6?
  │   │
  │   ├─→ Show loading spinner
  │   │
  │   ├─→ await AuthService.userExists(username)
  │   │   │
  │   │   └─→ Query Firestore: Check duplicate username
  │   │
  │   ├─ Username taken?
  │   │  ├─ YES → Show error "Username already exists" → END
  │   │  └─ NO  → Continue
  │   │
  │   ├─→ await AuthService.createUser(username, password, email)
  │   │   │
  │   │   ├─→ Generate new userId
  │   │   │
  │   │   ├─→ Hash password: SHA256(password)
  │   │   │
  │   │   ├─→ Create default ProfilePreferences
  │   │   │
  │   │   ├─→ Write to Firestore:
  │   │   │   POST /users/{userId}
  │   │   │   {
  │   │   │     userId, username, email,
  │   │   │     passwordHash, profilePreferences,
  │   │   │     preferencesSet: false,
  │   │   │     createdAt, updatedAt
  │   │   │   }
  │   │   │
  │   │   └─→ Return success
  │   │
  │   ├─→ Call onSignupSuccess(username) [ASYNC]
  │   │   │
  │   │   └─→ _handleSignupSuccess() in main.dart
  │   │       │
  │   │       └─→ Navigate to PREFERENCES
  │   │
  │   └─→ Hide loading spinner
  │
  └─→ END: User account created
```

## Preferences Save Flow

```
START: User on Preferences Screen
  │
  ├─→ User selects categories & preferences
  │
  ├─→ User clicks "Continue"/"Save"
  │
  ├─→ PreferencesScreen._handleContinue() [ASYNC]
  │   │
  │   ├─→ Validate at least 1 category selected
  │   │
  │   ├─→ Show loading spinner
  │   │
  │   ├─→ Build ProfilePreferences object
  │   │
  │   ├─→ await AuthService.updateUserPreferences(username, prefs)
  │   │   │
  │   │   ├─→ Query Firestore: Find user by username
  │   │   │
  │   │   ├─→ Update user document:
  │   │   │   PATCH /users/{userId}
  │   │   │   {
  │   │   │     profilePreferences: {...},
  │   │   │     preferencesSet: true,
  │   │   │     updatedAt: server_timestamp
  │   │   │   }
  │   │   │
  │   │   └─→ Return success/error
  │   │
  │   ├─→ Call onPreferencesSet(prefs)
  │   │   │
  │   │   └─→ _handlePreferencesSet() in main.dart
  │   │       │
  │   │       └─→ Navigate to HOME
  │   │
  │   └─→ Hide loading spinner
  │
  └─→ END: Preferences saved to Firestore
```

## Password Hashing Process

```
User Input: "password123"
    │
    ├─→ Convert to UTF-8 bytes
    │   [112, 97, 115, 115, 119, 111, 114, 100, 49, 50, 51]
    │
    ├─→ Apply SHA-256 hash
    │   input: [112, 97, 115, ...]
    │   │
    │   └─→ output: 256-bit hash
    │
    ├─→ Convert to hex string
    │   "a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3"
    │
    └─→ Store in Firestore: passwordHash field
        
        
During Login:
Input Password: "password123"
    │
    ├─→ Hash with same algorithm
    │
    └─→ Compare with stored hash:
        input_hash == stored_hash ?
        YES → Login success
        NO  → Login failed
```

## Data Model

```
Firestore Collection: users
│
└─ Document (auto-generated ID)
   │
   ├─ userId: String
   │  └─ "user-1674562890123"
   │
   ├─ username: String (indexed for queries)
   │  └─ "demo"
   │
   ├─ email: String
   │  └─ "demo@groundnews.com"
   │
   ├─ passwordHash: String (SHA-256)
   │  └─ "a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3"
   │
   ├─ profilePreferences: Object
   │  ├─ preferredNewsCategories: Array<String>
   │  │  └─ ["Politics", "Technology", ...]
   │  │
   │  ├─ viewPoliticalLeaningInsight: Boolean
   │  │  └─ true
   │  │
   │  ├─ viewSentimentInsight: Boolean
   │  │  └─ true
   │  │
   │  ├─ viewSummaryInsight: Boolean
   │  │  └─ true
   │  │
   │  ├─ politicalLeanPreference: String
   │  │  └─ "Left" | "Neutral" | "Right" | "No Preference"
   │  │
   │  └─ sentimentPreference: String
   │     └─ "Optimistic" | "Neutral" | "Pessimistic" | "No Preference"
   │
   ├─ preferencesSet: Boolean
   │  └─ true | false
   │
   ├─ createdAt: Timestamp
   │  └─ 2024-02-04T10:30:00Z
   │
   └─ updatedAt: Timestamp
      └─ 2024-02-04T15:45:00Z
```

## Async Flow Pattern

```
Traditional (Blocking):
    ┌───────────────┐
    │  User Action  │
    └───────┬───────┘
            │
            ├→ Database query [BLOCKS UI]
            │
            └→ Continue [FREEZES UI]

Async/Await (Non-Blocking):
    ┌───────────────┐
    │  User Action  │
    └───────┬───────┘
            │
            ├→ Show loading spinner
            │
            ├→ await Database query [ASYNC]
            │  │
            │  └→ UI remains responsive
            │
            └→ Continue with response
```

## Error Handling Chain

```
User Input
    ↓
Form Validation
    ├─ Success → Continue
    └─ Fail   → Show error, don't call API
        
Database Query
    ├─ Success → Process response
    ├─ Network error → Show "Connection failed"
    ├─ Permission error → Show "Access denied"
    └─ Data error → Show "Invalid response"

Response Processing
    ├─ Success → Update UI, navigate
    └─ Fail   → Show error to user

Loading State
    ├─ Show spinner while awaiting
    ├─ Disable button while awaiting
    └─ Clear state on error or success
```

---

This architecture ensures:
- ✅ **Non-blocking operations** with async/await
- ✅ **Real data persistence** with Firestore
- ✅ **Secure password storage** with SHA-256 hashing
- ✅ **User feedback** with loading states
- ✅ **Error resilience** with try-catch handling
