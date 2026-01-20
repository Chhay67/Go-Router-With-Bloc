import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

  class AppRouterObserver extends NavigatorObserver {
    String _routeLabel(Route<dynamic>? route) {
      if (route == null) return 'null';

      final name = route.settings.name;
      final args = route.settings.arguments;

      final type = route.runtimeType.toString();
      if (name != null && name.isNotEmpty) {
        return args == null ? name : '$name args=$args';
      }
      return type; // fallback
    }

    void _log(String event, Route<dynamic>? route, Route<dynamic>? previousRoute) {
      if (!kDebugMode) return;
      debugPrint(
        '[Router][$event] current=${_routeLabel(route)} | previous=${_routeLabel(previousRoute)}',
      );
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

    @override
    void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
      super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
      _log('REPLACE', newRoute, oldRoute);
    }

    @override
    void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
      super.didRemove(route, previousRoute);
      _log('REMOVE', route, previousRoute);
    }
  }
