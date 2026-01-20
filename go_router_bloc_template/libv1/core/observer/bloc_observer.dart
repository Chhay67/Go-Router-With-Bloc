import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SimpleBlocObserver extends BlocObserver {
  void _log(String msg) {
    if (!kDebugMode) return;
    // ignore: avoid_print
    print(msg);
  }

  @override
  void onEvent(Bloc bloc, Object? event) {
    super.onEvent(bloc, event);
    _log('[${bloc.runtimeType}] event: $event');
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    _log('[${bloc.runtimeType}] ${change.currentState} -> ${change.nextState}');
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    _log('[${bloc.runtimeType}] error: $error');
    super.onError(bloc, error, stackTrace);
  }
}