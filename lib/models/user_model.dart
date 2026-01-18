class User {
  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.address,
    this.avatar,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: ((json['id'] as String?) ?? (json['_id'] as String?) ?? ''),
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      role: (json['role'] as String?) ?? 'user',
      avatar: json['avatar'] as String?,
    );
  }

  final String id;
  final String name;
  final String email;
  final String role;
  final String? phone;
  final String? address;
  final String? avatar;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'role': role,
      'avatar': avatar,
    };
  }
}
