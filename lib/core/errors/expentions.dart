import 'package:dio/dio.dart';
import 'package:oktop_app/core/errors/error_model.dart';

//!ServerException
/// The server (or the network on the way to it) failed a request. Branch on `errorModel.code`.
class ServerException implements Exception {
  final ErrorModel errorModel;
  ServerException(this.errorModel);
}

//!CacheExeption
class CacheExeption implements Exception {
  final String errorMessage;
  CacheExeption({required this.errorMessage});
}

/// Turns a [DioException] into a [ServerException] with the server's code (or a network one). Always throws.
Never handleDioException(DioException e) {
  throw ServerException(ErrorModel.fromDioException(e));
}
