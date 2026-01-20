import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/app_session/app_session_cubit.dart';
import '../route/routes.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AppSessionCubit>().state;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard (Public)'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: session.isLoggedIn ? () => context.read<AppSessionCubit>().logout() : null,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Initialized: ${session.isInitialized}'),
            Text('LoggedIn: ${session.isLoggedIn}'),
            const SizedBox(height: 8),
            Text('User: ${session.user?.name ?? "Guest"}'),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () => context.goNamed(Routes.product.name),
              child: const Text('Go to Product (Protected)'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.goNamed(
                Routes.productDetail.name,
                pathParameters: {'id': '123'},
                queryParameters: {'tab': 'info'},
              ),
              child: const Text('Go to Product #123 (tab=info)'),
            ),
          ],
        ),
      ),
    );
  }
}
