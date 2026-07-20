import 'package:shared_preferences/shared_preferences.dart';

/// A centralized wrapper around SharedPreferences.
/// All key names are defined as constants here to avoid typos.
class PreferencesHelper {
  PreferencesHelper._();

  // --- Key Constants ---
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserName = 'user_name';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserAvatar = 'user_avatar';
  static const String _keyStreakCount = 'streak_count';
  static const String _keyXpTotal = 'xp_total';
  static const String _keyLastActivityDate = 'last_activity_date';

  // ─────────────────────────────────────────────
  //  Auth
  // ─────────────────────────────────────────────

  static Future<void> setLoggedIn({
    required bool value,
    required String name,
    required String email,
    String? avatar,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, value);
    await prefs.setString(_keyUserName, name);
    await prefs.setString(_keyUserEmail, email);
    if (avatar != null) await prefs.setString(_keyUserAvatar, avatar);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  static Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName) ?? 'Learner';
  }

  static Future<String> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserEmail) ?? '';
  }

  static Future<String?> getUserAvatar() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserAvatar);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    // Preserve XP & streak across sessions
    await prefs.setBool(_keyIsLoggedIn, false);
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // ─────────────────────────────────────────────
  //  Streak
  // ─────────────────────────────────────────────

  static Future<int> getStreakCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyStreakCount) ?? 0;
  }

  static Future<void> setStreakCount(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyStreakCount, count);
  }

  static Future<String?> getLastActivityDate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLastActivityDate);
  }

  static Future<void> setLastActivityDate(String isoDate) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastActivityDate, isoDate);
  }

  // ─────────────────────────────────────────────
  //  XP
  // ─────────────────────────────────────────────

  static Future<int> getTotalXp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyXpTotal) ?? 0;
  }

  static Future<void> setTotalXp(int xp) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyXpTotal, xp);
  }
}
