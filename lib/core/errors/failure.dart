import 'package:oktop_app/core/errors/error_model.dart';

/// What a use case returns on the left of `Either<Failure, T>`. The screen picks its message from [code].
class Failure {
  Failure({
    required this.code,
    this.errMessage = '',
    this.status,
    this.errors = const [],
    this.extensions = const {},
  });

  /// Stable code: a server code (`LIMIT_EXCEEDED`), a network one (`NETWORK_ERROR`, `TIMEOUT`) or a device one
  /// (`permission_denied`).
  final String code;

  /// For logs only; never shown to the user.
  final String errMessage;
  final int? status;
  final List<FieldError> errors;
  final Map<String, dynamic> extensions;

  bool get isNetwork => code == 'NETWORK_ERROR' || code == 'TIMEOUT';

  /// [code], except that a page refused for the DAILY limit is told apart from the monthly one (`LIMIT_DAILY`).
  String get pageCode =>
      code == 'LIMIT_EXCEEDED' && extensions['key'] == 'capture_pages_daily' ? 'LIMIT_DAILY' : code;
}
