import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';

/// A fact the server refused: what it was (its kind and payload) and the server's reason code.
typedef RejectedFact = ({
  String kind,
  Map<String, dynamic> payload,
  String reason
});

/// How far a big download is: [done] rows of [total] (`null` = not known). [firstRun]: a phone with nothing on it yet.
typedef SyncProgress = ({int done, int? total, bool firstRun});

abstract class SyncRepository {
  /// A big download as it goes (the first one, or many changes at once); `null` once it has finished.
  Stream<SyncProgress?> watchProgress();

  /// Brings the phone up to date with the server: the first snapshot when there is none yet, otherwise the changes
  /// since the last one. Safe to call at any time and to repeat.
  Future<Either<Failure, void>> sync();

  /// Is photo reading on for this business? Kept current; the operator can switch it off for everyone, and the answer of
  /// every sync carries it. `true` until the server says otherwise.
  Stream<bool> watchCaptureEnabled();

  /// Is writing by sentence on for this business? Kept current; `false` until the operator turns it on.
  Stream<bool> watchVoiceEnabled() => Stream.value(false);

  /// Is this a personal notebook (the operator's choice, Z240)? Kept current; `false` for a merchant's.
  Stream<bool> watchPersonal() => Stream.value(false);

  /// Where the subscription stands, kept current by every sync.
  Stream<SubscriptionAccess> watchAccess();

  /// Facts made on the phone that the server has not accepted yet.
  Future<int> pendingCount();

  /// [pendingCount], again every time something is added or sent.
  Stream<int> watchPending();

  /// Facts the server refused (they stay on the phone and are not sent again).
  Future<List<RejectedFact>> rejectedFacts();

  /// When the last successful sync finished; `null` = never.
  Future<DateTime?> lastSyncAt();
}
