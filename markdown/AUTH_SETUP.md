# Authentication Flow - Ground News App

## Current Setup

The app now has a complete authentication system with login and signup functionality.

### Dummy Credentials (for testing)

Users can login with these test accounts:

1. **Demo User**
   - Username: `demo`
   - Password: `password123`
   - Status: Preferences already set (politics, tech)
   - Goes directly to home screen after login

2. **Test User**
   - Username: `user`
   - Password: `user123`
   - Status: Preferences NOT set
   - Shown preferences screen after login

### Authentication Flow

```
App Launch
    ↓
Auth Options Screen (Login / Sign Up buttons)
    ↙                          ↘
  LOGIN                      SIGNUP
    ↓                          ↓
Login Screen               Signup Screen
(existing user)            (new user)
    ↓                          ↓
Check credentials          Create new user
    ↓                          ↓
If preferences set → Home      Preferences Screen
If not → Preferences Screen         ↓
         ↓                    Save preferences
     Save preferences            ↓
         ↓                      Home Screen
      Home Screen
         ↓
   Bottom Navigation
   (Home/Explore/Analytics/Settings)
         ↓
      LOGOUT
         ↓
   Back to Auth Options
```

### Key Features

✅ **Login Screen** - Authenticate with existing credentials
✅ **Signup Screen** - Create new accounts with validation
✅ **Preferences Screen** - Shows only once on first signup
✅ **Preferences Editing** - Available anytime in Settings
✅ **Logout** - Returns to Auth Options screen
✅ **Dummy Data** - All credentials stored in-code (lib/services/auth_service.dart)

### Files Involved

- `lib/main.dart` - Main app shell with navigation logic
- `lib/screens/auth_options_screen.dart` - Initial auth choice screen
- `lib/screens/login_screen.dart` - Login form
- `lib/screens/signup_screen.dart` - Signup form
- `lib/screens/preferences_screen.dart` - Category preferences
- `lib/screens/onboarding_screen.dart` - Topic selection after login
- `lib/services/auth_service.dart` - Authentication logic and dummy data

### Testing

1. Launch app → Auth Options screen appears
2. Click "Login" → Try demo/password123 or user/user123
3. Click "Sign Up" → Create a new account (at least 6 char password)
4. After preferences → Navigate using bottom menu
5. Settings → Edit Preferences or Logout
