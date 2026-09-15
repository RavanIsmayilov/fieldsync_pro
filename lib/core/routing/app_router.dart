import 'package:fieldsync_pro/app/splash_screen.dart';
import 'package:fieldsync_pro/core/routing/app_shell_screen.dart';
import 'package:fieldsync_pro/features/authentication/application/auth_providers.dart';
import 'package:fieldsync_pro/features/authentication/application/auth_state.dart';
import 'package:fieldsync_pro/features/authentication/presentation/screens/login_screen.dart';
import 'package:fieldsync_pro/features/customers/presentation/screens/customer_detail_screen.dart';
import 'package:fieldsync_pro/features/customers/presentation/screens/customer_list_screen.dart';
import 'package:fieldsync_pro/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:fieldsync_pro/features/map/presentation/screens/map_screen.dart';
import 'package:fieldsync_pro/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:fieldsync_pro/features/profile/presentation/screens/profile_screen.dart';
import 'package:fieldsync_pro/features/settings/presentation/screens/about_screen.dart';
import 'package:fieldsync_pro/features/settings/presentation/screens/settings_screen.dart';
import 'package:fieldsync_pro/features/signature/presentation/screens/signature_capture_screen.dart';
import 'package:fieldsync_pro/features/sync_center/presentation/screens/conflict_resolution_screen.dart';
import 'package:fieldsync_pro/features/sync_center/presentation/screens/sync_center_screen.dart';
import 'package:fieldsync_pro/features/work_orders/presentation/screens/work_order_detail_screen.dart';
import 'package:fieldsync_pro/features/work_orders/presentation/screens/work_orders_list_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

Page<void> _instantPage(Widget child, GoRouterState state) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    transitionsBuilder: (context, animation, secondaryAnimation, child) => child,
  );
}

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: _AuthListenable(ref),
    redirect: (context, state) {
      final AuthState authState = ref.read(authControllerProvider);
      final bool isAtSplash = state.matchedLocation == '/splash';
      final bool isLoggingIn = state.matchedLocation == '/login';

      if (authState is AuthUnknown) {
        return isAtSplash ? null : '/splash';
      }
      if (authState is! AuthAuthenticated && !isLoggingIn) {
        return '/login';
      }
      if (authState is AuthAuthenticated && (isLoggingIn || isAtSplash)) {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/notifications',
        pageBuilder: (context, state) => _instantPage(const NotificationsScreen(), state),
      ),
      GoRoute(
        path: '/customers',
        pageBuilder: (context, state) => _instantPage(const CustomerListScreen(), state),
      ),
      GoRoute(
        path: '/customers/:id',
        pageBuilder: (context, state) =>
            _instantPage(CustomerDetailScreen(customerId: state.pathParameters['id']!), state),
      ),
      GoRoute(path: '/settings', pageBuilder: (context, state) => _instantPage(const SettingsScreen(), state)),
      GoRoute(path: '/settings/about', pageBuilder: (context, state) => _instantPage(const AboutScreen(), state)),
      GoRoute(
        path: '/work-orders/:id',
        pageBuilder: (context, state) =>
            _instantPage(WorkOrderDetailScreen(workOrderId: state.pathParameters['id']!), state),
      ),
      GoRoute(
        path: '/work-orders/:id/signature',
        pageBuilder: (context, state) =>
            _instantPage(SignatureCaptureScreen(workOrderId: state.pathParameters['id']!), state),
      ),
      GoRoute(
        path: '/sync-center/conflicts/:id',
        pageBuilder: (context, state) =>
            _instantPage(ConflictResolutionScreen(conflictId: state.pathParameters['id']!), state),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShellScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/dashboard', builder: (context, state) => const DashboardScreen())]),
          StatefulShellBranch(
            routes: [GoRoute(path: '/work-orders', builder: (context, state) => const WorkOrdersListScreen())],
          ),
          StatefulShellBranch(routes: [GoRoute(path: '/map', builder: (context, state) => const MapScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/sync-center', builder: (context, state) => const SyncCenterScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen())]),
        ],
      ),
    ],
  );
});

class _AuthListenable extends ChangeNotifier {
  _AuthListenable(this._ref) {
    _ref.listen<AuthState>(authControllerProvider, (previous, next) => notifyListeners());
  }

  final Ref _ref;
}
