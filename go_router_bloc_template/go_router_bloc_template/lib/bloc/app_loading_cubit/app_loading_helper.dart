import '../../service_locator.dart';
import 'app_loading_cubit.dart';

void showLoading() {
  serviceLocator<AppLoadingCubit>().show();
}

void hideLoading() {
  serviceLocator<AppLoadingCubit>().hide();
}
