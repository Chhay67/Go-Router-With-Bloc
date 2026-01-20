import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../route/routes.dart';

class UnauthorizedPage extends StatelessWidget {
  const UnauthorizedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Unauthorized')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 64),
            const SizedBox(height: 12),
            const Text('You don\'t have permission to access this page.'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.goNamed(Routes.dashboard.name),
              child: const Text('Go Dashboard'),
            ),
          ],
        ),
      ),
    );
  }
}
