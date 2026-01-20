import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_bloc.dart';
import '../core/app_session/app_session_cubit.dart';
import '../core/auth/user_role.dart';
import '../pages/admin_page.dart';
import '../pages/dashboard_page.dart';
import '../pages/error_page.dart';
import '../pages/login_page.dart';
import '../pages/product_detail_page.dart';
import '../pages/product_page.dart';
import '../pages/splash_page.dart';
import '../pages/unauthorized_page.dart';
import '../service_locator.dart';
import 'guards/app_guards.dart';
import 'routes.dart';
import 'util/base_go_route.dart';
import 'util/go_router_refresh_stream.dart';
import 'util/route_observer.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> rootNavKey = GlobalKey<NavigatorState>();

  static GoRouter get router => _router;

  static final GoRouter _router = GoRouter(
    navigatorKey: rootNavKey,
    debugLogDiagnostics: true,
    observers: [AppRouterObserver()],
    initialLocation: Routes.splash.path,
    refreshListenable: GoRouterRefreshStream(serviceLocator<AppSessionCubit>().stream),
    errorBuilder: (context, state) => AppErrorPage(
      location: state.uri.toString(),
      error: state.error,
    ),
    routes: [
      BaseGoRoute(
        path: Routes.splash.path,
        name: Routes.splash.name,
        guards: [splashGuard],
        builder: (context, state) => const SplashPage(),
      ),
      BaseGoRoute(
        path: Routes.login.path,
        name: Routes.login.name,
        guards: [guestOnlyGuard],
        builder: (context, state) {
          return BlocProvider(
            create: (_) => serviceLocator<AuthBloc>(),
            child: const LoginPage(),
          );
        },
      ),
      BaseGoRoute(
        path: Routes.dashboard.path,
        name: Routes.dashboard.name,
        builder: (context, state) => const DashboardPage(),
      ),
      BaseGoRoute(
        path: Routes.unauthorized.path,
        name: Routes.unauthorized.name,
        builder: (context, state) => const UnauthorizedPage(),
      ),
      BaseGoRoute(
        path: Routes.admin.path,
        name: Routes.admin.name,
        guards: [
          authGuard,
          roleGuard(requiredRoles: const [UserRole.admin]),
        ],
        builder: (context, state) => const AdminPage(),
      ),
      BaseGoRoute(
        path: Routes.product.path,
        name: Routes.product.name,
        guards: [authGuard],
        builder: (context, state) => const ProductPage(),
        routes: [
          BaseGoRoute(
            path: ':id',
            name: Routes.productDetail.name,
            builder: (context, state) {
              final id = state.pathParameters['id'] ?? '';
              final tab = state.uri.queryParameters['tab'] ?? 'default';
              return ProductDetailPage(id: id, tab: tab);
            },
          ),
        ],
      ),
    ],
  );
}
