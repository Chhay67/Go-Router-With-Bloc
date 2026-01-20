import '../models/session_tokens.dart';
import '../models/user_model.dart';

abstract class SessionLocalDataSource {
  Future<void> saveTokens(SessionTokens tokens);
  Future<SessionTokens?> readTokens();
  Future<void> clearTokens();

  Future<void> saveUser(UserModel user);
  Future<UserModel?> readUser();
  Future<void> clearUser();
}
