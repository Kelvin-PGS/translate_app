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
//  Router Provider
// ─────────────────────────────────────────────────────────────────

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: AppRoutes.login,
    debugLogDiagnostics: false,

    // ── Redirect logic: guard protected routes ─────────────────
    redirect: (context, state) {
      final isLoggedIn = authState.maybeWhen(
        data: (user) => user != null,
        orElse: () => false,
      );

      final isLoadingAuth = authState is AsyncLoading;
      if (isLoadingAuth) return null; // let splash handle it

      final isOnAuthRoute =
          state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;

      if (!isLoggedIn && !isOnAuthRoute) return AppRoutes.login;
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
