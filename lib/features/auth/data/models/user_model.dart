import 'package:oktop_app/features/auth/domain/entities/user_entitiy.dart';

class UserModel extends UserEntity {
  final int id;

  UserModel({
    required this.id,
    required super.name,
    super.phone,
    required super.email,
    required super.lastname,
    required super.password,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // نقوم بسحب الـ data من الرد (أو الـ json مباشرة احتياطياً)
    final userData = json['data'] ?? json;

    return UserModel(
      id: userData['id'] is String ? int.parse(userData['id']) : userData['id'],
      name: userData['firstName'] ?? '',
      lastname: userData['lastName'] ?? '',
      email: userData['email'] ?? '',
      phone: userData['phone'], // لو مش موجودة بترجع null عادي
      password: '', // الباك إند لا يعيد الباسورد، فنتركها فارغة هنا
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': name, // مطابقة للباك إند
      'lastName': lastname, // مطابقة للباك إند
      'email': email,
      'phone': phone,
    };
  }
}
