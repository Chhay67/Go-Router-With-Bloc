import 'package:flutter/material.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.id, required this.tab});

  final String id;
  final String tab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Product Detail: $id')),
      body: Center(
        child: Text('id=$id\n tab=$tab', textAlign: TextAlign.center),
      ),
    );
  }
}
