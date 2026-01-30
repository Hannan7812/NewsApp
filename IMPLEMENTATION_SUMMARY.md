# Ground News App - Flutter Implementation

## Overview
Successfully replicated the Figma design into a fully functional Flutter mobile app called "Ground News". The app provides users with news from across the political spectrum, helping them break out of filter bubbles and see multiple perspectives.

## Project Structure

### Core Files
- **lib/main.dart** - Main entry point with app shell and navigation logic
- **lib/models/article.dart** - Data models for articles, bias distribution, and article sources
- **lib/data/dummy_data.dart** - Dummy data with sample articles and news items

### Screens (lib/screens/)
1. **onboarding_screen.dart**
   - Welcome screen with app introduction
   - Topic selection grid (Politics, Technology, Science, etc.)
   - Start Reading button that navigates to home screen

2. **home_screen.dart**
   - Header with user profile and search icon
   - Breaking News section with featured article
   - Latest News section with article cards
   - Each card shows:
     - Thumbnail image
     - Headline and timestamp
     - Factuality badge (High Factuality, Mixed Reporting)
     - Coverage distribution bar (left, center, right perspectives)

3. **article_detail_screen.dart**
   - Full article view with hero image
   - Author and publication details
   - Article summary
   - Coverage from Across the Spectrum section showing:
     - Left-leaning sources
     - Center sources
     - Right-leaning sources
   - Back and Share buttons

4. **analytics_screen.dart**
   - Statistics cards:
     - Articles Read (247)
     - Perspectives Viewed (156)
     - Balance Score (78%)
   - Media Diet pie/donut chart showing distribution:
     - Left: 42%
     - Center: 28%
     - Right: 30%
   - Blindspots bar chart showing missed perspectives by category

5. **settings_screen.dart**
   - User profile section with edit button
   - Preferences:
     - Dark Mode toggle
     - Blindspot Alerts toggle
     - Region Settings (United States)
   - Support & Info section:
     - Help Center
     - Privacy Policy
     - About Ground News
     - Logout

### Widgets (lib/widgets/)
- **bottom_navigation.dart** - Bottom navigation bar with Home, Explore, Analytics, and Settings tabs

## Features Implemented

✅ Complete screen navigation with state management
✅ Onboarding flow with topic selection
✅ Home screen with breaking news and article list
✅ Article detail view with spectrum coverage
✅ Analytics dashboard with charts and statistics
✅ Settings screen with preferences and profile
✅ Bottom navigation with active state indicators
✅ Dummy data for all screens
✅ Responsive design with proper spacing and typography
✅ Color scheme matching Figma design (Primary: #1A2B48)
✅ All Flutter deprecation warnings fixed (withValues, activeThumbColor)
✅ No compilation errors or warnings

## Color Scheme
- Primary: #1A2B48 (Dark Blue)
- Secondary: #3B5998 (Light Blue)
- Left-leaning: Blue
- Center: Grey
- Right-leaning: Red
- Text colors: #1A2B48 (dark), #64748B (light)
- Backgrounds: White with light grey accents (#E2E8F0, #F1F5F9)

## Dummy Data
The app comes pre-loaded with:
- 3 news articles with full details
- 1 breaking news item
- Coverage spectrum data from 6 different news sources per article
- Bias distribution percentages
- User analytics data
- 10 selectable topics

## Next Steps (Optional Enhancements)
- Connect to real news API (NewsAPI, Guardian API, etc.)
- Implement user authentication
- Add real user preferences storage (local database or Firebase)
- Implement search functionality
- Add article sharing to social media
- Implement dark mode theme switching
- Add push notifications for blindspot alerts
- Create proper state management (Provider, Riverpod, etc.)
- Add animations and transitions

## Running the App
```bash
cd /home/hannan/AndroidStudioProjects/newsapp
flutter pub get
flutter run
```

## Status
✅ **COMPLETE** - All screens implemented with dummy data, no compilation errors, ready for testing!
