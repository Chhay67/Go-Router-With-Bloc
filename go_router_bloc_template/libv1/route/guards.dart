import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:go_router_bloc/route/routes.dart';

import '../../service_locator.dart';
import '../core/session/app_session/app_session_cubit.dart';

FutureOr<String?> splashGuard(BuildContext context, GoRouterState state) {
  final session = serviceLocator<AppSessionCubit>().state;

  // stay on splash until initialization finished
  if (!session.isInitialized) return null;

  // your rule: dashboard is public even if logged out
  return Routes.dashboard.path;
}

/// Protect routes: user must be logged in.
FutureOr<String?> authGuard(BuildContext context, GoRouterState state) {
  final session = serviceLocator<AppSessionCubit>().state;

  // not ready yet -> stay on splash
  if (!session.isInitialized) return Routes.splash.path;

  // not logged in -> go login and keep "from"
  if (!session.isLoggedIn) {
    final from = Uri.encodeComponent(state.uri.toString());
    if(kDebugMode) debugPrint('authGuard: redirecting to login from=$from');
    return '${Routes.login.path}?from=$from';
  }

  return null; // allow
}

// ✅ helper: safely read and validate `from`
String? _safeFrom(GoRouterState state) {
  final raw = state.uri.queryParameters['from'];
  if (raw == null || raw.isEmpty) return null;

  final decoded = Uri.decodeComponent(raw);

  // only allow internal paths (avoid weird external redirects)
  if (!decoded.startsWith('/')) return null;

  // avoid loop back to login/splash
  if (decoded == Routes.login.path || decoded == Routes.splash.path) return null;

  return decoded;
}

/// Login/Register pages: only for guests.
/// If already logged in, redirect to `from` if provided, else dashboard.
FutureOr<String?> guestOnlyGuard(BuildContext context, GoRouterState state) {
  final session = serviceLocator<AppSessionCubit>().state;

  if (!session.isInitialized) return Routes.splash.path;

  if (session.isLoggedIn) {
    final from = _safeFrom(state);
    debugPrint('guestOnlyGuard: logged in, redirecting to ${from ?? Routes.dashboard.path}');
    return from ?? Routes.dashboard.path;
  }

  return null; // allow
}
