import 'package:go_router_bloc/route/util/route_data.dart';

class Routes {
  static const login = Route(name: 'login', path: '/login');
  static const dashboard = Route(name: 'dashboard', path: '/dashboard');

  static const splash = Route(name: 'splash', path: '/');

  static const product = Route(name: 'product', path: '/product');
  static const productDetail = Route(name: 'productDetail', path: '/product/:id');
  static const unauthorized = Route(name: 'unauthorized', path: '/unauthorized');

}

