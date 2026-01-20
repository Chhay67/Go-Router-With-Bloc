import 'package:go_router/go_router.dart';
import 'package:go_router_bloc/route/util/redirect_guards.dart';

import 'guard_types.dart';

class BaseGoRoute extends GoRoute{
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
      redirect: guards.isEmpty ? null : (context, state) => redirectGuards(context, state,  guards),
  ) ;

}

