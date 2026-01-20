import 'package:shared_preferences/shared_preferences.dart';

import 'token_storage.dart';

class SharedPrefsTokenStorage implements TokenStorage {
  SharedPrefsTokenStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _kAccessTokenKey = 'access_token';
  static const _kRefreshTokenKey = 'refresh_token';

  @override
  Future<void> saveTokens({required SessionTokens tokens}) async {
    await _prefs.setString(_kAccessTokenKey, tokens.accessToken);
    await _prefs.setString(_kRefreshTokenKey, tokens.refreshToken);
  }

  @override
  Future<SessionTokens?> readTokens() async {
    final access = _prefs.getString(_kAccessTokenKey);
    final refresh = _prefs.getString(_kRefreshTokenKey);

    // if both missing -> no session
    if ((access == null || access.isEmpty) && (refresh == null || refresh.isEmpty)) {
      return null;
    }

    return SessionTokens(
      accessToken: access ?? '',
      refreshToken: refresh ?? '',
    );
  }

  @override
  Future<void> clear() async {
    await _prefs.remove(_kAccessTokenKey);
    await _prefs.remove(_kRefreshTokenKey);
  }
}


class SessionTokens {
  final String accessToken;
  final String refreshToken;

  const SessionTokens({
    required this.accessToken,
    required this.refreshToken,
  });

  bool get hasAccessToken => accessToken.isNotEmpty;
  bool get hasRefreshToken => refreshToken.isNotEmpty;
}

