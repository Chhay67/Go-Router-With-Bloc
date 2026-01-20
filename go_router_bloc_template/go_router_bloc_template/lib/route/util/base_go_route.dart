import 'package:go_router/go_router.dart';

import 'redirect_guards.dart';

class BaseGoRoute extends GoRoute {
  BaseGoRoute({
    required super.path,
    required super.name,
    required super.builder,
    super.pageBuilder,
    List<Guard> guards = const [],
    super.routes,
    super.parentNavigatorKey,
    super.caseSensitive,
    super.onExit,
  }) : super(
          redirect: guards.isEmpty ? null : (context, state) => redirectGuards(context, state, guards),
        );
}
