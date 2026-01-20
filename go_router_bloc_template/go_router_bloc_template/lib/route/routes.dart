class Routes {
  static const splash = _Route(name: 'splash', path: '/');
  static const login = _Route(name: 'login', path: '/login');
  static const dashboard = _Route(name: 'dashboard', path: '/dashboard');

  static const product = _Route(name: 'product', path: '/product');
  static const productDetail = _Route(name: 'productDetail', path: '/product/:id');

  static const admin = _Route(name: 'admin', path: '/admin');

  static const unauthorized = _Route(name: 'unauthorized', path: '/unauthorized');
}

class _Route {
  const _Route({required this.name, required this.path});
  final String name;
  final String path;
}
