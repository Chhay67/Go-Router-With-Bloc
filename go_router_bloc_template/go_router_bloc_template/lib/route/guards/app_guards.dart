import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_session/app_session_cubit.dart';
import '../../core/auth/user_role.dart';
import '../../features/session/data/datasources/session_local_data_source.dart';
import '../../service_locator.dart';
import '../routes.dart';
import '../util/redirect_guards.dart';

FutureOr<String?> splashGuard(BuildContext context, GoRouterState state) {
  final session = serviceLocator<AppSessionCubit>().state;
  if (!session.isInitialized) return null;
  return Routes.dashboard.path;
}

FutureOr<String?> authGuard(BuildContext context, GoRouterState state) {
  final session = serviceLocator<AppSessionCubit>().state;

  if (!session.isInitialized) return Routes.splash.path;

  if (!session.isLoggedIn) {
    final from = Uri.encodeComponent(state.uri.toString());
    return '${Routes.login.path}?from=$from';
  }

  return null;
}

String? _safeFrom(GoRouterState state) {
  final raw = state.uri.queryParameters['from'];
  if (raw == null || raw.isEmpty) return null;

  final decoded = Uri.decodeComponent(raw);
  if (!decoded.startsWith('/')) return null;
  if (decoded == Routes.login.path || decoded == Routes.splash.path) return null;

  return decoded;
}

FutureOr<String?> guestOnlyGuard(BuildContext context, GoRouterState state) {
  final session = serviceLocator<AppSessionCubit>().state;

  if (!session.isInitialized) return Routes.splash.path;

  if (session.isLoggedIn) {
    return _safeFrom(state) ?? Routes.dashboard.path;
  }

  return null;
}

Guard roleGuard({required List<UserRole> requiredRoles}) {
  return (BuildContext context, GoRouterState state) async {
    if (requiredRoles.isEmpty) return null;

    // Prefer roles from in-memory session user
    final session = serviceLocator<AppSessionCubit>().state;
    final rolesApi = session.user?.rolesApi;

    Set<UserRole> userRoles;

    if (rolesApi != null) {
      userRoles = rolesApi.map(UserRole.parse).whereType<UserRole>().toSet();
    } else {
      // Fallback: read user from local storage
      final local = serviceLocator<SessionLocalDataSource>();
      final user = await local.readUser();
      userRoles = (user?.rolesApi ?? const <String>[])
          .map(UserRole.parse)
          .whereType<UserRole>()
          .toSet();
    }

    final allowed = requiredRoles.any(userRoles.contains);
    if (allowed) return null;

    return Routes.unauthorized.path;
  };
}
