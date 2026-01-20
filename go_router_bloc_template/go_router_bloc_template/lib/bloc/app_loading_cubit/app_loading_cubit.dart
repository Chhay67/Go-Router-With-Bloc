import 'package:flutter_bloc/flutter_bloc.dart';

class AppLoadingCubit extends Cubit<bool> {
  AppLoadingCubit() : super(false);

  void show() => emit(true);

  void hide() => emit(false);
}
