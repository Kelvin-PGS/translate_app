import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/local/preferences_helper.dart';
import '../../domain/models/user_model.dart';
import '../../core/utils/date_utils.dart';

// ─────────────────────────────────────────────────────────────────
//  Auth State
// ─────────────────────────────────────────────────────────────────

/// Manages whether the user is logged in and their profile data.
class AuthNotifier extends AsyncNotifier<UserModel?> {
  @override
  Future<UserModel?> build() async {
    return _loadUserFromStorage();
  }

  /// Loads user data from SharedPreferences on app start.
  Future<UserModel?> _loadUserFromStorage() async {
    final loggedIn = await PreferencesHelper.isLoggedIn();
    if (!loggedIn) return null;

    final name = await PreferencesHelper.getUserName();
    final email = await PreferencesHelper.getUserEmail();
    final avatar = await PreferencesHelper.getUserAvatar();
    final streak = await PreferencesHelper.getStreakCount();
    final xp = await PreferencesHelper.getTotalXp();
    final lastActivity = await PreferencesHelper.getLastActivityDate();

    return UserModel(
      name: name,
      email: email,
      avatarUrl: avatar,
      streakCount: streak,
      totalXp: xp,
      lastActivityDate: lastActivity,
    );
  }

  // ─────────────────────────────────────────────────────────────

  /// Simulates a local "sign in" — validates credentials and saves session.
  ///
  /// In a real app, this would call your auth API.
  /// Returns [true] on success, [false] if credentials are wrong.
  Future<bool> signIn({required String email, required String password}) async {
    state = const AsyncLoading();

    // TODO: Replace with real API auth call
    // Simulate a network delay
    await Future.delayed(const Duration(milliseconds: 800));

    // For now: any non-empty email/password is accepted locally
    if (email.trim().isNotEmpty && password.length >= 8) {
      final name = email.split('@').first.replaceAll('.', ' ');
      final capitalizedName = name
          .split(' ')
          .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' ');

      await PreferencesHelper.setLoggedIn(
        value: true,
        name: capitalizedName,
        email: email,
      );

      final streak = await PreferencesHelper.getStreakCount();
      final xp = await PreferencesHelper.getTotalXp();
      final lastActivity = await PreferencesHelper.getLastActivityDate();

      state = AsyncData(
        UserModel(
          name: capitalizedName,
          email: email,
          streakCount: streak,
          totalXp: xp,
          lastActivityDate: lastActivity,
        ),
      );
      return true;
    }

    state = const AsyncData(null);
    return false;
  }

  /// Simulates a local "sign up" — creates a new user profile and saves session.
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();

    // TODO: Replace with real API registration call
    await Future.delayed(const Duration(milliseconds: 1000));

    await PreferencesHelper.setLoggedIn(
      value: true,
      name: name,
      email: email,
    );
    // New user starts with 0 XP and 0 streak
    await PreferencesHelper.setTotalXp(0);
    await PreferencesHelper.setStreakCount(0);

    state = AsyncData(
      UserModel(
        name: name,
        email: email,
        streakCount: 0,
        totalXp: 0,
      ),
    );
    return true;
  }

  /// Signs out the user (clears session flag but retains XP/streak).
  Future<void> signOut() async {
    await PreferencesHelper.logout();
    state = const AsyncData(null);
  }

  /// Updates the local user state after XP/streak changes.
  void updateUserStats({required int xp, required int streak, String? lastActivityDate}) {
    final current = state.valueOrNull;
    if (current == null) return;

    state = AsyncData(
      current.copyWith(
        totalXp: xp,
        streakCount: streak,
        lastActivityDate: lastActivityDate,
      ),
    );
  }
}

// ─── Provider ────────────────────────────────────────────────────

final authProvider = AsyncNotifierProvider<AuthNotifier, UserModel?>(
  AuthNotifier.new,
);

/// Convenience: true when user is authenticated.
final isLoggedInProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState.maybeWhen(
    data: (user) => user != null,
    orElse: () => false,
  );
});
