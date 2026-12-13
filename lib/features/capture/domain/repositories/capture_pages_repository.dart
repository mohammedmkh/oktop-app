import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';
import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_page.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_result.dart';
import 'package:oktop_app/features/capture/domain/entities/review_row.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_form.dart'
    show ChannelOption;

/// What the review screen needs to know about the vendor's ledger. Read from the phone.
class ReviewContext {
  const ReviewContext({
    required this.debts,
    required this.showName,
    required this.showChannel,
    required this.showPhone,
    required this.showNote,
    required this.channels,
    required this.exponents,
    required this.currency,
    this.contacts = const [],
  });

  /// The vendor's customers, to offer the ones a line could be.
  final List<KnownContact> contacts;

  /// A debts ledger: every line is a customer's debt, the customer is required, there is no channel.
  final bool debts;
  final bool showName;
  final bool showChannel;
  final bool showPhone;
  final bool showNote;
  final List<ChannelOption> channels;

  /// Decimals of each currency (`ILS` → 2).
  final Map<String, int> exponents;

  /// The business currency.
  final String currency;
}

/// The photographed pages: upload, follow their reading, review and save them. The device side (camera, checks,
/// compression) is `CaptureRepository`.
abstract class CapturePagesRepository {
  /// The pages the phone knows, newest first. Updates as the sync brings new statuses.
  Stream<List<CapturePage>> watchPages();

  /// A photo from the camera (or the gallery), already shrunk for the server. `null` = the vendor cancelled.
  Future<Either<Failure, String?>> pickPhoto({required bool fromGallery});

  /// Sends a page to be read. `true` = the server has it; `false` = no internet, it waits on the phone and goes
  /// later. A refusal (`LIMIT_EXCEEDED`, `CAPTURE_DISABLED`...) is a failure and nothing is kept.
  Future<Either<Failure, bool>> send({
    required String id,
    required String path,
    required String businessDate,
    required DateTime takenAt,
  });

  /// Sends the pages that waited for internet. One the server refuses stays, with the reason.
  Future<void> sendWaiting();

  /// Drops a page that was not saved (not a notebook page, reading failed, or still waiting).
  Future<Either<Failure, void>> discard(String id);

  /// How many pages are left today and the day's limit; `null` when there is no daily limit.
  Stream<({int left, int limit})?> watchDailyPages();

  /// The reading of a ready page. Kept on the phone once fetched, so a second look works offline.
  Future<Either<Failure, CaptureResult>> loadResult(String id);

  /// Reads a failed page again.
  Future<Either<Failure, void>> retry(String id);

  Future<ReviewContext> reviewContext();

  /// Saves the reviewed lines into the ledger. Works offline: everything is written on the phone and queued to send.
  Future<Either<Failure, void>> save({
    required String captureId,
    required List<ReviewRow> rows,
  });

  /// Undoes a saved page: its entries are voided. Works offline too.
  Future<Either<Failure, void>> undo(String captureId);
}
