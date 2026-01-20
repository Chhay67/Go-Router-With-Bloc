import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

typedef Guard = FutureOr<String?> Function(BuildContext context, GoRouterState state);

FutureOr<String?> redirectGuards(
  BuildContext context,
  GoRouterState state,
  List<Guard> guards,
) async {
  for (final guard in guards) {
    final result = await guard(context, state);
    if (result != null) return result;
  }
  return null;
}
