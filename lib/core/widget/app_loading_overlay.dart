import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/app_loading_cubit/app_loading_cubit.dart';




class AppLoadingOverlay extends StatelessWidget {
  const AppLoadingOverlay({super.key, this.child});
  final Widget? child;
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child ?? const SizedBox.shrink(),
        _CustomLoadingWidget(),
      ],
    );
  }
}


class _CustomLoadingWidget extends StatelessWidget {
  const _CustomLoadingWidget();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppLoadingCubit, bool>(
      builder: (context, isLoading) {
        if (!isLoading) return const SizedBox.shrink();

        return Stack(
          children: const [
            ModalBarrier(
              dismissible: false,
              color: Colors.black54, // ✅ black with opacity
            ),
            Center(
              child: SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),


          ],
        );
      },
    );
  }
}
