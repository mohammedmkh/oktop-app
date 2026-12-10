import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:oktop_app/core/database/local/converters.dart';
import 'package:oktop_app/core/database/local/tables.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// The phone's database: the source of truth for everything the vendor sees and does offline.
/// After changing `tables.dart`, regenerate with:  dart run build_runner build --delete-conflicting-outputs
@DriftDatabase(
  tables: [
    Ledgers,
    LedgerColumns,
    Contacts,
    Channels,
    ChannelPreferences,
    Transactions,
    Captures,
    Outbox,
    SyncState,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The real database file in the app's private folder.
  AppDatabase.onDevice()
      : super(
          LazyDatabase(() async {
            final dir = await getApplicationDocumentsDirectory();
            return NativeDatabase.createInBackground(
                File(p.join(dir.path, 'oktop.sqlite')));
          }),
        );

  /// A throwaway database in memory, for tests.
  AppDatabase.inMemory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        // Each schema version adds its step here: never drop a vendor's data.
        onUpgrade: (m, from, to) async {
          // 2: a person is a customer or a trader (Z209); the ones already on the phone are customers
          if (from < 2) await m.addColumn(contacts, contacts.kind);
        },
      );
}
