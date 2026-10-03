import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/repositories/entries_repository.dart';

class WatchRecentEntriesUseCase {
  WatchRecentEntriesUseCase({required this.repository});

  final EntriesRepository repository;

  Stream<List<EntryItem>> call() => repository.watchRecent();
}
