import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

typedef Guard = FutureOr<String?> Function(
  BuildContext context,
  GoRouterState state,
);
