import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/api/end_points.dart';
import 'package:oktop_app/core/params/params.dart';
import 'package:oktop_app/features/auth/data/models/user_model.dart';

class UserRemoteDataSource {
  final ApiConsumer api;

  UserRemoteDataSource({required this.api});

  Future<UserModel> getUser(UserParams params) async {
    final response = await api.get("${EndPoints.user}/${params.id}");
    return UserModel.fromJson(response);
  }

  Future<UserModel> login(LoginParams params) async {
    final response = await api.post(
      EndPoints.login, // تأكد إنها EndPoints.login مش EndPoints.user
      data: params.toJson(), // إرسال الإيميل والباسورد في الـ Body
    );
    return UserModel.fromJson(response);
  }

  Future<UserModel> signup(SignupParams params) async {
    final response = await api.post(
      EndPoints.signup,
      data: params.toJson(),
    );
    return UserModel.fromJson(response);
  }

  Future<void> resetPassword(ResetPasswordParams params) async {
    await api.post(
      EndPoints.resetPassword, // تأكد من اسم الـ Endpoint عندك
      data: params.toJson(),
    );
  }
}
