class UserEntity {
  final String name;
  final String? phone;
  final String? email;
  final String lastname;
  final String password;

  UserEntity({
    required this.name,
    this.phone,
    this.email,
    required this.lastname,
    required this.password,
  });
}
