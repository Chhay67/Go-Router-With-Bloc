import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:go_router_bloc/pages/dashboard_page.dart';
import 'package:go_router_bloc/route/routes.dart';
import 'package:go_router_bloc/route/util/app_error_page.dart';
import 'package:go_router_bloc/route/util/base_go_route.dart';
import 'package:go_router_bloc/route/util/refresh_listenable.dart';
import 'package:go_router_bloc/route/util/route_observer.dart';
import 'package:go_router_bloc/route/util/unauthorized_page.dart';
import '../core/session/app_session/app_session_cubit.dart';
import '../pages/login_page.dart';
import '../pages/product_detail_page.dart';
import '../pages/products_page.dart';
import '../pages/splash_page.dart';
import '../service_locator.dart';
import 'guards.dart';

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
    routes: [
      BaseGoRoute(
        path: Routes.splash.path,
        name: Routes.splash.name,
        guards:  [splashGuard],
        builder: (context, state) => const SplashPage(),
      ),

      BaseGoRoute(
        path: Routes.login.path,
        name: Routes.login.name,
        guards:  [guestOnlyGuard],
        builder: (context, state) => LoginPage(),
      ),
      BaseGoRoute(
        path: Routes.dashboard.path,
        name: Routes.dashboard.name,
        guards: const [],
        builder: (context, state) => const DashboardPage(),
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
      BaseGoRoute(
        path: Routes.unauthorized.path,
        name: Routes.unauthorized.name,
        guards: const [],
        builder: (context, state) => const UnauthorizedPage(),
      ),
    ],
    errorBuilder: (context, state) {
      return AppErrorPage(
        location: state.uri.toString(),
        error: state.error,
      );
    },
  );
}
