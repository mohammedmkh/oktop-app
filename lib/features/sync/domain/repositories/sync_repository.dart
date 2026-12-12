import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';

/// A fact the server refused: what it was (its kind and payload) and the server's reason code.
typedef RejectedFact = ({
  String kind,
  Map<String, dynamic> payload,
  String reason
});

abstract class SyncRepository {
  /// Brings the phone up to date with the server: the first snapshot when there is none yet, otherwise the changes
  /// since the last one. Safe to call at any time and to repeat.
  Future<Either<Failure, void>> sync();

  /// Is photo reading on for this business? Kept current; the operator can switch it off for everyone, and the answer of
  /// every sync carries it. `true` until the server says otherwise.
  Stream<bool> watchCaptureEnabled();

  /// Where the subscription stands, kept current by every sync.
  Stream<SubscriptionAccess> watchAccess();

  /// Facts made on the phone that the server has not accepted yet.
  Future<int> pendingCount();

  /// Facts the server refused (they stay on the phone and are not sent again).
  Future<List<RejectedFact>> rejectedFacts();

  /// When the last successful sync finished; `null` = never.
  Future<DateTime?> lastSyncAt();
}
