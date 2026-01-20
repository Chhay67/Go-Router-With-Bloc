import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppRouterObserver extends NavigatorObserver {
  void _log(String event, Route<dynamic>? route, Route<dynamic>? previousRoute) {
    if (!kDebugMode) return;
    debugPrint('[Router][$event] current=${route?.settings.name} prev=${previousRoute?.settings.name}');
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _log('PUSH', route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _log('POP', route, previousRoute);
  }
}
