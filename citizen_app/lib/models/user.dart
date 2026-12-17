/// models/user.dart
/// ─────────────────
/// Represents a logged-in user.
/// The token is stored in SharedPreferences so the user stays
/// logged in even after closing the app.

class User {
  final int    id;
  final String name;
  final String phone;
  final String token;

  const User({
    required this.id,
    required this.name,
    required this.phone,
    required this.token,
  });

  factory User.fromJson(Map<String, dynamic> json, String token) {
    return User(
      id:    json['id']    as int,
      name:  json['name']  as String,
      phone: json['phone'] as String,
      token: token,
    );
  }

  @override
  String toString() => 'User(id: $id, name: $name, phone: $phone)';
}
