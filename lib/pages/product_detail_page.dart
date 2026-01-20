import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router_bloc/bloc/auth_bloc/auth_bloc.dart';



class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({
    super.key,
    required this.id,
    required this.tab,
  });

  final String id;
  final String tab;

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Product Detail: $id'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () => auth.add(AuthLogoutEvent()),
            icon: const Icon(Icons.logout),
          ),

        ],
      ),
      body: Center(
        child: Text('id=$id\n tab=$tab', textAlign: TextAlign.center),
      ),
    );
  }
}
