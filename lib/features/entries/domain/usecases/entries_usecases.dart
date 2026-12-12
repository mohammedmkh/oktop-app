import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/entries/domain/entities/channel_setting.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_form.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';
import 'package:oktop_app/features/entries/domain/repositories/entries_repository.dart';

class WatchEntriesUseCase {
  WatchEntriesUseCase({required this.repository});

  final EntriesRepository repository;

  Stream<List<EntryItem>> call(EntryQuery query) =>
      repository.watchEntries(query);
}

class DeleteEntryForeverUseCase {
  DeleteEntryForeverUseCase({required this.repository});

  final EntriesRepository repository;

  Future<Either<Failure, void>> call(String id) => repository.deleteForever(id);
}

class WatchEntryUseCase {
  WatchEntryUseCase({required this.repository});

  final EntriesRepository repository;

  Stream<EntryRecord?> call(String id) => repository.watchEntry(id);
}

class GetEntryFormContextUseCase {
  GetEntryFormContextUseCase({required this.repository});

  final EntriesRepository repository;

  Future<EntryFormContext> call() => repository.formContext();
}

class FindContactsUseCase {
  FindContactsUseCase({required this.repository});

  final EntriesRepository repository;

  Future<List<KnownContact>> call(String query) =>
      repository.findContacts(query);
}

class GetNoteHistoryUseCase {
  GetNoteHistoryUseCase({required this.repository});

  final EntriesRepository repository;

  Future<List<String>> call({required bool person, String? contactId}) =>
      repository.noteHistory(person: person, contactId: contactId);
}

class AddEntryUseCase {
  AddEntryUseCase({required this.repository});

  final EntriesRepository repository;

  Future<Either<Failure, void>> call(NewEntry entry) =>
      repository.addEntry(entry);
}

class EditEntryUseCase {
  EditEntryUseCase({required this.repository});

  final EntriesRepository repository;

  Future<Either<Failure, void>> call(String id, EntryChanges changes) =>
      repository.editEntry(id, changes);
}

class SetEntryStatusUseCase {
  SetEntryStatusUseCase({required this.repository});

  final EntriesRepository repository;

  Future<Either<Failure, void>> call(String id, String status) =>
      repository.setStatus(id, status);
}

class ResolveDuplicateUseCase {
  ResolveDuplicateUseCase({required this.repository});

  final EntriesRepository repository;

  Future<Either<Failure, void>> call(String id, String action,
          {String? keepId}) =>
      repository.resolveDuplicate(id, action, keepId: keepId);
}

class WatchChannelsUseCase {
  WatchChannelsUseCase({required this.repository});

  final EntriesRepository repository;

  Stream<List<ChannelSetting>> call() => repository.watchChannels();
}

class SetChannelHiddenUseCase {
  SetChannelHiddenUseCase({required this.repository});

  final EntriesRepository repository;

  Future<Either<Failure, void>> call(String channelId, bool hidden) =>
      repository.setChannelHidden(channelId, hidden);
}

class GetLocalWindowDaysUseCase {
  GetLocalWindowDaysUseCase({required this.repository});

  final EntriesRepository repository;

  Future<int> call() => repository.localWindowDays();
}

class FetchOnlineEntriesUseCase {
  FetchOnlineEntriesUseCase({required this.repository});

  final EntriesRepository repository;

  Future<Either<Failure, OnlineEntries>> call(EntryQuery query,
          {int page = 1}) =>
      repository.fetchOnline(query, page: page);
}
