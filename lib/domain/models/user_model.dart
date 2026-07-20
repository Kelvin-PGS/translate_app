/// Represents an authenticated user's local profile data.
class UserModel {
  const UserModel({
    required this.name,
    required this.email,
    this.avatarUrl,
    this.streakCount = 0,
    this.totalXp = 0,
    this.lastActivityDate,
  });

  final String name;
  final String email;
  final String? avatarUrl;
  final int streakCount;
  final int totalXp;
  final String? lastActivityDate; // ISO 8601 date string e.g. "2025-06-20"

  // Computed level based on XP
  int get level => (totalXp / 100).floor() + 1;

  // XP needed to reach next level
  int get xpToNextLevel => (level * 100) - totalXp;

  // XP progress in current level (0.0 to 1.0)
  double get levelProgress {
    final xpInLevel = totalXp % 100;
    return xpInLevel / 100;
  }

  /// Greeting based on time of day
  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  /// First name only
  String get firstName => name.split(' ').first;

  UserModel copyWith({
    String? name,
    String? email,
    String? avatarUrl,
    int? streakCount,
    int? totalXp,
    String? lastActivityDate,
  }) {
    return UserModel(
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      streakCount: streakCount ?? this.streakCount,
      totalXp: totalXp ?? this.totalXp,
      lastActivityDate: lastActivityDate ?? this.lastActivityDate,
    );
  }

  @override
  String toString() =>
      'UserModel(name: $name, email: $email, streak: $streakCount, xp: $totalXp)';
}
