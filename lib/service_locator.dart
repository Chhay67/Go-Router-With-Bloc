import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/dio_client.dart';
import 'bloc/app_loading_cubit/app_loading_cubit.dart';
import 'bloc/auth_bloc/auth_bloc.dart';
import 'core/config/app_config.dart';
import 'core/session/app_session/app_session_cubit.dart';
import 'core/storage/shared_prefs_token_storage.dart';
import 'core/storage/token_storage.dart';
import 'network/auth_interceptor.dart';

final serviceLocator = GetIt.instance;

Future<void> setupServiceLocator(AppConfig config) async {
  // Config first
  if (!serviceLocator.isRegistered<AppConfig>()) {
    serviceLocator.registerSingleton<AppConfig>(config);
  }
  await _registerStorage();
  await _registerNetwork();
  await _registerServices();
  await _registerCubits();
}

Future<void> _registerNetwork() async {
  final appConfig = serviceLocator<AppConfig>();

  // ✅ refresh dio (no auth interceptor)
  if (!serviceLocator.isRegistered<Dio>(instanceName: 'refreshDio')) {
    serviceLocator.registerLazySingleton<Dio>(
          () => Dio(BaseOptions(baseUrl: appConfig.baseUrl)),
      instanceName: 'refreshDio',
    );
  }

  // ✅ AuthInterceptor
  if (!serviceLocator.isRegistered<AuthInterceptor>()) {
    serviceLocator.registerLazySingleton<AuthInterceptor>(
          () => AuthInterceptor(
        tokenStorage: serviceLocator<TokenStorage>(),
        sessionCubit: serviceLocator<AppSessionCubit>(),
        refreshDio: serviceLocator<Dio>(instanceName: 'refreshDio'),
        refreshPath: '/auth/refresh', // 🔥 change to your real endpoint
      ),
    );
  }

  // ✅ main DioClient with interceptor
  if (!serviceLocator.isRegistered<DioClient>()) {
    serviceLocator.registerLazySingleton<DioClient>(
          () => DioClient(
        baseUrl: appConfig.baseUrl,
        enableLogger: appConfig.enableNetworkLogger,
        interceptors: [
          serviceLocator<AuthInterceptor>(),
        ],
      ),
    );
  }
}

Future<void> _registerServices() async {
  // later
}

Future<void> _registerCubits() async {
  // Singletons (ONE instance)
  if (!serviceLocator.isRegistered<AppSessionCubit>()) {
    serviceLocator.registerLazySingleton<AppSessionCubit>(
      () => AppSessionCubit(tokenStorage: serviceLocator<TokenStorage>()),
    );
  }

  if (!serviceLocator.isRegistered<AppLoadingCubit>()) {
    serviceLocator.registerLazySingleton<AppLoadingCubit>(
      () => AppLoadingCubit(),
    );
  }

  // Factory (new instance each time)
  if (!serviceLocator.isRegistered<AuthBloc>()) {
    serviceLocator.registerFactory<AuthBloc>(
      () => AuthBloc(
        sessionCubit: serviceLocator<AppSessionCubit>(),
      ),
    );
  }
}

Future<void> _registerStorage() async {
  if (!serviceLocator.isRegistered<SharedPreferences>()) {
    final prefs = await SharedPreferences.getInstance();
    serviceLocator.registerSingleton<SharedPreferences>(prefs);
  }

  if (!serviceLocator.isRegistered<TokenStorage>()) {
    serviceLocator.registerLazySingleton<TokenStorage>(
      () => SharedPrefsTokenStorage(serviceLocator<SharedPreferences>()),
    );
  }
}
