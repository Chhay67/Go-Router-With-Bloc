import '../models/session_data.dart';
import '../models/session_tokens.dart';
import '../models/user_model.dart';
import 'session_remote_data_source.dart';

class SessionRemoteDataSourceFake implements SessionRemoteDataSource {
  @override
  Future<SessionData> login({required String username, required String password}) async {
    // Simulate network
    await Future.delayed(const Duration(seconds: 2));

    final tokens = SessionTokens(
      accessToken: 'access_${DateTime.now().millisecondsSinceEpoch}',
      refreshToken: 'refresh_${DateTime.now().millisecondsSinceEpoch}',
    );

    final user = UserModel(
      id: '1',
      name: username.isEmpty ? 'Demo User' : username,
      email: 'demo@example.com',
      rolesApi: const ['USER'],
    );

    return SessionData(tokens: tokens, user: user);
  }

  @override
  Future<Map<String, dynamic>> refresh({required String refreshToken}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return {
      'access_token': 'access_${DateTime.now().millisecondsSinceEpoch}',
      'refresh_token': refreshToken,
    };
  }
}
