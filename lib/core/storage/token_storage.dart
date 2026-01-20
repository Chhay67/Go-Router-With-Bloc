import 'package:go_router_bloc/core/storage/shared_prefs_token_storage.dart';

abstract class TokenStorage {
  Future<void> saveTokens({required SessionTokens tokens});
  Future<SessionTokens?> readTokens();
  Future<void> clear();
}
