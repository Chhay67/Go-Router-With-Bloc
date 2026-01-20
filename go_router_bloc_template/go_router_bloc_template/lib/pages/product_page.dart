import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../route/routes.dart';

class ProductPage extends StatelessWidget {
  const ProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product (Protected)')),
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
