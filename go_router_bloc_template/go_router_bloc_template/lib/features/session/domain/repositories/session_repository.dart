import '../../data/models/session_data.dart';
import '../../data/models/session_tokens.dart';
import '../../data/models/user_model.dart';

abstract class SessionRepository {
  Future<bool> hasSession();
  Future<UserModel?> getLocalUser();

  Future<SessionData> login({required String username, required String password});

  /// Attempt refresh; returns new tokens if refresh succeeded.
  Future<SessionTokens?> refreshIfPossible();

  Future<void> clearSession();
}
