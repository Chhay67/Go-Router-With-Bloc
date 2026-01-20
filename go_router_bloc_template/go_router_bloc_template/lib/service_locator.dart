import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth/auth_bloc.dart';
import 'bloc/app_loading_cubit/app_loading_cubit.dart';
import 'core/app_session/app_session_cubit.dart';
import 'core/config/app_config.dart';
import 'features/session/data/datasources/session_local_data_source.dart';
import 'features/session/data/datasources/session_local_data_source_impl.dart';
import 'features/session/data/datasources/session_remote_data_source.dart';
import 'features/session/data/datasources/session_remote_data_source_fake.dart';
import 'features/session/data/datasources/session_remote_data_source_impl.dart';
import 'features/session/data/repositories/session_repository_impl.dart';
import 'features/session/domain/repositories/session_repository.dart';
import 'network/dio_client.dart';
import 'network/interceptors/auth_interceptor.dart';

final serviceLocator = GetIt.instance;

Future<void> setupServiceLocator(AppConfig config) async {
  if (!serviceLocator.isRegistered<AppConfig>()) {
    serviceLocator.registerSingleton<AppConfig>(config);
  }

  await _registerStorage();
  await _registerLocalDataSource();
  await _registerNetwork();
  await _registerRemoteDataSource();
  await _registerRepositories();
  await _registerCubitsAndBlocs();
}

Future<void> _registerStorage() async {
  if (!serviceLocator.isRegistered<SharedPreferences>()) {
    final prefs = await SharedPreferences.getInstance();
    serviceLocator.registerSingleton<SharedPreferences>(prefs);
  }
}

Future<void> _registerLocalDataSource() async {
  if (!serviceLocator.isRegistered<SessionLocalDataSource>()) {
    serviceLocator.registerLazySingleton<SessionLocalDataSource>(
      () => SessionLocalDataSourceImpl(prefs: serviceLocator<SharedPreferences>()),
    );
  }
}

Future<void> _registerNetwork() async {
  final cfg = serviceLocator<AppConfig>();

  if (!serviceLocator.isRegistered<Dio>(instanceName: 'refreshDio')) {
    serviceLocator.registerLazySingleton<Dio>(
      () => Dio(BaseOptions(baseUrl: cfg.baseUrl)),
      instanceName: 'refreshDio',
    );
  }

  if (!serviceLocator.isRegistered<AuthInterceptor>()) {
    serviceLocator.registerLazySingleton<AuthInterceptor>(
      () => AuthInterceptor(
        local: serviceLocator<SessionLocalDataSource>(),
        refreshDio: serviceLocator<Dio>(instanceName: 'refreshDio'),
        refreshPath: '/auth/refresh',
        onLogout: () async {
          // Lazy-resolved to avoid registration cycles
          if (serviceLocator.isRegistered<AppSessionCubit>()) {
            await serviceLocator<AppSessionCubit>().logout();
          }
        },
      ),
    );
  }

  if (!serviceLocator.isRegistered<DioClient>()) {
    serviceLocator.registerLazySingleton<DioClient>(
      () => DioClient(
        baseUrl: cfg.baseUrl,
        interceptors: [serviceLocator<AuthInterceptor>()],
        enableLogger: cfg.enableNetworkLogger,
      ),
    );
  }
}

Future<void> _registerRemoteDataSource() async {
  final cfg = serviceLocator<AppConfig>();

  if (!serviceLocator.isRegistered<SessionRemoteDataSource>()) {
    serviceLocator.registerLazySingleton<SessionRemoteDataSource>(
      () => cfg.mockApi
          ? SessionRemoteDataSourceFake()
          : SessionRemoteDataSourceImpl(client: serviceLocator<DioClient>()),
    );
  }
}

Future<void> _registerRepositories() async {
  if (!serviceLocator.isRegistered<SessionRepository>()) {
    serviceLocator.registerLazySingleton<SessionRepository>(
      () => SessionRepositoryImpl(
        local: serviceLocator<SessionLocalDataSource>(),
        remote: serviceLocator<SessionRemoteDataSource>(),
      ),
    );
  }
}

Future<void> _registerCubitsAndBlocs() async {
  if (!serviceLocator.isRegistered<AppLoadingCubit>()) {
    serviceLocator.registerLazySingleton<AppLoadingCubit>(() => AppLoadingCubit());
  }

  if (!serviceLocator.isRegistered<AppSessionCubit>()) {
    serviceLocator.registerLazySingleton<AppSessionCubit>(
      () => AppSessionCubit(sessionRepository: serviceLocator<SessionRepository>()),
    );
  }

  if (!serviceLocator.isRegistered<AuthBloc>()) {
    serviceLocator.registerFactory<AuthBloc>(
      () => AuthBloc(
        sessionRepository: serviceLocator<SessionRepository>(),
        sessionCubit: serviceLocator<AppSessionCubit>(),
      ),
    );
  }
}
