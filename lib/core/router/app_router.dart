import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/providers/auth_provider.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/challenge/challenge_screen.dart';
import '../../presentation/screens/shell/main_shell.dart';

// ─────────────────────────────────────────────────────────────────
//  Route Names
// ─────────────────────────────────────────────────────────────────

class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String challenge = '/challenge';
  static const String profile = '/profile';
}

// ─────────────────────────────────────────────────────────────────
//  Refresh Notifier — triggers GoRouter to re-run redirect
//  whenever authProvider emits a new state.
// ─────────────────────────────────────────────────────────────────

class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen<AsyncValue<dynamic>>(authProvider, (_, __) {
      notifyListeners();
    });
  }
}

// ─────────────────────────────────────────────────────────────────
//  Router Provider
// ─────────────────────────────────────────────────────────────────

final routerProvider = Provider<GoRouter>((ref) {
  // Gunakan ref.read agar Router Instance TIDAK di-rebind/di-destroy setiap kali state auth berubah!
  final refreshNotifier = _AuthRefreshNotifier(ref);

  return GoRouter(
    initialLocation: AppRoutes.login,
    debugLogDiagnostics: kDebugMode, // Aktifkan log router saat debug mode

    // GoRouter akan mengeksekusi redirect setiap kali refreshNotifier memanggil notifyListeners()
    refreshListenable: refreshNotifier,

    // ── Redirect logic: guard protected routes ─────────────────
    redirect: (context, state) {
      // Ambil nilai authState terbaru secara manual dari ref
      final authState = ref.read(authProvider);

      final isLoggedIn = authState.maybeWhen(
        data: (user) => user != null,
        orElse: () => false,
      );

      final isLoadingAuth = authState is AsyncLoading;
      if (isLoadingAuth) return null; // jangan redirect jika sedang proses loading

      final isOnAuthRoute =
          state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;

      // Jika belum login dan mengakses halaman selain login/register -> lempar ke login
      if (!isLoggedIn && !isOnAuthRoute) return AppRoutes.login;

      // Jika SUDAH login dan posisi saat ini di login/register -> lempar ke home
      if (isLoggedIn && isOnAuthRoute) return AppRoutes.home;

      return null;
    },

    // ── Routes ─────────────────────────────────────────────────
    routes: [
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            name: 'home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.challenge,
            name: 'challenge',
            builder: (context, state) => const ChallengeScreen(),
          ),
        ],
      ),
    ],
  );
});