# GoRouter + Bloc + DI Template

This zip contains the **lib/** sources + **pubspec.yaml** for the setup we built:

- GetIt (`serviceLocator`)
- GoRouter + guard pipeline (`BaseGoRoute`)
- AppSessionCubit (initialization + user)
- AuthBloc (login/logout) using SessionRepository
- Session Local/Remote DataSources + Repository
- DioClient + AuthInterceptor + PrettyDioLogger
- Global loading overlay
- Error page + Unauthorized page

## Run with logs

```bash
flutter run --dart-define=ENABLE_LOGS=true
```

## Run with fake API (default)

Fake API is enabled by default:

```bash
flutter run --dart-define=MOCK_API=true
```

## Use real API

```bash
flutter run --dart-define=MOCK_API=false
```

Update endpoints in:
- `lib/features/session/data/datasources/session_remote_data_source_impl.dart`

## Web note
SharedPreferences on web uses browser storage per origin. Use a fixed port:

```bash
flutter run -d chrome --web-port=8080
```
