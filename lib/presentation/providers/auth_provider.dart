import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../../data/local/preferences_helper.dart';
import '../../domain/models/user_model.dart';

// ─── Base URL API Python ────────────────────────────────
// IP disesuaikan dengan environment test kamu:
// - Android Emulator : 'http://10.0.2.2:5000/api'
// - HP Fisik (POCO X6 Pro) : 'http://192.168.1.5:5000/api' (sesuai Wi-Fi laptop)
// - Windows / Chrome : 'http://localhost:5000/api'
const String kBaseApiUrl = 'http://192.168.1.5:5000/api';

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

  /// Melakukan Sign In ke Python Flask API
  Future<bool> signIn({required String email, required String password}) async {
    state = const AsyncLoading();

    try {
      final url = Uri.parse('$kBaseApiUrl/login');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,        // Fix: Kirim email
          'username': email,     // Fix: Kirim juga sebagai fallback username agar backend tidak gagal
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final String username = data['username'] ?? email.split('@').first;
        final int streak = (data['streak'] != null && data['streak']['current_streak'] != null)
            ? data['streak']['current_streak']
            : 0;

        // Simpan session ke SharedPreferences
        await PreferencesHelper.setLoggedIn(
          value: true,
          name: username,
          email: email,
        );
        await PreferencesHelper.setStreakCount(streak);

        final xp = await PreferencesHelper.getTotalXp();
        final lastActivity = await PreferencesHelper.getLastActivityDate();

        final user = UserModel(
          name: username,
          email: email,
          streakCount: streak,
          totalXp: xp,
          lastActivityDate: lastActivity,
        );

        // 🟢 Set state ke User (Router akan tahu user terautentikasi)
        state = AsyncData(user);
        return true;
      } else {
        // Login gagal (user tidak ditemukan / password salah)
        state = const AsyncData(null);
        return false;
      }
    } catch (e) {
      print("Error Auth API: $e");
      state = const AsyncData(null); // Jangan lempar AsyncError agar UI bisa handle ganti SnackBar
      return false;
    }
  }

  /// Melakukan Sign Up ke Python Flask API
  /// CATATAN: Tidak mengubah state auth (agar GoRouter tidak redirect user keluar dari /register)
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    // ⚠️ JANGAN set state = AsyncLoading() di sini!
    // Kalau diubah, _AuthRefreshNotifier akan fire dan GoRouter
    // akan redirect user keluar dari halaman /register sebelum proses selesai.

    try {
      final url = Uri.parse('$kBaseApiUrl/register');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'username': name,
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 201) {
        // Registrasi sukses — state TIDAK diubah (user harus login manual)
        return true;
      } else {
        // Registrasi gagal (misal: user/email sudah terdaftar)
        return false;
      }
    } catch (e) {
      print("Error Register API: $e");
      return false;
    }
  }

  /// Signs out the user
  Future<void> signOut() async {
    await PreferencesHelper.logout();
    state = const AsyncData(null);
  }

  /// Updates local user state after XP/streak changes.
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

final isLoggedInProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState.maybeWhen(
    data: (user) => user != null,
    orElse: () => false,
  );
});