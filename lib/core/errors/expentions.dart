import 'package:dio/dio.dart';
import 'package:oktop_app/core/errors/error_model.dart';

//!ServerException
class ServerException implements Exception {
  final ErrorModel errorModel;
  ServerException(this.errorModel);
}

//!CacheExeption
class CacheExeption implements Exception {
  final String errorMessage;
  CacheExeption({required this.errorMessage});
}

class BadCertificateException extends ServerException {
  BadCertificateException(super.errorModel);
}

class ConnectionTimeoutException extends ServerException {
  ConnectionTimeoutException(super.errorModel);
}

class BadResponseException extends ServerException {
  BadResponseException(super.errorModel);
}

class ReceiveTimeoutException extends ServerException {
  ReceiveTimeoutException(super.errorModel);
}

class ConnectionErrorException extends ServerException {
  ConnectionErrorException(super.errorModel);
}

class SendTimeoutException extends ServerException {
  SendTimeoutException(super.errorModel);
}

class UnauthorizedException extends ServerException {
  UnauthorizedException(super.errorModel);
}

class ForbiddenException extends ServerException {
  ForbiddenException(super.errorModel);
}

class NotFoundException extends ServerException {
  NotFoundException(super.errorModel);
}

class CofficientException extends ServerException {
  CofficientException(super.errorModel);
}

class CancelException extends ServerException {
  CancelException(super.errorModel);
}

class UnknownException extends ServerException {
  UnknownException(super.errorModel);
}

Never handleDioException(DioException e) {
  final errorModel = ErrorModel.fromDioException(e);
  switch (e.type) {
    case DioExceptionType.connectionError:
      throw ConnectionErrorException(errorModel);
    case DioExceptionType.badCertificate:
      throw BadCertificateException(errorModel);
    case DioExceptionType.connectionTimeout:
      throw ConnectionTimeoutException(errorModel);
    case DioExceptionType.receiveTimeout:
      throw ReceiveTimeoutException(errorModel);
    case DioExceptionType.sendTimeout:
      throw SendTimeoutException(errorModel);
    case DioExceptionType.badResponse:
      switch (e.response?.statusCode) {
        case 401: //unauthorized
          throw UnauthorizedException(errorModel);
        case 403: //forbidden
          throw ForbiddenException(errorModel);
        case 404: //not found
          throw NotFoundException(errorModel);
        case 409: //cofficient
          throw CofficientException(errorModel);
        default: // 400, 5xx, and any other status
          throw BadResponseException(errorModel);
      }
    case DioExceptionType.cancel:
      throw CancelException(errorModel);
    default: // unknown and any future Dio exception types
      throw UnknownException(errorModel);
  }
}
