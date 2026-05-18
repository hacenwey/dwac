import 'user_role.dart';

class AppUser {
  final String id;
  final String name;
  final String phone;
  final UserRole role;
  final String? address;
  final String passwordHash;
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    required this.passwordHash,
    this.address,
    required this.createdAt,
  });

  AppUser copyWith({String? name, String? address}) => AppUser(
        id: id,
        name: name ?? this.name,
        phone: phone,
        role: role,
        passwordHash: passwordHash,
        address: address ?? this.address,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'role': role.value,
        'address': address,
        'passwordHash': passwordHash,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as String,
        name: j['name'] as String,
        phone: j['phone'] as String,
        role: UserRoleX.fromString(j['role'] as String?),
        address: j['address'] as String?,
        passwordHash: j['passwordHash'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}
