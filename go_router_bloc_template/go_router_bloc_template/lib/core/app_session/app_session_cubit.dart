import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/session/domain/repositories/session_repository.dart';
import '../../features/session/data/models/user_model.dart';
import 'app_session_state.dart';

class AppSessionCubit extends Cubit<AppSessionState> {
  AppSessionCubit({required this.sessionRepository}) : super(AppSessionState.uninitialized()) {
    initialize();
  }

  final SessionRepository sessionRepository;

  Future<void> initialize() async {
    final loggedIn = await sessionRepository.hasSession();
    final user = loggedIn ? await sessionRepository.getLocalUser() : null;
    emit(AppSessionState(isInitialized: true, isLoggedIn: loggedIn, user: user));
  }

  void setLoggedInUser(UserModel user) {
    emit(state.copyWith(isInitialized: true, isLoggedIn: true, user: user));
  }

  Future<void> logout() async {
    await sessionRepository.clearSession();
    emit(state.copyWith(isInitialized: true, isLoggedIn: false, clearUser: true));
  }
}
