enum UserRole {
  user,
  admin,
  manager;

  static UserRole? parse(String? value) {
    final v = value?.trim().toUpperCase();
    return switch (v) {
      'USER' => UserRole.user,
      'ADMIN' => UserRole.admin,
      'MANAGER' => UserRole.manager,
      _ => null,
    };
  }

  String toApi() => switch (this) {
        UserRole.user => 'USER',
        UserRole.admin => 'ADMIN',
        UserRole.manager => 'MANAGER',
      };
}
