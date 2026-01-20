import 'session_tokens.dart';
import 'user_model.dart';

class SessionData {
  final SessionTokens tokens;
  final UserModel user;

  const SessionData({
    required this.tokens,
    required this.user,
  });
}
