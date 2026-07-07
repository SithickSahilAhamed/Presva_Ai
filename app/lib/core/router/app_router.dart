import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../auth/auth_state.dart';
import '../auth/current_user_provider.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/role_select_screen.dart';
import '../../features/parent/presentation/parent_dashboard_screen.dart';
import '../../features/parent/presentation/register_child_screen.dart';
import '../../features/child/presentation/child_home_screen.dart';

part 'app_router.g.dart';

/// Notifies go_router to re-run [redirect] whenever any of the auth/user/
/// active-child providers change.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(authStateProvider, (_, __) => notifyListeners());
    ref.listen(currentUserProvider, (_, __) => notifyListeners());
    ref.listen(activeChildProvider, (_, __) => notifyListeners());
  }
}

@Riverpod(keepAlive: true)
GoRouter appRouter(AppRouterRef ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final authAsync = ref.read(authStateProvider);

      if (authAsync.isLoading) return '/splash';

      final firebaseUser = authAsync.valueOrNull;
      if (firebaseUser == null) {
        return location == '/login' ? null : '/login';
      }

      final currentUserAsync = ref.read(currentUserProvider);
      if (currentUserAsync.isLoading) return '/splash';

      final appUser = currentUserAsync.valueOrNull;
      if (appUser == null) {
        // Firebase-authed but backend registration hasn't completed yet.
        // The login screen triggers registration right after sign-in; this
        // is a brief transitional state.
        return '/splash';
      }

      if (location == '/login' || location == '/splash') {
        return '/role-select';
      }

      if (location.startsWith('/child') && ref.read(activeChildProvider) == null) {
        return '/role-select';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/role-select', builder: (context, state) => const RoleSelectScreen()),
      GoRoute(
        path: '/parent',
        builder: (context, state) => const ParentDashboardScreen(),
        routes: [
          GoRoute(
            path: 'register-child',
            builder: (context, state) => const RegisterChildScreen(),
          ),
        ],
      ),
      GoRoute(path: '/child', builder: (context, state) => const ChildHomeScreen()),
    ],
  );
}
