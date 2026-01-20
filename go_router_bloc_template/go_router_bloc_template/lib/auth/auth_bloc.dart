import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../bloc/app_loading_cubit/app_loading_helper.dart';
import '../core/app_session/app_session_cubit.dart';
import '../features/session/domain/repositories/session_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this.sessionRepository, required this.sessionCubit}) : super(AuthInitial()) {
    on<AuthLoginEvent>(_onLogin);
    on<AuthLogoutEvent>(_onLogout);
  }

  final SessionRepository sessionRepository;
  final AppSessionCubit sessionCubit;

  Future<void> _onLogin(AuthLoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      showLoading();

      final session = await sessionRepository.login(
        username: event.username,
        password: event.password,
      );

      // Provide user to app session
      sessionCubit.setLoggedInUser(session.user);

      emit(AuthSuccess());
    } catch (e) {
      emit(AuthFailure(message: e.toString()));
    } finally {
      hideLoading();
    }
  }

  Future<void> _onLogout(AuthLogoutEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      showLoading();
      await sessionCubit.logout();
      emit(AuthSuccess());
    } catch (e) {
      emit(AuthFailure(message: e.toString()));
    } finally {
      hideLoading();
    }
  }
}
