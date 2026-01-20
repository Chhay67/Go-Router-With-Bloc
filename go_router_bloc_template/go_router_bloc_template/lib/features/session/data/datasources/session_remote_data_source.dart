import '../models/session_data.dart';

abstract class SessionRemoteDataSource {
  Future<SessionData> login({required String username, required String password});

  /// Returns new tokens from refresh endpoint.
  Future<Map<String, dynamic>> refresh({required String refreshToken});
}
