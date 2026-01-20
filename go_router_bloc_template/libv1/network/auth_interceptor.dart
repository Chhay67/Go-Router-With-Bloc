

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../core/storage/token_storage.dart';
import '../core/session/app_session/app_session_cubit.dart';
import '../core/storage/shared_prefs_token_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.tokenStorage,
    required this.sessionCubit,
    required this.refreshDio, // ✅ separate dio without this interceptor
    required this.refreshPath,
  }) ;

  final TokenStorage tokenStorage;
  final AppSessionCubit sessionCubit;
  final Dio refreshDio;
  final String refreshPath;

  bool _isRefreshing = false;
  Future<SessionTokens?>? _refreshFuture;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      final tokens = await tokenStorage.readTokens();
      final access = tokens?.accessToken;

      // ✅ attach token if exists
      if (access != null && access.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $access';
      }
    } catch (_) {
      // ignore token read failure
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;

    // only handle 401
    if (status != 401) {
      handler.next(err);
      return;
    }

    // avoid infinite loop: do not refresh when the refresh request itself fails
    final reqPath = err.requestOptions.path;
    if (_isRefreshRequest(reqPath)) {
      await sessionCubit.clearTokens();
      handler.next(err);
      return;
    }

    try {
      // if a refresh is already happening, wait for it
      final newTokens = await _refreshOnce();
      if (newTokens == null || !newTokens.hasAccessToken) {
        await sessionCubit.clearTokens();
        handler.next(err);
        return;
      }

      // retry original request with new access token
      final retryResponse = await _retry(err.requestOptions, newTokens.accessToken);
      handler.resolve(retryResponse);
    } catch (e) {
      if (kDebugMode) debugPrint('[AuthInterceptor] refresh/retry failed: $e');
      await sessionCubit.clearTokens();
      handler.next(err);
    }
  }

  bool _isRefreshRequest(String path) {
    // refresh path might be absolute or relative
    return path.contains(refreshPath);
  }

  Future<SessionTokens?> _refreshOnce() async {
    if (_isRefreshing && _refreshFuture != null) {
      return _refreshFuture!;
    }

    _isRefreshing = true;
    _refreshFuture = _doRefresh().whenComplete(() {
      _isRefreshing = false;
    });

    return _refreshFuture!;
  }

  Future<SessionTokens?> _doRefresh() async {
    final tokens = await tokenStorage.readTokens();
    final refresh = tokens?.refreshToken;

    if (refresh == null || refresh.isEmpty) {
      return null;
    }

    // ✅ call refresh endpoint (example payload)
    final res = await refreshDio.post(
      refreshPath,
      data: {'refresh_token': refresh},
      options: Options(headers: {'Content-Type': 'application/json'}),
    );

    // ✅ adapt to your backend response shape
    final data = res.data;

    // Example supported shapes:
    // { "access_token": "...", "refresh_token": "..." }
    // or { "data": { "access_token": "...", "refresh_token": "..." } }

    String? accessToken;
    String? refreshToken;

    if (data is Map<String, dynamic>) {
      if (data['access_token'] != null) accessToken = data['access_token']?.toString();
      if (data['refresh_token'] != null) refreshToken = data['refresh_token']?.toString();

      final inner = data['data'];
      if ((accessToken == null || accessToken.isEmpty) && inner is Map<String, dynamic>) {
        accessToken = inner['access_token']?.toString();
        refreshToken = inner['refresh_token']?.toString();
      }
    }

    if (accessToken == null || accessToken.isEmpty) return null;

    final newTokens = SessionTokens(
      accessToken: accessToken,
      refreshToken: (refreshToken == null || refreshToken.isEmpty) ? refresh : refreshToken,
    );

    await sessionCubit.saveTokens(tokens: newTokens);
    return newTokens;
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions, String accessToken) async {
    final options = Options(
      method: requestOptions.method,
      headers: Map<String, dynamic>.from(requestOptions.headers)..['Authorization'] = 'Bearer $accessToken',
      responseType: requestOptions.responseType,
      contentType: requestOptions.contentType,
      followRedirects: requestOptions.followRedirects,
      validateStatus: requestOptions.validateStatus,
      receiveDataWhenStatusError: requestOptions.receiveDataWhenStatusError,
      sendTimeout: requestOptions.sendTimeout,
      receiveTimeout: requestOptions.receiveTimeout,
    );

    return refreshDio.request<dynamic>(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
      cancelToken: requestOptions.cancelToken,
      onSendProgress: requestOptions.onSendProgress,
      onReceiveProgress: requestOptions.onReceiveProgress,
    );
  }
}
