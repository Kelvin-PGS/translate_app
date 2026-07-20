import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/date_utils.dart';
import '../../data/local/preferences_helper.dart';
import 'auth_provider.dart';

// ─────────────────────────────────────────────────────────────────
//  Streak State Model
// ─────────────────────────────────────────────────────────────────

class StreakState {
  const StreakState({
    this.streakCount = 0,
    this.totalXp = 0,
    this.lastActivityDate,
    this.lastUpdateMessage,
  });

  final int streakCount;
  final int totalXp;
  final String? lastActivityDate; // ISO date string "YYYY-MM-DD"
  final String? lastUpdateMessage; // Feedback message after update

  StreakState copyWith({
    int? streakCount,
    int? totalXp,
    String? lastActivityDate,
    String? lastUpdateMessage,
  }) {
    return StreakState(
      streakCount: streakCount ?? this.streakCount,
      totalXp: totalXp ?? this.totalXp,
      lastActivityDate: lastActivityDate ?? this.lastActivityDate,
      lastUpdateMessage: lastUpdateMessage ?? this.lastUpdateMessage,
    );
  }

  @override
  String toString() =>
      'StreakState(streak: $streakCount, xp: $totalXp, lastActivity: $lastActivityDate)';
}

// ─────────────────────────────────────────────────────────────────
//  Streak Notifier — Core Game Logic
// ─────────────────────────────────────────────────────────────────

/// Manages XP and Streak state with daily challenge tracking.
///
/// ## Streak Rules:
/// 1. User completes a challenge today → no update if already done today.
/// 2. User completes a challenge after 1 day gap (yesterday → today) → streak +1.
/// 3. User completes a challenge after >1 day gap → streak resets to 1.
/// 4. First ever completion → streak = 1.
class StreakNotifier extends Notifier<StreakState> {
  @override
  StreakState build() {
    // Load initial values asynchronously
    _loadFromStorage();
    return const StreakState();
  }

  Future<void> _loadFromStorage() async {
    final streak = await PreferencesHelper.getStreakCount();
    final xp = await PreferencesHelper.getTotalXp();
    final lastActivity = await PreferencesHelper.getLastActivityDate();

    state = StreakState(
      streakCount: streak,
      totalXp: xp,
      lastActivityDate: lastActivity,
    );
  }

  // ─────────────────────────────────────────────────────────────

  /// Called when user completes a challenge. Awards +[xpAmount] XP
  /// and updates the streak according to the daily logic.
  ///
  /// Returns a message describing what happened for UI feedback.
  Future<String> updateXpAndStreak({int xpAmount = 10}) async {
    final today = AppDateUtils.todayIso();
    final lastActivity = state.lastActivityDate;

    String message;
    int newStreak = state.streakCount;

    if (lastActivity == null) {
      // ── First ever activity ─────────────────────────────────
      newStreak = 1;
      message = '🎉 First challenge complete! Streak started!';
    } else if (AppDateUtils.isToday(lastActivity)) {
      // ── Already completed today — XP only, no streak change ─
      message = '⚡ +$xpAmount XP earned!';
      // Only update XP, don't increment streak
      final newXp = state.totalXp + xpAmount;
      await PreferencesHelper.setTotalXp(newXp);

      state = state.copyWith(
        totalXp: newXp,
        lastUpdateMessage: message,
      );

      // Sync to auth provider
      ref.read(authProvider.notifier).updateUserStats(
        xp: newXp,
        streak: newStreak,
        lastActivityDate: lastActivity,
      );

      return message;
    } else {
      // ── Calculate day gap ───────────────────────────────────
      final lastDate = AppDateUtils.parseDate(lastActivity);
      final dayGap = AppDateUtils.daysBetween(DateTime.now(), lastDate);

      if (dayGap == 1) {
        // ── Consecutive day — increment streak ─────────────────
        newStreak = state.streakCount + 1;
        message = '🔥 Streak extended to $newStreak days!';
      } else {
        // ── Missed day(s) — reset streak ───────────────────────
        newStreak = 1;
        message = '💪 Streak reset. New streak: 1 day!';
      }
    }

    final newXp = state.totalXp + xpAmount;

    // Persist to storage
    await PreferencesHelper.setStreakCount(newStreak);
    await PreferencesHelper.setTotalXp(newXp);
    await PreferencesHelper.setLastActivityDate(today);

    state = state.copyWith(
      streakCount: newStreak,
      totalXp: newXp,
      lastActivityDate: today,
      lastUpdateMessage: message,
    );

    // Sync updated values back to AuthNotifier so header updates too
    ref.read(authProvider.notifier).updateUserStats(
      xp: newXp,
      streak: newStreak,
      lastActivityDate: today,
    );

    return message;
  }

  /// Clears the last update message (after showing snackbar/toast).
  void clearMessage() {
    state = state.copyWith(lastUpdateMessage: null);
  }

  /// Force-reloads streak data from storage (useful after sign in).
  Future<void> reload() async {
    await _loadFromStorage();
  }
}

// ─── Provider ────────────────────────────────────────────────────

final streakProvider = NotifierProvider<StreakNotifier, StreakState>(
  StreakNotifier.new,
);
