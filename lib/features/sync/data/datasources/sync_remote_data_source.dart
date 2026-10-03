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
  Future<Map<String, dynamic>> pull(
          {required int since, int limit = 500}) async =>
      Map<String, dynamic>.from(await _api.get(
        EndPoints.syncPull,
        queryParameters: {'since': since, 'limit': limit},
      ) as Map);

  /// Sends up to 100 facts. The answer holds one result per item, in the order sent. [items] are
  /// `{kind, payload}`.
  Future<Map<String, dynamic>> push(List<Map<String, dynamic>> items) async =>
      Map<String, dynamic>.from(await _api.post(
        EndPoints.syncPush,
        data: {'schemaVersion': pushSchemaVersion, 'items': items},
      ) as Map);

  /// The protocol version the phone speaks (`mobile-sync-protocol.md`, section 6).
  static const pushSchemaVersion = 1;
}
