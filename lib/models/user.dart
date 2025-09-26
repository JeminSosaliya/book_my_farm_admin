class User {
  final String id;
  final String username;
  final String role;

  User({required this.id, required this.username, required this.role});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(id: json['id'], username: json['username'], role: json['role']);
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'username': username, 'role': role};
  }

  User copyWith({String? username, String? role}) {
    return User(
      id: id,
      username: username ?? this.username,
      role: role ?? this.role,
    );
  }
}
