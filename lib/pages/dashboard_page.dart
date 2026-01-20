import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../route/routes.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard (Public)')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Dashboard'),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: () => context.goNamed(Routes.product.name),
              child: const Text('Go to Product'),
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
