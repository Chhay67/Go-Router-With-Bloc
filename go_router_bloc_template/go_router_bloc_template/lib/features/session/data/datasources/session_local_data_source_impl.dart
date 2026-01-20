import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/session_tokens.dart';
import '../models/user_model.dart';
import 'session_local_data_source.dart';

class SessionLocalDataSourceImpl implements SessionLocalDataSource {
  SessionLocalDataSourceImpl({required this.prefs});

  final SharedPreferences prefs;

  static const _kAccessTokenKey = 'access_token';
  static const _kRefreshTokenKey = 'refresh_token';
  static const _kUserJsonKey = 'user_json';

  @override
  Future<void> saveTokens(SessionTokens tokens) async {
    await prefs.setString(_kAccessTokenKey, tokens.accessToken);
    await prefs.setString(_kRefreshTokenKey, tokens.refreshToken);
  }

  @override
  Future<SessionTokens?> readTokens() async {
    final access = prefs.getString(_kAccessTokenKey) ?? '';
    final refresh = prefs.getString(_kRefreshTokenKey) ?? '';

    if (access.isEmpty && refresh.isEmpty) return null;
    return SessionTokens(accessToken: access, refreshToken: refresh);
  }

  @override
  Future<void> clearTokens() async {
    await prefs.remove(_kAccessTokenKey);
    await prefs.remove(_kRefreshTokenKey);
  }

  @override
  Future<void> saveUser(UserModel user) async {
    await prefs.setString(_kUserJsonKey, jsonEncode(user.toJson()));
  }

  @override
  Future<UserModel?> readUser() async {
    final raw = prefs.getString(_kUserJsonKey);
    if (raw == null || raw.isEmpty) return null;

    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return UserModel.fromJson(decoded);
    return null;
  }

  @override
  Future<void> clearUser() async {
    await prefs.remove(_kUserJsonKey);
  }
}
