enum UserRole {
  user,
  admin,
  manager;

  /// Accepts both "admin" and "ADMIN" (and common variants if needed).
  static UserRole? parse(String? value) {
    final v = value?.trim();
    if (v == null || v.isEmpty) return null;

    // normalize: keep letters/underscore and uppercase for API-like values
    final upper = v.toUpperCase();

    return switch (upper) {
    // API format
      'USER' => UserRole.user,
      'ADMIN' => UserRole.admin,
      'MANAGER' => UserRole.manager,

    // also accept lowercase input
      'user' => UserRole.user, // unreachable because upper, but safe if you change normalize
      'admin' => UserRole.admin,
      'manager' => UserRole.manager,

    // optional aliases
      'ROLE_USER' => UserRole.user,
      'ROLE_ADMIN' => UserRole.admin,
      'ROLE_MANAGER' => UserRole.manager,

      _ => null,
    };
  }

  /// Preferred for backend payloads
  String toApi() => switch (this) {
    UserRole.user => 'USER',
    UserRole.admin => 'ADMIN',
    UserRole.manager => 'MANAGER',
  };

  /// Preferred for local persistence (stable + simple)
  String toStorage() => name; // "user" | "admin" | "manager"

  static UserRole? fromStorage(String? value) => parse(value);
}
