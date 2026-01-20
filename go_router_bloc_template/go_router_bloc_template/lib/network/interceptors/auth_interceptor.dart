import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../features/session/data/datasources/session_local_data_source.dart';
import '../../features/session/data/models/session_tokens.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.local,
    required this.refreshDio,
    required this.refreshPath,
    required this.onLogout,
  });

  final SessionLocalDataSource local;
  final Dio refreshDio;
  final String refreshPath;
  final Future<void> Function() onLogout;

  bool _isRefreshing = false;
  Future<SessionTokens?>? _refreshFuture;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      final tokens = await local.readTokens();
      final access = tokens?.accessToken;
      if (access != null && access.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $access';
      }
    } catch (_) {
      // ignore
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;
    if (status != 401) {
      handler.next(err);
      return;
    }

    // avoid infinite loop: don't refresh when refresh request fails
    if (err.requestOptions.path.contains(refreshPath)) {
      await onLogout();
      handler.next(err);
      return;
    }

    try {
      final newTokens = await _refreshOnce();
      if (newTokens == null || !newTokens.hasAccessToken) {
        await onLogout();
        handler.next(err);
        return;
      }

      final retryResponse = await _retry(err.requestOptions, newTokens.accessToken);
      handler.resolve(retryResponse);
    } catch (e) {
      if (kDebugMode) debugPrint('[AuthInterceptor] refresh/retry failed: $e');
      await onLogout();
      handler.next(err);
    }
  }

  Future<SessionTokens?> _refreshOnce() async {
    if (_isRefreshing && _refreshFuture != null) return _refreshFuture!;

    _isRefreshing = true;
    _refreshFuture = _doRefresh().whenComplete(() {
      _isRefreshing = false;
    });

    return _refreshFuture!;
  }

  Future<SessionTokens?> _doRefresh() async {
    final tokens = await local.readTokens();
    final refresh = tokens?.refreshToken ?? '';
    if (refresh.isEmpty) return null;

    final res = await refreshDio.post<Map<String, dynamic>>(
      refreshPath,
      data: {'refresh_token': refresh},
      options: Options(contentType: Headers.jsonContentType),
    );

    final data = res.data ?? <String, dynamic>{};

    final newAccess = (data['access_token'] ?? data['accessToken'] ?? '').toString();
    final newRefresh = (data['refresh_token'] ?? data['refreshToken'] ?? '').toString();

    if (newAccess.isEmpty) return null;

    final updated = SessionTokens(
      accessToken: newAccess,
      refreshToken: newRefresh.isEmpty ? refresh : newRefresh,
    );

    await local.saveTokens(updated);
    return updated;
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions, String accessToken) async {
    final headers = Map<String, dynamic>.from(requestOptions.headers);
    headers['Authorization'] = 'Bearer $accessToken';

    final options = Options(
      method: requestOptions.method,
      headers: headers,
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
