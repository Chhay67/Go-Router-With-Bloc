class UserModel {
  final String id;
  final String name;
  final String? email;

  /// Roles stored as API strings, ex: ["ADMIN","USER"]
  final List<String> rolesApi;

  const UserModel({
    required this.id,
    required this.name,
    this.email,
    required this.rolesApi,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rolesRaw = json['roles'] ?? json['role'];

    return UserModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? json['full_name'] ?? '').toString(),
      email: json['email']?.toString(),
      rolesApi: _rolesApiFromDynamic(rolesRaw),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'roles': rolesApi,
      };

  static List<String> _rolesApiFromDynamic(dynamic raw) {
    if (raw == null) return <String>[];

    if (raw is String) {
      final v = raw.trim().toUpperCase();
      return v.isEmpty ? <String>[] : <String>[v];
    }

    if (raw is List) {
      return raw
          .whereType<String>()
          .map((e) => e.trim().toUpperCase())
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList();
    }

    return <String>[];
  }
}
