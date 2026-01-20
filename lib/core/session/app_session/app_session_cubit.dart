import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router_bloc/core/storage/token_storage.dart';

import '../../storage/shared_prefs_token_storage.dart';
import 'app_session_state.dart';

class AppSessionCubit extends Cubit<AppSessionState> {
  AppSessionCubit({required this.tokenStorage})
    : super(AppSessionState.uninitialized()) {
    initialize();
  }

  final TokenStorage tokenStorage;

  /// Run once at startup.
  /// Later: read token from secure storage.
  Future<void> initialize() async {
    final tokens = await tokenStorage.readTokens();
    final isLoggedIn = tokens?.hasAccessToken ?? false;
     debugPrint("[AppSessionCubit] Loaded accessToken: ${tokens?.accessToken}");
    await Future.delayed(Duration(seconds: 2));
    emit(AppSessionState(isInitialized: true, isLoggedIn: isLoggedIn));
  }


  Future<void> saveTokens({required SessionTokens tokens}) async {
    await tokenStorage.saveTokens(tokens: tokens);
    emit(state.copyWith(isInitialized: true, isLoggedIn: tokens.hasAccessToken));
  }

  Future<void> clearTokens() async {
    await tokenStorage.clear();
    emit(state.copyWith(isInitialized: true, isLoggedIn: false));
  }
}
