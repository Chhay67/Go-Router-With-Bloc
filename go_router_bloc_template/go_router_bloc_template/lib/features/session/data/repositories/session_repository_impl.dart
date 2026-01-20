import '../../domain/repositories/session_repository.dart';
import '../datasources/session_local_data_source.dart';
import '../datasources/session_remote_data_source.dart';
import '../models/session_data.dart';
import '../models/session_tokens.dart';
import '../models/user_model.dart';

class SessionRepositoryImpl implements SessionRepository {
  SessionRepositoryImpl({required this.local, required this.remote});

  final SessionLocalDataSource local;
  final SessionRemoteDataSource remote;

  @override
  Future<bool> hasSession() async {
    final tokens = await local.readTokens();
    return tokens?.hasAccessToken ?? false;
  }

  @override
  Future<UserModel?> getLocalUser() => local.readUser();

  @override
  Future<SessionData> login({required String username, required String password}) async {
    final session = await remote.login(username: username, password: password);

    await local.saveTokens(session.tokens);
    await local.saveUser(session.user);

    return session;
  }

  @override
  Future<SessionTokens?> refreshIfPossible() async {
    final tokens = await local.readTokens();
    final refresh = tokens?.refreshToken ?? '';
    if (refresh.isEmpty) return null;

    final json = await remote.refresh(refreshToken: refresh);
    final newAccess = (json['access_token'] ?? json['accessToken'] ?? '').toString();
    final newRefresh = (json['refresh_token'] ?? json['refreshToken'] ?? '').toString();

    if (newAccess.isEmpty) return null;

    final updated = SessionTokens(
      accessToken: newAccess,
      refreshToken: newRefresh.isEmpty ? refresh : newRefresh,
    );

    await local.saveTokens(updated);
    return updated;
  }

  @override
  Future<void> clearSession() async {
    await local.clearTokens();
    await local.clearUser();
  }
}
