import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/signup_screen.dart';
import '../features/auth/presentation/screens/password_reset_screen.dart';
import '../features/auth/presentation/screens/role_selection_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/property/presentation/widgets/main_navigation.dart';
import '../features/property/presentation/screens/create_property_screen.dart';
import '../features/property/presentation/screens/join_property_screen.dart';
import '../features/auth/presentation/screens/profile_screen.dart';

// Route names
class Routes {
  static const String splash = '/';
  static const String roleSelection = '/role-selection';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String passwordReset = '/password-reset';
  static const String home = '/home';
  static const String propertySetup = '/property-setup';
  static const String propertyJoin = '/property-join';
  static const String profile = '/profile';
}

// Router Provider
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: Routes.splash,
    redirect: (context, state) {
      final isAuthStateLoading = authState.isLoading;
      final isAuthenticated = authState.value != null;

      final isOnSplash = state.matchedLocation == Routes.splash;
      final isOnAuth = state.matchedLocation == Routes.login ||
          state.matchedLocation == Routes.signup ||
          state.matchedLocation == Routes.passwordReset ||
          state.matchedLocation == Routes.roleSelection;

      // Show splash while checking auth state
      if (isAuthStateLoading && !isOnSplash) {
        return Routes.splash;
      }

      // If authenticated and on auth screens, redirect to home
      if (isAuthenticated && isOnAuth) {
        return Routes.home;
      }

      // If not authenticated and not on auth screens, redirect to role selection
      if (!isAuthStateLoading && !isAuthenticated && !isOnAuth && !isOnSplash) {
        return Routes.roleSelection;
      }

      return null; // No redirect needed
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.roleSelection,
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: Routes.login,
        builder: (context, state) {
          final role = state.uri.queryParameters['role'] ?? 'tenant';
          return LoginScreen(role: role);
        },
      ),
      GoRoute(
        path: Routes.signup,
        builder: (context, state) {
          final role = state.uri.queryParameters['role'] ?? 'tenant';
          return SignupScreen(role: role);
        },
      ),
      GoRoute(
        path: Routes.passwordReset,
        builder: (context, state) => const PasswordResetScreen(),
      ),
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const MainNavigationScreen(),
      ),
      GoRoute(
        path: Routes.propertySetup,
        builder: (context, state) => const CreatePropertyScreen(),
      ),
      GoRoute(
        path: Routes.propertyJoin,
        builder: (context, state) => const JoinPropertyScreen(),
      ),
      GoRoute(
        path: Routes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.matchedLocation}'),
      ),
    ),
  );
});
