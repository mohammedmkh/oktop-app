import 'package:drift/drift.dart';
import 'package:oktop_app/core/database/local/converters.dart';

// The phone's copy of the vendor's data. The shapes follow the sync contract
// (`../backend/contracts/mobile-sync-protocol.md`): every synced row has the server's `id` and `syncVersion`.
// Dates are kept as the server sends them (`YYYY-MM-DD` business dates, ISO 8601 instants as text).
// There are no foreign keys: a pull may deliver a transaction before the contact it names, and applying a
// change twice must be harmless.

/// The vendor's notebook: its type and whether it is set up (one per business for now).
@DataClassName('LedgerRow')
class Ledgers extends Table {
  TextColumn get id => text()();
  TextColumn get type =>
      text().nullable()(); // payments | debts | null until set up
  BoolColumn get showTime => boolean().withDefault(const Constant(false))();
  BoolColumn get configured => boolean().withDefault(const Constant(false))();
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// The columns of a ledger: the form, the list row and the photo review are built from these.
@DataClassName('LedgerColumnRow')
class LedgerColumns extends Table {
  TextColumn get id => text()();
  TextColumn get ledgerId => text()();
  TextColumn get key => text()(); // stable: the system key or `col_xxxxxxxx`
  TextColumn get systemKey => text()
      .nullable()(); // name | phone | amount | date | channel | note | null (extra)
  TextColumn get label => text().map(const JsonMapConverter())(); // {ar, en?}
  BoolColumn get required => boolean()();
  BoolColumn get removable => boolean()();
  BoolColumn get hidden => boolean()();
  IntColumn get sortOrder => integer()();
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// People who pay (payments) or owe (debts). `balances` comes with the contact, whatever the age of its entries.
@DataClassName('ContactRow')
class Contacts extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get notes => text().nullable()();

  /// `customer` or `trader` (a supplier); set when the person is added, never changed. On a trader the balance is what
  /// the vendor owes him, a `debt` entry is a purchase on credit and a `repayment` is a payment to him (cash out).
  TextColumn get kind => text().withDefault(const Constant('customer'))();
  TextColumn get balances =>
      text().map(const BalancesConverter()).withDefault(const Constant('{}'))();
  TextColumn get lastEntryAt => text().nullable()();
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Payment channels: the platform's and the vendor's own.
@DataClassName('ChannelRow')
class Channels extends Table {
  TextColumn get id => text()();
  TextColumn get key => text().nullable()();
  BoolColumn get isGlobal => boolean()();
  TextColumn get label => text().map(const JsonMapConverter())();
  TextColumn get kind => text()(); // wallet | bank | cash | other
  TextColumn get aliases => text()
      .map(const JsonStringListConverter())
      .withDefault(const Constant('[]'))();
  BoolColumn get enabled => boolean()();
  IntColumn get sortOrder => integer()();
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Hide or show a channel for this vendor. The row's id is the channel's id.
@DataClassName('ChannelPreferenceRow')
class ChannelPreferences extends Table {
  TextColumn get channelId => text()();
  BoolColumn get hidden => boolean()();
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {channelId};
}

/// One entry: a payment received, or (in a debts ledger) a debt or a repayment of a customer.
/// `amount` is an integer in the currency's smallest unit, never a double.
@DataClassName('TransactionRow')
@TableIndex(name: 'transactions_date_idx', columns: {#businessDate})
@TableIndex(name: 'transactions_contact_idx', columns: {#contactId})
@TableIndex(name: 'transactions_status_idx', columns: {#status})
class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get businessDate => text()(); // YYYY-MM-DD
  TextColumn get occurredAt => text().nullable()();
  TextColumn get recordedAt => text()();
  TextColumn get contactId => text().nullable()();
  TextColumn get counterpartyName => text().nullable()();
  TextColumn get counterpartyPhone => text().nullable()();
  IntColumn get amount => integer()();
  TextColumn get currency => text()();
  TextColumn get channelId => text().nullable()();
  TextColumn get status => text()(); // unverified | confirmed | debt | void
  TextColumn get note => text().nullable()();

  /// Values of the ledger's extra text columns, by column key.
  TextColumn get fields =>
      text().map(const JsonMapConverter()).withDefault(const Constant('{}'))();
  TextColumn get entryKind => text()
      .withDefault(const Constant('payment'))(); // payment | debt | repayment
  TextColumn get source =>
      text().withDefault(const Constant('manual'))(); // manual | capture
  TextColumn get captureId => text().nullable()();
  IntColumn get captureRowIndex => integer().nullable()();
  TextColumn get duplicateState => text().withDefault(const Constant('none'))();
  TextColumn get duplicateOf => text().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// A photographed page and its reading status. The reviewed result is kept in `resultJson` once fetched.
@DataClassName('CaptureRow')
class Captures extends Table {
  TextColumn get id => text()();
  TextColumn get businessDate => text()();
  TextColumn get takenAt => text()();
  TextColumn get status =>
      text()(); // queued | processing | ready | failed | committed | discarded | undone
  TextColumn get pageKind => text().nullable()();
  TextColumn get errorCode => text().nullable()();
  BoolColumn get hasResult => boolean().withDefault(const Constant(false))();
  BoolColumn get imageDeleted => boolean().withDefault(const Constant(false))();
  TextColumn get committedAt => text().nullable()();
  TextColumn get resultJson => text().nullable()();
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Facts made on the phone that the server has not accepted yet, oldest first (`id` grows). Never deleted until the
/// server answers `accepted` or `duplicate`; a `rejected` one stays, with its reason, and is not sent again.
@DataClassName('OutboxRow')
class Outbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind =>
      text()(); // transaction | transaction.edit | contact | capture.commit ...
  TextColumn get payload => text().map(const JsonMapConverter())();

  /// The id inside the payload (`id`, `eventId`, `channelId`), for matching the server's answer.
  TextColumn get itemId => text().nullable()();
  IntColumn get createdAtMs => integer()();
  TextColumn get state =>
      text().withDefault(const Constant('pending'))(); // pending | rejected
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get rejectReason => text().nullable()();
  TextColumn get rejectErrors =>
      text().nullable()(); // the server's `errors[]` as JSON
}

/// Small facts about the sync itself: the cursor, the window, the last sync time, the business, the user.
@DataClassName('SyncStateRow')
class SyncState extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
