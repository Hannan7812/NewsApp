import 'package:flutter/foundation.dart';
import 'package:newsapp/models/analytics_model.dart';
import 'package:newsapp/models/user_model.dart';
import 'package:newsapp/services/article_service.dart';

class UserSessionService {
  static final ValueNotifier<String?> usernameNotifier = ValueNotifier<String?>(
    null,
  );
  static final ValueNotifier<ProfilePreferences?> preferencesNotifier =
      ValueNotifier<ProfilePreferences?>(null);
  static final ValueNotifier<UserAnalytics?> analyticsNotifier =
      ValueNotifier<UserAnalytics?>(null);

  static String? get currentUsername => usernameNotifier.value;
  static ProfilePreferences? get currentPreferences => preferencesNotifier.value;
  static UserAnalytics? get currentAnalytics => analyticsNotifier.value;

  static void setUsername(String? username) {
    usernameNotifier.value = username;
  }

  static void setPreferences(ProfilePreferences? preferences) {
    preferencesNotifier.value = preferences;
  }

  static void setAnalytics(UserAnalytics? analytics) {
    analyticsNotifier.value = analytics;
  }

  static void clear() {
    ArticleService.clearSessionCache();
    usernameNotifier.value = null;
    preferencesNotifier.value = null;
    analyticsNotifier.value = null;
  }
}
