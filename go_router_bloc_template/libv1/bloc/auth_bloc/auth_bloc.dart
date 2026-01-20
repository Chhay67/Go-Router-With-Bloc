import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router_bloc/bloc/app_loading_cubit/app_loading_helper.dart';

import '../../core/session/app_session/app_session_cubit.dart';
import '../../core/storage/shared_prefs_token_storage.dart';


part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this.sessionCubit}) :super(AuthInitial()) {
    on<AuthLoginEvent>(_onLogin);
    on<AuthLogoutEvent>(_onLogout);
  }

  final AppSessionCubit sessionCubit;

  Future<void> _onLogin(AuthLoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      showLoading();

      await Future.delayed(Duration(seconds: 2));
      final accessToken = 'access_${DateTime.now().millisecondsSinceEpoch}';
      final refreshToken = 'refresh_${DateTime.now().millisecondsSinceEpoch}';
      debugPrint("[AuthBloc] Generated fake accessToken: $accessToken");
      debugPrint("[AuthBloc] Generated fake refreshToken: $refreshToken");
      final tokens = SessionTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );

      await sessionCubit.saveTokens(tokens: tokens);

      emit(AuthSuccess());
    } catch (e) {
      emit(AuthFailure(message: e.toString()));
    } finally{
      hideLoading();
    }
  }

  Future<void> _onLogout(AuthLogoutEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      showLoading();
      await Future.delayed(Duration(seconds: 2));
      await sessionCubit.clearTokens();
      emit(AuthSuccess());
    } catch (e) {
      emit(AuthFailure(message: e.toString()));
    }finally{
      hideLoading();
    }
  }
}
