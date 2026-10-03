import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/api/end_points.dart';

/// The two download calls of the sync protocol. Throws `ServerException` (see `DioConsumer`).
class SyncRemoteDataSource {
  SyncRemoteDataSource(this._api);

  final ApiConsumer _api;

  /// The first snapshot: tenant, settings, currencies, entitlements, the local window, `changes` and `cursor`.
  Future<Map<String, dynamic>> bootstrap() async =>
      Map<String, dynamic>.from(await _api.get(EndPoints.bootstrap) as Map);

  /// The changes after [since]: `changes`, `currencies`, `nextCursor`, `hasMore`.
  Future<Map<String, dynamic>> pull({required int since, int limit = 500}) async =>
      Map<String, dynamic>.from(await _api.get(
        EndPoints.syncPull,
        queryParameters: {'since': since, 'limit': limit},
      ) as Map);
}
