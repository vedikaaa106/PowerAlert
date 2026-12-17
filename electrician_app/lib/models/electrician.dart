/// models/electrician.dart

class Electrician {
  final int    id;
  final String name;
  final String phone;
  final bool   availability;
  final String token;

  const Electrician({
    required this.id,
    required this.name,
    required this.phone,
    required this.availability,
    required this.token,
  });

  factory Electrician.fromJson(Map<String, dynamic> json, String token) {
    return Electrician(
      id:           json['id']           as int,
      name:         json['name']         as String,
      phone:        json['phone']        as String,
      availability: json['availability'] == true || json['availability'] == 1,
      token:        token,
    );
  }
}
