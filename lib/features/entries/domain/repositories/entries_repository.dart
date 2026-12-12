import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/entries/domain/entities/channel_setting.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_form.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';

/// The vendor's entries. Everything is read from, and written to, the phone's own database; what is written is queued
/// to be sent, so all of it works offline.
abstract class EntriesRepository {
  /// Entries (voided ones left out), newest day first, matching [query]. Updates as data changes.
  Stream<List<EntryItem>> watchEntries(EntryQuery query);

  Stream<EntryRecord?> watchEntry(String id);

  /// Entries from the SERVER for what is older than the phone keeps (needs internet). They are shown, never stored.
  /// [page] starts at 1. Failure codes: `NETWORK_ERROR`, `TIMEOUT`...
  Future<Either<Failure, OnlineEntries>> fetchOnline(EntryQuery query,
      {int page = 1});

  /// How many days back the phone keeps entries (the server's setting, from the first sync).
  Future<int> localWindowDays();

  /// The ledger as the entry form needs it.
  Future<EntryFormContext> formContext();

  /// Existing contacts matching a typed name or phone (for the suggestions).
  Future<List<KnownContact>> findContacts(String query);

  /// The vendor's past notes on this phone, the most used first (then the latest), at most [NoteSuggester.maxHistory].
  /// A debt or repayment ([person]) sees the notes of its side only, the customers' or the traders' (by [contactId]);
  /// cash entries see the cash book's notes.
  Future<List<String>> noteHistory({required bool person, String? contactId});

  Future<Either<Failure, void>> addEntry(NewEntry entry);

  Future<Either<Failure, void>> editEntry(String id, EntryChanges changes);

  /// `unverified`, `confirmed`, `debt` or `void`.
  Future<Either<Failure, void>> setStatus(String id, String status);

  /// Erase a cancelled entry for good: the server first (needs internet), then the phone. An entry the server never
  /// received is simply dropped from the phone. `UNSENT_DATA` when its changes are still waiting to be sent.
  Future<Either<Failure, void>> deleteForever(String id);

  /// `keep`, `discard` or `merge` for an entry flagged as a possible duplicate.
  Future<Either<Failure, void>> resolveDuplicate(String id, String action,
      {String? keepId});

  Stream<List<ChannelSetting>> watchChannels();

  Future<Either<Failure, void>> setChannelHidden(String channelId, bool hidden);
}
