import 'package:dio/dio.dart';
import 'package:oktop_app/core/errors/failure.dart';

/// One field-level problem the server reports (`errors[]` of a problem response).
class FieldError {
  const FieldError(
      {required this.field, required this.code, required this.message});

  final String field;
  final String code;
  final String message;
}

/// What came back from a failed request, in the server's own terms (RFC 9457 problem+json). The app branches on
/// [code], never on the message: the text shown to the user comes from the translation files.
class ErrorModel {
  const ErrorModel({
    required this.code,
    this.status,
    this.detail = '',
    this.errors = const [],
    this.requestId,
    this.extensions = const {},
  });

  /// Stable code: the server's (`INVALID_CREDENTIALS`, `LIMIT_EXCEEDED`...) or one the phone makes
  /// (`NETWORK_ERROR`, `TIMEOUT`, `CANCELLED`, `UNKNOWN`).
  final String code;
  final int? status;

  /// For logs and debugging; never shown to the user.
  final String detail;
  final List<FieldError> errors;
  final String? requestId;

  /// Extra members the server adds to some codes (`limit`, `used`, `key`, `feature`, `subscriptionStatus`...).
  final Map<String, dynamic> extensions;

  static const _standard = {
    'type',
    'title',
    'status',
    'code',
    'detail',
    'errors',
    'requestId'
  };

  factory ErrorModel.fromJson(Map<dynamic, dynamic> json, {int? status}) {
    final errors = json['errors'];
    return ErrorModel(
      code: json['code']?.toString() ?? 'UNKNOWN',
      status: (json['status'] as num?)?.toInt() ?? status,
      detail: (json['detail'] ?? json['title'] ?? '').toString(),
      errors: errors is List
          ? errors
              .whereType<Map>()
              .map((e) => FieldError(
                    field: e['field']?.toString() ?? '',
                    code: e['code']?.toString() ?? '',
                    message: e['message']?.toString() ?? '',
                  ))
              .toList()
          : const [],
      requestId: json['requestId']?.toString(),
      extensions: {
        for (final e in json.entries)
          if (!_standard.contains(e.key)) e.key.toString(): e.value,
      },
    );
  }

  /// Any [DioException]: a problem response from the server, or a failure with no body (no connection, a timeout).
  factory ErrorModel.fromDioException(DioException e) {
    final data = e.response?.data;
    final status = e.response?.statusCode;
    if (data is Map && data['code'] != null) {
      return ErrorModel.fromJson(data, status: status);
    }
    final code = switch (e.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.badCertificate =>
        'NETWORK_ERROR',
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'TIMEOUT',
      DioExceptionType.cancel => 'CANCELLED',
      _ => 'UNKNOWN',
    };
    return ErrorModel(
      code: code,
      status: status,
      detail: data is String && data.isNotEmpty ? data : (e.message ?? ''),
    );
  }

  Failure toFailure() => Failure(
        code: code,
        errMessage: detail,
        status: status,
        errors: errors,
        extensions: extensions,
        requestId: requestId,
      );
}
