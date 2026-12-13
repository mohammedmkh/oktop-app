import 'package:dio/dio.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/api/end_points.dart';

/// The calls about photographed pages. Throws `ServerException` (see `DioConsumer`).
class CaptureRemoteDataSource {
  CaptureRemoteDataSource(this._api);

  final ApiConsumer _api;

  /// `POST /v1/captures` (multipart). Answers `{capture, sameImage}`.
  Future<Map<String, dynamic>> upload({
    required String id,
    required String path,
    required String businessDate,
    required DateTime takenAt,
  }) async =>
      Map<String, dynamic>.from(await _api.post(
        EndPoints.captures,
        isFormData: true,
        data: {
          'image': await MultipartFile.fromFile(path, filename: 'page.jpg'),
          'id': id,
          'businessDate': businessDate,
          'takenAt': takenAt.toUtc().toIso8601String(),
        },
      ) as Map);

  /// `GET /v1/captures/:id`: the page with its `result` (once ready).
  Future<Map<String, dynamic>> get(String id) async =>
      Map<String, dynamic>.from(await _api.get(EndPoints.capture(id)) as Map);

  /// `POST /v1/captures/:id/retry`: answers the page.
  Future<Map<String, dynamic>> retry(String id) async =>
      Map<String, dynamic>.from(
          await _api.post(EndPoints.captureRetry(id)) as Map);

  /// `POST /v1/captures/:id/discard`.
  Future<void> discard(String id) async =>
      _api.post(EndPoints.captureDiscard(id));
}
