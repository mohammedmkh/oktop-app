import 'package:oktop_app/core/errors/error_model.dart';

/// What a use case returns on the left of `Either<Failure, T>`. The screen picks its message from [code].
class Failure {
  Failure({
    required this.code,
    this.errMessage = '',
    this.status,
    this.errors = const [],
    this.extensions = const {},
    this.requestId,
  });

  /// Stable code: a server code (`LIMIT_EXCEEDED`), a network one (`NETWORK_ERROR`, `TIMEOUT`) or a device one
  /// (`permission_denied`).
  final String code;

  /// For logs only; never shown to the user.
  final String errMessage;
  final int? status;
  final List<FieldError> errors;
  final Map<String, dynamic> extensions;

  /// The server's id for this request: it finds the matching line in the backend log.
  final String? requestId;

  /// `true` when the server refused a field (`VALIDATION_FAILED`) with this field name, e.g. `device.id`.
  bool hasFieldError(String field) => errors.any((e) => e.field == field);

  bool get isNetwork => code == 'NETWORK_ERROR' || code == 'TIMEOUT';

  /// [code], except that a page refused for the DAILY limit is told apart from the monthly one (`LIMIT_DAILY`).
  String get pageCode =>
      code == 'LIMIT_EXCEEDED' && extensions['key'] == 'capture_pages_daily'
          ? 'LIMIT_DAILY'
          : code;
}
