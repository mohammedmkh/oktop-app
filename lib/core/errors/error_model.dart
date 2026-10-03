import 'package:dio/dio.dart';

class ErrorModel {
  final int? status;
  final String errorMessage;

  ErrorModel({this.status, required this.errorMessage});

  factory ErrorModel.fromJson(Map jsonData) {
    // NestJS validation errors return `message` as a list of strings.
    final message = jsonData["message"];
    return ErrorModel(
      errorMessage: message is List
          ? message.join("\n")
          : (message?.toString() ?? "Something went wrong"),
      status: (jsonData["status"] ?? jsonData["statusCode"]) as int?,
    );
  }

  /// Builds an error from any [DioException], even when there is no response
  /// body (timeouts, no connection) or the body is not a JSON object.
  factory ErrorModel.fromDioException(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      final model = ErrorModel.fromJson(data);
      return ErrorModel(
        status: model.status ?? e.response?.statusCode,
        errorMessage: model.errorMessage,
      );
    }
    return ErrorModel(
      status: e.response?.statusCode,
      errorMessage: data is String && data.isNotEmpty
          ? data
          : (e.message ?? "Something went wrong"),
    );
  }
}
