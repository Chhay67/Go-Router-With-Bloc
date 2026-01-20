import 'package:dio/dio.dart';

import '../../../../network/dio_client.dart';
import '../models/session_data.dart';
import '../models/session_tokens.dart';
import '../models/user_model.dart';
import 'session_remote_data_source.dart';

class SessionRemoteDataSourceImpl implements SessionRemoteDataSource {
  SessionRemoteDataSourceImpl({required this.client});

  final DioClient client;

  @override
  Future<SessionData> login({required String username, required String password}) async {
    final res = await client.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'username': username, 'password': password},
      options: Options(contentType: Headers.jsonContentType),
    );

    final json = res.data ?? <String, dynamic>{};

    final tokenJson = (json['token'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    final userJson = (json['data'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};

    // If roles are outside the user block, merge for UserModel parser
    final rolesRaw = json['roles'] ?? json['role'];
    if (rolesRaw != null) {
      userJson['roles'] = rolesRaw;
    }

    final tokens = SessionTokens.fromJson(tokenJson);
    final user = UserModel.fromJson(userJson);

    return SessionData(tokens: tokens, user: user);
  }

  @override
  Future<Map<String, dynamic>> refresh({required String refreshToken}) async {
    final res = await client.post<Map<String, dynamic>>(
      '/auth/refresh',
      data: {'refresh_token': refreshToken},
      options: Options(contentType: Headers.jsonContentType),
    );
    return res.data ?? <String, dynamic>{};
  }
}
