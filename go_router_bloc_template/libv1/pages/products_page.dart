import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/auth_bloc/auth_bloc.dart';
import '../route/routes.dart';

class ProductPage extends StatelessWidget {
  const ProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product (Protected)'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () => auth.add(AuthLogoutEvent()),
            icon: const Icon(Icons.logout),
          ),

        ],
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () => context.goNamed(
            Routes.productDetail.name,
            pathParameters: {'id': '123'},
            queryParameters: {'tab': 'info'},
          ),
          child: const Text('Go to Product #123'),
        ),
      ),
    );
  }
}
