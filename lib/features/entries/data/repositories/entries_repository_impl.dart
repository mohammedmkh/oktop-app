import 'package:drift/drift.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/repositories/entries_repository.dart';

class EntriesRepositoryImpl extends EntriesRepository {
  EntriesRepositoryImpl({required this.db});

  final AppDatabase db;

  @override
  Stream<List<EntryItem>> watchRecent({int limit = 50}) => (db.select(db.transactions)
        ..where((t) => t.status.equals('void').not())
        ..orderBy([
          (t) => OrderingTerm.desc(t.businessDate),
          (t) => OrderingTerm.desc(t.recordedAt),
        ])
        ..limit(limit))
      .watch()
      .map((rows) => [
            for (final r in rows)
              EntryItem(
                id: r.id,
                businessDate: r.businessDate,
                name: r.counterpartyName ?? '',
                amount: r.amount,
                currency: r.currency,
                status: r.status,
                isDuplicateSuspected: r.duplicateState == 'suspected',
              ),
          ]);
}
