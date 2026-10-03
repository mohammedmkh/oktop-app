import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';

abstract class EntriesRepository {
  /// The latest entries (voided ones left out), newest day first. Read from the phone and kept current.
  Stream<List<EntryItem>> watchRecent({int limit = 50});
}
