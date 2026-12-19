import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/api/end_points.dart';

/// The sign-in calls. Throws `ServerException` (see `DioConsumer`).
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._api);

  final ApiConsumer _api;

  /// The server's answer: `status` (`authenticated`, or `tenant_selection_required`), `tokens`, `tenant`, `user`.
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    required Map<String, dynamic> device,
  }) async =>
      Map<String, dynamic>.from(await _api.post(
        EndPoints.login,
        // `identifier`: an email or a mobile number; the `email` key accepts an email only
        data: {'identifier': email, 'password': password, 'device': device},
      ) as Map);

  Future<void> changePassword(
          {required String current, required String next}) =>
      _api.post(
        EndPoints.changePassword,
        data: {'currentPassword': current, 'newPassword': next},
      );

  Future<void> logout(String refreshToken) =>
      _api.post(EndPoints.logout, data: {'refreshToken': refreshToken});
}
