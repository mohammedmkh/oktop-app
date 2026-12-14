import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/api/end_points.dart';

/// The two download calls of the sync protocol. Throws `ServerException` (see `DioConsumer`).
class SyncRemoteDataSource {
  SyncRemoteDataSource(this._api);

  final ApiConsumer _api;

  /// The first snapshot: tenant, settings, currencies, entitlements, the local window, `changes` and `cursor`.
  /// With [entriesLater] the transactions are left out and counted in `entriesTotal`; read them with [bootstrapEntries].
  Future<Map<String, dynamic>> bootstrap({bool entriesLater = false}) async =>
      Map<String, dynamic>.from(await _api.get(
        EndPoints.bootstrap,
        queryParameters: {
          'history': 'all',
          if (entriesLater) 'entries': 'later',
        },
      ) as Map);

  /// A page of the first snapshot's transactions: `transactions`, `total`, `nextOffset`, `hasMore`.
  Future<Map<String, dynamic>> bootstrapEntries(
          {required int cursor, required int offset, int limit = 1000}) async =>
      Map<String, dynamic>.from(await _api.get(
        EndPoints.bootstrapEntries,
        queryParameters: {
          'history': 'all',
          'cursor': cursor,
          'offset': offset,
          'limit': limit,
        },
      ) as Map);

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
