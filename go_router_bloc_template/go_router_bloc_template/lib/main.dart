import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/app_loading_cubit/app_loading_cubit.dart';
import 'core/app_session/app_session_cubit.dart';
import 'core/config/app_config.dart';
import 'pages/app_loading_overlay.dart';
import 'route/app_router.dart';
import 'service_locator.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    await AppConfig.init(flavor: FlavorEnum.dev);
    await setupServiceLocator(AppConfig.instance);

    runApp(const MyApp());
  }, (error, stackTrace) {
    if (!kDebugMode) return;
    debugPrintStack(stackTrace: stackTrace);
    debugPrint('App Error: $error');
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: serviceLocator<AppSessionCubit>()),
        BlocProvider.value(value: serviceLocator<AppLoadingCubit>()),
      ],
      child: MaterialApp.router(
        title: 'GoRouter + Bloc',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        routerConfig: AppRouter.router,
        builder: (context, child) {
          return AppLoadingOverlay(child: child);
        },
      ),
    );
  }
}
