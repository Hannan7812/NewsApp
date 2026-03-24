import 'package:flutter/foundation.dart';
import 'package:newsapp/models/user_model.dart';

class UserSessionService {
  static final ValueNotifier<String?> usernameNotifier = ValueNotifier<String?>(
    null,
  );
  static final ValueNotifier<ProfilePreferences?> preferencesNotifier =
      ValueNotifier<ProfilePreferences?>(null);

  static String? get currentUsername => usernameNotifier.value;
  static ProfilePreferences? get currentPreferences => preferencesNotifier.value;

  static void setUsername(String? username) {
    usernameNotifier.value = username;
  }

  static void setPreferences(ProfilePreferences? preferences) {
    preferencesNotifier.value = preferences;
  }

  static void clear() {
    usernameNotifier.value = null;
    preferencesNotifier.value = null;
  }
}
