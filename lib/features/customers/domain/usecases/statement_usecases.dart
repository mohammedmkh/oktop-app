import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/customers/domain/entities/statement_document.dart';
import 'package:oktop_app/features/customers/domain/repositories/statement_repository.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/logic/local_window.dart';
import 'package:oktop_app/features/entries/domain/repositories/entries_repository.dart';

/// Every entry of one person from [from] (null = the first one) until now: the phone's days from the phone, so a recent
/// statement needs no internet, and what is older from the server, page by page.
class CollectStatementEntriesUseCase {
  CollectStatementEntriesUseCase(
      {required this.repository, DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final EntriesRepository repository;
  final DateTime Function() _clock;

  Future<Either<Failure, List<EntryItem>>> call({
    required String contactId,
    required String? from,
    void Function(int done, int total)? onProgress,
    bool Function()? cancelled,
  }) async {
    final window =
        LocalWindow(days: await repository.localWindowDays(), today: _clock());
    final local =
        from == null || !window.isWithin(from) ? window.firstDay : from;
    final found = {
      for (final e in await repository
          .watchEntries(
              EntryQuery(contactId: contactId, from: local, limit: 100000))
          .first)
        e.id: e
    };
    if (window.hasEverything || (from != null && window.isWithin(from))) {
      return Right(found.values.toList());
    }
    var read = 0;
    for (var page = 1;; page++) {
      final result = await repository.fetchOnline(
          EntryQuery(contactId: contactId, from: from, to: window.lastOlderDay),
          page: page);
      if (cancelled?.call() ?? false) return Right(found.values.toList());
      final failure = result.fold((f) => f, (_) => null);
      if (failure != null) return Left(failure);
      final answer = result.getOrElse(() => throw StateError('unreachable'));
      for (final e in answer.items) {
        found[e.id] = e;
      }
      read += answer.items.length;
      onProgress?.call(read, answer.total);
      if (answer.items.isEmpty || read >= answer.total) break;
    }
    return Right(found.values.toList());
  }
}

class WriteStatementUseCase {
  WriteStatementUseCase({required this.repository});

  final StatementRepository repository;

  Future<Either<Failure, String>> call(StatementDocument document) async {
    try {
      return Right(await repository.write(document));
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }
}
